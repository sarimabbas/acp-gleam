use acp_gleam_codegen::generate;
use heck::ToSnakeCase;
use serde_json::Value;

#[test]
fn full_acp_v1_schema_generates_every_named_definition() {
    assert_all_definitions_generate(include_str!("../schema/v1/schema.json"));
}

#[test]
fn full_acp_v2_schema_generates_every_named_definition() {
    assert_all_definitions_generate(include_str!("../schema/v2/schema.json"));
}

fn assert_all_definitions_generate(schema: &str) {
    let generated = generate(schema).expect("generate ACP bindings");
    let schema: Value = serde_json::from_str(schema).expect("parse fixture");
    let definitions = schema["$defs"].as_object().expect("definitions");

    for name in definitions.keys() {
        assert!(
            generated.contains(&format!("pub type {name}")),
            "missing type {name}"
        );
        assert!(
            generated.contains(&format!("pub fn {}_decoder", name.to_snake_case())),
            "missing decoder for {name}"
        );
        assert!(
            generated.contains(&format!("pub fn {}_to_json", name.to_snake_case())),
            "missing encoder for {name}"
        );
    }
}
