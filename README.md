# acp-gleam

Generated Gleam bindings for versions 1 and 2 of the [Agent Client Protocol][acp]. The repository contains:

- a Rust generator specialized for ACP's Draft 2020-12 JSON Schemas;
- pinned copies of the upstream ACP v1 and v2 schemas;
- a compilable Gleam package exposing both protocol versions;
- `gleam_json` decoders and encoders for every generated type.

This is intentionally not a general-purpose JSON Schema compiler.

## Generate the bindings

From the repository root, generate both versions:

```sh
cargo run
```

Generate or check only one version:

```sh
cargo run -- --protocol-version v1
cargo run -- --protocol-version v2
cargo run -- --check
```

Bundled paths:

| Version | Schema | Generated module |
|---|---|---|
| v1 | `schema/v1/schema.json` | `gleam/src/acp/v1.gleam` |
| v2 | `schema/v2/schema.json` | `gleam/src/acp/v2.gleam` |

A custom schema and output can be supplied for one protocol version:

```sh
cargo run -- \
  --protocol-version v2 \
  --schema path/to/schema.json \
  --output path/to/acp.gleam
```

The CLI also supports `--stdout`, `--help`, and `--version`. Generated Gleam is passed through `gleam format` before it is written.

## Use the generated package

The Gleam package is under [`gleam/`](gleam/):

```gleam
import acp/v1
import acp/v2
```

Its modules are:

- `acp/v1` — ACP v1 protocol types and codecs;
- `acp/v2` — ACP v2 protocol types and codecs;
- `acp/json_value` — a lossless arbitrary-JSON representation shared by both versions.

Each named schema definition gets a public type, decoder, and encoder. For example, v2 exposes:

```text
v2.SessionUpdate
v2.session_update_decoder
v2.session_update_to_json
```

Open ACP enums and tagged unions retain unknown values rather than rejecting them. Optional and explicitly-null fields remain distinct where the wire format distinguishes them. Arrays with `minItems: 1` are checked while decoding.

## Verification

```sh
cargo fmt --check
cargo clippy --all-targets --all-features -- -D warnings
cargo test
cargo run -- --check

cd gleam
gleam format --check src test
gleam test
```

The Rust tests ensure every named definition in both schemas gets a type and codecs. Gleam tests cover v1 and v2 compilation, primitive and arbitrary-JSON round trips, open enums, unknown tagged variants, omitted versus explicit-null patch values, non-empty arrays, and directional JSON-RPC messages.

## Scope

These are low-level schema bindings, not a complete ACP runtime. JSON-RPC requests and notifications are direction-sensitive, and response result types depend on the request ID being correlated with its original method. Prefer each version's `acp_message_client_decoder` or `acp_message_agent_decoder` when direction is known, and use method-specific decoders when correlation information is available.

The generator deliberately supports only schema patterns currently used by ACP and fails when it cannot lower a required type. Validation-only constraints such as URI formats and numeric ranges are represented by their underlying Gleam types rather than dedicated runtime validators.

Each bundled schema records its exact upstream commit in `schema/v1/UPSTREAM_COMMIT` or `schema/v2/UPSTREAM_COMMIT`.

[acp]: https://github.com/agentclientprotocol/agent-client-protocol
