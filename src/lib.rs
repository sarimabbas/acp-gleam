mod codegen;

pub use codegen::generate;

use serde_json::Value;
use std::collections::BTreeMap;

const DRAFT_2020_12: &str = "https://json-schema.org/draft/2020-12/schema";
const TRACKED_KEYWORDS: [&str; 9] = [
    "$ref",
    "allOf",
    "anyOf",
    "const",
    "not",
    "oneOf",
    "properties",
    "required",
    "type",
];

#[derive(Debug, PartialEq, Eq)]
pub struct SchemaSummary {
    pub title: String,
    pub definitions: usize,
    pub keywords: BTreeMap<&'static str, usize>,
}

pub fn analyze_schema(source: &str) -> Result<SchemaSummary, String> {
    let schema: Value =
        serde_json::from_str(source).map_err(|error| format!("invalid JSON: {error}"))?;

    let object = schema
        .as_object()
        .ok_or_else(|| "schema root must be an object".to_string())?;

    match object.get("$schema").and_then(Value::as_str) {
        Some(DRAFT_2020_12) => {}
        Some(draft) => return Err(format!("unsupported JSON Schema dialect: {draft}")),
        None => return Err("schema root is missing $schema".to_string()),
    }

    let title = object
        .get("title")
        .and_then(Value::as_str)
        .unwrap_or("Untitled schema")
        .to_string();
    let definitions = object
        .get("$defs")
        .and_then(Value::as_object)
        .map_or(0, |definitions| definitions.len());

    let mut keywords = BTreeMap::from(TRACKED_KEYWORDS.map(|keyword| (keyword, 0)));
    count_keywords(&schema, &mut keywords);

    Ok(SchemaSummary {
        title,
        definitions,
        keywords,
    })
}

fn count_keywords(value: &Value, counts: &mut BTreeMap<&'static str, usize>) {
    match value {
        Value::Object(object) => {
            for (key, value) in object {
                if let Some(count) = counts.get_mut(key.as_str()) {
                    *count += 1;
                }
                count_keywords(value, counts);
            }
        }
        Value::Array(values) => {
            for value in values {
                count_keywords(value, counts);
            }
        }
        _ => {}
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn inventories_a_draft_2020_12_schema() {
        let schema = r##"{
          "$schema": "https://json-schema.org/draft/2020-12/schema",
          "title": "Example",
          "$defs": {
            "Id": { "type": "string" },
            "MaybeId": { "anyOf": [{ "$ref": "#/$defs/Id" }, { "type": "null" }] }
          }
        }"##;

        let summary = analyze_schema(schema).expect("valid schema");

        assert_eq!(summary.title, "Example");
        assert_eq!(summary.definitions, 2);
        assert_eq!(summary.keywords["$ref"], 1);
        assert_eq!(summary.keywords["anyOf"], 1);
        assert_eq!(summary.keywords["type"], 2);
    }

    #[test]
    fn rejects_an_unexpected_dialect() {
        let schema = r#"{"$schema":"http://json-schema.org/draft-07/schema#"}"#;

        let error = analyze_schema(schema).expect_err("draft 7 is unsupported");

        assert!(error.contains("unsupported JSON Schema dialect"));
    }
}
