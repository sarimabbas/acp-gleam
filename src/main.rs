use acp_gleam_codegen::generate;
use anyhow::{Context, Result, bail};
use clap::{Parser, ValueEnum};
use std::{
    fs,
    io::Write,
    path::{Path, PathBuf},
    process::{Command, Stdio},
};

#[derive(Clone, Copy, ValueEnum)]
enum ProtocolVersion {
    All,
    V1,
    V2,
}

#[derive(Parser)]
#[command(
    version,
    about = "Generate Gleam types and JSON codecs for Agent Client Protocol"
)]
struct Cli {
    /// Bundled ACP protocol version to generate.
    #[arg(short, long, value_enum, default_value = "all")]
    protocol_version: ProtocolVersion,

    /// Custom ACP Draft 2020-12 JSON Schema file. Requires --output and v1 or v2.
    #[arg(short, long, value_name = "FILE", requires = "output")]
    schema: Option<PathBuf>,

    /// Output for a custom schema. Requires --schema and v1 or v2.
    #[arg(short, long, value_name = "FILE", requires = "schema")]
    output: Option<PathBuf>,

    /// Fail if generated output differs from the output file.
    #[arg(long, conflicts_with = "stdout")]
    check: bool,

    /// Print one generated module instead of writing it.
    #[arg(long)]
    stdout: bool,
}

fn main() -> Result<()> {
    let cli = Cli::parse();
    let targets = targets(&cli)?;
    if cli.stdout && targets.len() != 1 {
        bail!("--stdout requires --protocol-version v1 or --protocol-version v2");
    }

    for (schema, output) in targets {
        generate_target(&schema, &output, cli.check, cli.stdout)?;
    }
    Ok(())
}

fn targets(cli: &Cli) -> Result<Vec<(PathBuf, PathBuf)>> {
    if let (Some(schema), Some(output)) = (&cli.schema, &cli.output) {
        if matches!(cli.protocol_version, ProtocolVersion::All) {
            bail!("custom --schema and --output require --protocol-version v1 or v2");
        }
        return Ok(vec![(schema.clone(), output.clone())]);
    }

    Ok(match cli.protocol_version {
        ProtocolVersion::All => vec![bundled_target("v1"), bundled_target("v2")],
        ProtocolVersion::V1 => vec![bundled_target("v1")],
        ProtocolVersion::V2 => vec![bundled_target("v2")],
    })
}

fn bundled_target(version: &str) -> (PathBuf, PathBuf) {
    (
        PathBuf::from(format!("schema/{version}/schema.json")),
        PathBuf::from(format!("gleam/src/acp/{version}.gleam")),
    )
}

fn generate_target(schema: &Path, output: &Path, check: bool, stdout: bool) -> Result<()> {
    let source = fs::read_to_string(schema)
        .with_context(|| format!("could not read {}", schema.display()))?;
    let generated = generate(&source).map_err(anyhow::Error::msg)?;
    let generated = format_gleam(&generated)?;

    if stdout {
        print!("{generated}");
        return Ok(());
    }

    if check {
        let existing = fs::read_to_string(output)
            .with_context(|| format!("could not read {}", output.display()))?;
        if existing != generated {
            bail!(
                "{} is stale; run acp-gleam-codegen to regenerate it",
                output.display()
            );
        }
        println!("{} is up to date", output.display());
        return Ok(());
    }

    if let Some(parent) = output.parent() {
        fs::create_dir_all(parent)
            .with_context(|| format!("could not create {}", parent.display()))?;
    }
    fs::write(output, generated)
        .with_context(|| format!("could not write {}", output.display()))?;
    println!("generated {}", output.display());
    Ok(())
}

fn format_gleam(source: &str) -> Result<String> {
    let mut child = Command::new("gleam")
        .args(["format", "--stdin"])
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .context("could not run `gleam format`; is Gleam installed?")?;
    child
        .stdin
        .take()
        .context("could not open gleam formatter input")?
        .write_all(source.as_bytes())
        .context("could not send generated source to gleam formatter")?;
    let output = child
        .wait_with_output()
        .context("could not wait for gleam formatter")?;
    if !output.status.success() {
        bail!(
            "gleam formatter failed: {}",
            String::from_utf8_lossy(&output.stderr).trim()
        );
    }
    String::from_utf8(output.stdout).context("gleam formatter returned non-UTF-8 output")
}
