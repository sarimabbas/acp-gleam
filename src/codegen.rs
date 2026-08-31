use heck::{ToSnakeCase, ToUpperCamelCase};
use serde_json::{Map, Value};
use std::collections::{BTreeMap, BTreeSet};

#[derive(Debug, Clone, PartialEq)]
pub struct Model {
    definitions: BTreeMap<String, Definition>,
}

#[derive(Debug, Clone, PartialEq)]
struct Definition {
    name: String,
    kind: DefinitionKind,
}

#[derive(Debug, Clone, PartialEq)]
enum DefinitionKind {
    Alias(TypeExpr),
    Record(Vec<Field>),
    Union {
        discriminator: Option<String>,
        variants: Vec<Variant>,
    },
}

#[derive(Debug, Clone, PartialEq)]
struct Field {
    wire_name: String,
    name: String,
    ty: TypeExpr,
    constant: Option<Literal>,
}

#[derive(Debug, Clone, PartialEq)]
struct Variant {
    name: String,
    wire_value: Option<Literal>,
    payload: VariantPayload,
}

#[derive(Debug, Clone, PartialEq)]
enum VariantPayload {
    Unit,
    Value(TypeExpr),
    Record(Vec<Field>),
    UnknownJson,
}

#[derive(Debug, Clone, PartialEq)]
enum TypeExpr {
    String,
    Int,
    Float,
    Bool,
    Nil,
    JsonValue,
    Named(String),
    List(Box<TypeExpr>),
    NonEmptyList(Box<TypeExpr>),
    Dict(Box<TypeExpr>),
    Option(Box<TypeExpr>),
}

#[derive(Debug, Clone, PartialEq)]
enum Literal {
    String(String),
    Int(i64),
    Bool(bool),
    Nil,
}

pub fn generate(source: &str) -> Result<String, String> {
    let schema: Value =
        serde_json::from_str(source).map_err(|error| format!("invalid JSON: {error}"))?;
    let model = Lowerer::new(&schema)?.lower()?;
    Ok(render(&model))
}

struct Lowerer {
    schemas: BTreeMap<String, Value>,
    definitions: BTreeMap<String, Definition>,
}

impl Lowerer {
    fn new(root: &Value) -> Result<Self, String> {
        let root = root
            .as_object()
            .ok_or_else(|| "schema root must be an object".to_string())?;
        let raw_definitions = root
            .get("$defs")
            .and_then(Value::as_object)
            .ok_or_else(|| "schema root is missing $defs".to_string())?;

        validate_references(&Value::Object(root.clone()), raw_definitions)?;

        let mut schemas = raw_definitions
            .iter()
            .map(|(name, schema)| (name.clone(), schema.clone()))
            .collect::<BTreeMap<_, _>>();

        let mut root_schema = Value::Object(root.clone());
        if let Some(object) = root_schema.as_object_mut() {
            object.remove("$defs");
            object.remove("$schema");
            object.insert("title".to_string(), Value::String("AcpMessage".to_string()));
        }
        schemas.insert("AcpMessage".to_string(), root_schema);

        Ok(Self {
            schemas,
            definitions: BTreeMap::new(),
        })
    }

    fn lower(mut self) -> Result<Model, String> {
        loop {
            let next = self
                .schemas
                .keys()
                .find(|name| !self.definitions.contains_key(*name))
                .cloned();
            let Some(name) = next else { break };
            let schema = self.schemas[&name].clone();
            let kind = self.lower_definition(&name, &schema)?;
            self.definitions
                .insert(name.clone(), Definition { name, kind });
        }

        Ok(Model {
            definitions: self.definitions,
        })
    }

    fn lower_definition(&mut self, name: &str, schema: &Value) -> Result<DefinitionKind, String> {
        let object = schema_object(schema, name)?;

        if let Some(branches) = alternatives(object) {
            if let Some(kind) = self.lower_literal_union(name, branches)? {
                return Ok(kind);
            }
            return self.lower_union(name, object, branches);
        }

        match schema_type(object) {
            Some("object") => Ok(DefinitionKind::Record(self.lower_fields(name, object)?)),
            Some(_) | None => Ok(DefinitionKind::Alias(
                self.lower_type(schema, &format!("{name}Value"))?,
            )),
        }
    }

    fn lower_literal_union(
        &mut self,
        name: &str,
        branches: &[Value],
    ) -> Result<Option<DefinitionKind>, String> {
        let mut variants = Vec::new();
        let mut fallback = None;
        let mut literal_kind = None;

        for branch in branches {
            let object = schema_object(branch, name)?;
            if let Some(literal) = literal_from_schema(object) {
                let current_kind = literal.type_name();
                if literal_kind.is_some_and(|kind| kind != current_kind) {
                    return Ok(None);
                }
                literal_kind = Some(current_kind);
                let title = object
                    .get("title")
                    .and_then(Value::as_str)
                    .map(ToUpperCamelCase::to_upper_camel_case)
                    .unwrap_or_else(|| literal.constructor_fragment());
                variants.push(Variant {
                    name: constructor_name(name, &title),
                    wire_value: Some(literal),
                    payload: VariantPayload::Unit,
                });
                continue;
            }

            if let Some(kind) = primitive_schema_type(object) {
                if literal_kind.is_some_and(|current| current != kind.type_name()) {
                    return Ok(None);
                }
                literal_kind = Some(kind.type_name());
                fallback = Some(Variant {
                    name: constructor_name(name, "Unknown"),
                    wire_value: None,
                    payload: VariantPayload::Value(kind),
                });
                continue;
            }

            return Ok(None);
        }

        if variants.is_empty() {
            return Ok(None);
        }
        if let Some(fallback) = fallback {
            variants.push(fallback);
        }
        unique_variant_names(&mut variants);
        Ok(Some(DefinitionKind::Union {
            discriminator: None,
            variants,
        }))
    }

    fn lower_union(
        &mut self,
        name: &str,
        schema: &Map<String, Value>,
        branches: &[Value],
    ) -> Result<DefinitionKind, String> {
        let branches = self.expand_union_branches(branches)?;
        let discriminator = detect_discriminator(&branches);
        let mut variants = Vec::new();

        for (index, branch) in branches.iter().enumerate() {
            let object = schema_object(branch, name)?;
            let wire_value = discriminator
                .as_deref()
                .and_then(|key| property_literal(object, key));
            let is_unknown = object.get("not").is_some()
                || object.get("x-acp-gleam-unknown") == Some(&Value::Bool(true))
                || object.get("additionalProperties") == Some(&Value::Bool(true))
                    && wire_value.is_none()
                    && object.get("title").and_then(Value::as_str) == Some("other");
            let fragment = variant_fragment(object, wire_value.as_ref(), index);

            if is_unknown {
                variants.push(Variant {
                    name: if wire_value.is_some() {
                        constructor_name(name, &fragment)
                    } else {
                        constructor_name(name, "Other")
                    },
                    wire_value,
                    payload: VariantPayload::UnknownJson,
                });
                continue;
            }
            let has_common_fields = schema
                .get("properties")
                .and_then(Value::as_object)
                .is_some_and(|properties| !properties.is_empty());
            let payload = if discriminator.is_some() || has_common_fields {
                let fields =
                    self.lower_merged_fields(name, schema, object, discriminator.as_deref())?;
                if fields.is_empty() {
                    VariantPayload::Unit
                } else {
                    VariantPayload::Record(fields)
                }
            } else {
                self.lower_variant_payload(name, object, &fragment)?
            };
            variants.push(Variant {
                name: constructor_name(name, &fragment),
                wire_value,
                payload,
            });
        }

        variants.sort_by_key(|variant| matches!(variant.payload, VariantPayload::UnknownJson));
        unique_variant_names(&mut variants);
        Ok(DefinitionKind::Union {
            discriminator,
            variants,
        })
    }

    fn expand_union_branches(&self, branches: &[Value]) -> Result<Vec<Value>, String> {
        let mut expanded = Vec::new();
        for branch in branches {
            let object = schema_object(branch, "union branch")?;
            let all_of = object
                .get("allOf")
                .and_then(Value::as_array)
                .cloned()
                .unwrap_or_default();
            let nested = all_of.iter().enumerate().find_map(|(index, item)| {
                let reference = item.as_object().and_then(direct_reference)?;
                let target = self.schemas.get(&reference)?.as_object()?;
                alternatives(target).map(|branches| (index, reference, target, branches))
            });

            let Some((reference_index, reference, target, nested_branches)) = nested else {
                expanded.push(branch.clone());
                continue;
            };

            let mut target_common = target.clone();
            target_common.remove("anyOf");
            target_common.remove("oneOf");
            target_common.remove("title");
            target_common.remove("description");

            for (nested_index, nested_branch) in nested_branches.iter().enumerate() {
                let nested_object = schema_object(nested_branch, &reference)?;
                let mut composed = object.clone();
                composed.remove("allOf");
                let outer_fragment = variant_fragment(object, None, reference_index);
                let nested_fragment = variant_fragment(nested_object, None, nested_index);
                composed.insert(
                    "title".to_string(),
                    Value::String(format!("{outer_fragment}{nested_fragment}")),
                );
                if nested_object.get("not").is_some()
                    || nested_object.get("additionalProperties") == Some(&Value::Bool(true))
                {
                    composed.insert("x-acp-gleam-unknown".to_string(), Value::Bool(true));
                }

                let mut composed_all_of = Vec::new();
                if !target_common.is_empty() {
                    composed_all_of.push(Value::Object(target_common.clone()));
                }
                composed_all_of.push(nested_branch.clone());
                composed_all_of.extend(
                    all_of
                        .iter()
                        .enumerate()
                        .filter(|(index, _)| *index != reference_index)
                        .map(|(_, value)| value.clone()),
                );
                if !composed_all_of.is_empty() {
                    composed.insert("allOf".to_string(), Value::Array(composed_all_of));
                }
                expanded.push(Value::Object(composed));
            }
        }

        if expanded.iter().any(|branch| {
            branch
                .as_object()
                .and_then(|object| object.get("allOf"))
                .and_then(Value::as_array)
                .is_some_and(|all_of| {
                    all_of.iter().any(|item| {
                        item.as_object()
                            .and_then(direct_reference)
                            .and_then(|reference| self.schemas.get(&reference))
                            .and_then(Value::as_object)
                            .and_then(alternatives)
                            .is_some()
                    })
                })
        }) {
            self.expand_union_branches(&expanded)
        } else {
            Ok(expanded)
        }
    }

    fn lower_variant_payload(
        &mut self,
        owner: &str,
        schema: &Map<String, Value>,
        fragment: &str,
    ) -> Result<VariantPayload, String> {
        if let Some(literal) = literal_from_schema(schema) {
            return Ok(match literal {
                Literal::Nil => VariantPayload::Unit,
                _ => VariantPayload::Unit,
            });
        }

        if let Some(reference) = direct_reference(schema) {
            return Ok(VariantPayload::Value(TypeExpr::Named(reference)));
        }

        if is_object_schema(schema) {
            if schema.contains_key("anyOf") || schema.contains_key("oneOf") {
                let hint = format!("{owner}{fragment}");
                let name = self.add_synthetic(&hint, Value::Object(schema.clone()));
                return Ok(VariantPayload::Value(TypeExpr::Named(name)));
            }
            let fields = self.lower_fields(owner, schema)?;
            return Ok(
                if fields.is_empty()
                    && schema.get("additionalProperties") == Some(&Value::Bool(true))
                {
                    VariantPayload::Value(TypeExpr::Dict(Box::new(TypeExpr::JsonValue)))
                } else if fields.is_empty() {
                    VariantPayload::Unit
                } else {
                    VariantPayload::Record(fields)
                },
            );
        }

        let value = Value::Object(schema.clone());
        Ok(VariantPayload::Value(
            self.lower_type(&value, &format!("{owner}{fragment}"))?,
        ))
    }

    fn lower_merged_fields(
        &mut self,
        owner: &str,
        common: &Map<String, Value>,
        branch: &Map<String, Value>,
        discriminator: Option<&str>,
    ) -> Result<Vec<Field>, String> {
        let mut merged = Map::new();
        merge_object_schema(&mut merged, common, &self.schemas, &mut BTreeSet::new())?;
        merge_object_schema(&mut merged, branch, &self.schemas, &mut BTreeSet::new())?;
        let mut fields = self.lower_fields(owner, &merged)?;
        if let Some(discriminator) = discriminator {
            fields.retain(|field| field.wire_name != discriminator);
        }
        Ok(fields)
    }

    fn lower_fields(
        &mut self,
        owner: &str,
        schema: &Map<String, Value>,
    ) -> Result<Vec<Field>, String> {
        let mut merged = Map::new();
        merge_object_schema(&mut merged, schema, &self.schemas, &mut BTreeSet::new())?;
        let properties = merged
            .get("properties")
            .and_then(Value::as_object)
            .cloned()
            .unwrap_or_default();
        let required = merged
            .get("required")
            .and_then(Value::as_array)
            .map(|items| {
                items
                    .iter()
                    .filter_map(Value::as_str)
                    .collect::<BTreeSet<_>>()
            })
            .unwrap_or_default();

        let mut fields = Vec::new();
        for (wire_name, field_schema) in properties {
            let object = schema_object(&field_schema, &format!("{owner}.{wire_name}"))?;
            let constant = literal_from_schema(object);
            let hint = format!("{owner}{}", wire_name.to_upper_camel_case());
            let mut ty = self.lower_type(&field_schema, &hint)?;
            if !required.contains(wire_name.as_str()) && constant.is_none() {
                ty = TypeExpr::Option(Box::new(ty));
            }
            fields.push(Field {
                name: field_name(&wire_name),
                wire_name,
                ty,
                constant,
            });
        }
        Ok(fields)
    }

    fn lower_type(&mut self, schema: &Value, hint: &str) -> Result<TypeExpr, String> {
        let object = schema_object(schema, hint)?;

        if let Some(reference) = direct_reference(object) {
            return Ok(TypeExpr::Named(reference));
        }

        if let Some(all_of) = object.get("allOf").and_then(Value::as_array) {
            if all_of.len() == 1 {
                return self.lower_type(&all_of[0], hint);
            }
            let mut merged = Map::new();
            merge_object_schema(&mut merged, object, &self.schemas, &mut BTreeSet::new())?;
            let name = self.add_synthetic(hint, Value::Object(merged));
            return Ok(TypeExpr::Named(name));
        }

        if let Some(types) = object.get("type").and_then(Value::as_array) {
            let non_null = types
                .iter()
                .filter_map(Value::as_str)
                .filter(|kind| *kind != "null")
                .collect::<Vec<_>>();
            let has_null = types.iter().any(|kind| kind.as_str() == Some("null"));
            if non_null.len() == 1 && has_null {
                let mut inner = object.clone();
                inner.insert("type".to_string(), Value::String(non_null[0].to_string()));
                return Ok(TypeExpr::Option(Box::new(
                    self.lower_type(&Value::Object(inner), hint)?,
                )));
            }
        }

        if let Some(branches) = alternatives(object) {
            let non_null = branches
                .iter()
                .filter(|branch| {
                    branch
                        .as_object()
                        .and_then(schema_type)
                        .is_none_or(|kind| kind != "null")
                })
                .cloned()
                .collect::<Vec<_>>();
            if non_null.len() + 1 == branches.len() {
                let inner = if non_null.len() == 1 {
                    self.lower_type(&non_null[0], hint)?
                } else {
                    let mut synthetic = object.clone();
                    synthetic.insert("anyOf".to_string(), Value::Array(non_null));
                    synthetic.remove("oneOf");
                    let name = self.add_synthetic(hint, Value::Object(synthetic));
                    TypeExpr::Named(name)
                };
                return Ok(TypeExpr::Option(Box::new(inner)));
            }

            let name = self.add_synthetic(hint, schema.clone());
            return Ok(TypeExpr::Named(name));
        }

        match schema_type(object) {
            Some("string") => Ok(TypeExpr::String),
            Some("integer") => Ok(TypeExpr::Int),
            Some("number") => Ok(TypeExpr::Float),
            Some("boolean") => Ok(TypeExpr::Bool),
            Some("null") => Ok(TypeExpr::Nil),
            Some("array") => {
                let items = object
                    .get("items")
                    .unwrap_or(&Value::Object(Map::new()))
                    .clone();
                let item = Box::new(self.lower_type(&items, &format!("{hint}Item"))?);
                if object.get("minItems").and_then(Value::as_u64).unwrap_or(0) >= 1 {
                    Ok(TypeExpr::NonEmptyList(item))
                } else {
                    Ok(TypeExpr::List(item))
                }
            }
            Some("object") => {
                let properties = object.get("properties").and_then(Value::as_object);
                if properties.is_some_and(|properties| !properties.is_empty()) {
                    let name = self.add_synthetic(hint, schema.clone());
                    Ok(TypeExpr::Named(name))
                } else {
                    let value_type = match object.get("additionalProperties") {
                        Some(Value::Object(schema)) => self
                            .lower_type(&Value::Object(schema.clone()), &format!("{hint}Value"))?,
                        _ => TypeExpr::JsonValue,
                    };
                    Ok(TypeExpr::Dict(Box::new(value_type)))
                }
            }
            Some(other) => Err(format!("unsupported JSON Schema type {other:?} at {hint}")),
            None => Ok(TypeExpr::JsonValue),
        }
    }

    fn add_synthetic(&mut self, hint: &str, schema: Value) -> String {
        let base = type_name(hint);
        if let Some(existing) = self.schemas.get(&base) {
            if existing == &schema {
                return base;
            }
        } else {
            self.schemas.insert(base.clone(), schema);
            return base;
        }

        for suffix in 2.. {
            let candidate = format!("{base}{suffix}");
            if let Some(existing) = self.schemas.get(&candidate) {
                if existing == &schema {
                    return candidate;
                }
            } else {
                self.schemas.insert(candidate.clone(), schema);
                return candidate;
            }
        }
        unreachable!()
    }
}

fn validate_references(value: &Value, definitions: &Map<String, Value>) -> Result<(), String> {
    match value {
        Value::Object(object) => {
            if let Some(reference) = object.get("$ref").and_then(Value::as_str) {
                let name = reference
                    .strip_prefix("#/$defs/")
                    .ok_or_else(|| format!("unsupported external reference: {reference}"))?;
                if !definitions.contains_key(name) {
                    return Err(format!("reference points to missing definition {name}"));
                }
            }
            for child in object.values() {
                validate_references(child, definitions)?;
            }
        }
        Value::Array(values) => {
            for child in values {
                validate_references(child, definitions)?;
            }
        }
        _ => {}
    }
    Ok(())
}

fn schema_object<'a>(schema: &'a Value, location: &str) -> Result<&'a Map<String, Value>, String> {
    schema
        .as_object()
        .ok_or_else(|| format!("schema at {location} must be an object"))
}

fn alternatives(schema: &Map<String, Value>) -> Option<&[Value]> {
    schema
        .get("anyOf")
        .or_else(|| schema.get("oneOf"))
        .and_then(Value::as_array)
        .map(Vec::as_slice)
}

fn schema_type(schema: &Map<String, Value>) -> Option<&str> {
    schema.get("type").and_then(Value::as_str)
}

fn primitive_schema_type(schema: &Map<String, Value>) -> Option<TypeExpr> {
    match schema_type(schema)? {
        "string" => Some(TypeExpr::String),
        "integer" => Some(TypeExpr::Int),
        "number" => Some(TypeExpr::Float),
        "boolean" => Some(TypeExpr::Bool),
        "null" => Some(TypeExpr::Nil),
        _ => None,
    }
}

fn direct_reference(schema: &Map<String, Value>) -> Option<String> {
    if let Some(reference) = schema.get("$ref").and_then(Value::as_str) {
        return reference.strip_prefix("#/$defs/").map(str::to_string);
    }
    let all_of = schema.get("allOf")?.as_array()?;
    if all_of.len() == 1 {
        return all_of[0]
            .as_object()
            .and_then(|object| object.get("$ref"))
            .and_then(Value::as_str)
            .and_then(|reference| reference.strip_prefix("#/$defs/"))
            .map(str::to_string);
    }
    None
}

fn literal_from_schema(schema: &Map<String, Value>) -> Option<Literal> {
    schema
        .get("const")
        .or_else(|| {
            let values = schema.get("enum")?.as_array()?;
            (values.len() == 1).then(|| &values[0])
        })
        .and_then(Literal::from_json)
}

fn property_literal(schema: &Map<String, Value>, key: &str) -> Option<Literal> {
    schema
        .get("properties")?
        .as_object()?
        .get(key)?
        .as_object()
        .and_then(literal_from_schema)
}

fn detect_discriminator(branches: &[Value]) -> Option<String> {
    let mut candidates = BTreeMap::<String, (usize, BTreeSet<String>)>::new();
    let mut known_branches = 0;
    for branch in branches {
        let Some(object) = branch.as_object() else {
            continue;
        };
        let Some(properties) = object.get("properties").and_then(Value::as_object) else {
            continue;
        };
        let literals = properties
            .iter()
            .filter_map(|(key, property)| {
                property
                    .as_object()
                    .and_then(literal_from_schema)
                    .map(|literal| (key, literal))
            })
            .collect::<Vec<_>>();
        if !literals.is_empty() {
            known_branches += 1;
        }
        for (key, literal) in literals {
            let candidate = candidates.entry(key.clone()).or_default();
            candidate.0 += 1;
            candidate.1.insert(format!("{literal:?}"));
        }
    }
    candidates
        .into_iter()
        .find(|(_, (count, values))| {
            *count == known_branches && known_branches > 0 && values.len() > 1
        })
        .map(|(key, _)| key)
}

fn merge_object_schema(
    target: &mut Map<String, Value>,
    source: &Map<String, Value>,
    definitions: &BTreeMap<String, Value>,
    visiting: &mut BTreeSet<String>,
) -> Result<(), String> {
    if let Some(reference) = source.get("$ref").and_then(Value::as_str) {
        let name = reference
            .strip_prefix("#/$defs/")
            .ok_or_else(|| format!("unsupported external reference: {reference}"))?;
        if visiting.insert(name.to_string()) {
            let resolved = definitions
                .get(name)
                .ok_or_else(|| format!("reference points to missing definition {name}"))?;
            merge_object_schema(
                target,
                schema_object(resolved, name)?,
                definitions,
                visiting,
            )?;
            visiting.remove(name);
        }
    }

    if let Some(all_of) = source.get("allOf").and_then(Value::as_array) {
        for schema in all_of {
            merge_object_schema(
                target,
                schema_object(schema, "allOf")?,
                definitions,
                visiting,
            )?;
        }
    }

    if let Some(properties) = source.get("properties").and_then(Value::as_object) {
        let target_properties = target
            .entry("properties")
            .or_insert_with(|| Value::Object(Map::new()))
            .as_object_mut()
            .expect("properties initialized as object");
        for (name, schema) in properties {
            target_properties.insert(name.clone(), schema.clone());
        }
    }

    if let Some(required) = source.get("required").and_then(Value::as_array) {
        let target_required = target
            .entry("required")
            .or_insert_with(|| Value::Array(Vec::new()))
            .as_array_mut()
            .expect("required initialized as array");
        for field in required {
            if !target_required.contains(field) {
                target_required.push(field.clone());
            }
        }
    }

    if let Some(additional) = source.get("additionalProperties") {
        target.insert("additionalProperties".to_string(), additional.clone());
    }
    target.insert("type".to_string(), Value::String("object".to_string()));
    Ok(())
}

fn is_object_schema(schema: &Map<String, Value>) -> bool {
    schema_type(schema) == Some("object")
        || schema.contains_key("properties")
        || schema.contains_key("allOf")
}

fn variant_fragment(
    schema: &Map<String, Value>,
    literal: Option<&Literal>,
    index: usize,
) -> String {
    if let Some(title) = schema.get("title").and_then(Value::as_str) {
        return title.to_upper_camel_case();
    }
    if let Some(literal) = literal {
        return literal.constructor_fragment();
    }
    if let Some(reference) = direct_reference(schema) {
        return reference;
    }
    match schema_type(schema) {
        Some("string") => "String".to_string(),
        Some("integer") => "Integer".to_string(),
        Some("number") => "Number".to_string(),
        Some("boolean") => "Boolean".to_string(),
        Some("null") => "Null".to_string(),
        Some("array") => "Array".to_string(),
        Some("object") => "Object".to_string(),
        _ => format!("Variant{}", index + 1),
    }
}

fn constructor_name(owner: &str, fragment: &str) -> String {
    format!("{}Variant{}", type_name(owner), type_name(fragment))
}

fn unique_variant_names(variants: &mut [Variant]) {
    let mut counts = BTreeMap::<String, usize>::new();
    for variant in variants {
        let count = counts.entry(variant.name.clone()).or_default();
        *count += 1;
        if *count > 1 {
            variant.name.push_str(&count.to_string());
        }
    }
}

fn type_name(name: &str) -> String {
    let mut name = name.to_upper_camel_case();
    if name
        .chars()
        .next()
        .is_some_and(|character| character.is_ascii_digit())
    {
        name.insert_str(0, "Type");
    }
    name
}

fn field_name(name: &str) -> String {
    let mut name = name.to_snake_case();
    if matches!(
        name.as_str(),
        "as" | "assert"
            | "case"
            | "const"
            | "fn"
            | "if"
            | "import"
            | "let"
            | "opaque"
            | "panic"
            | "pub"
            | "todo"
            | "type"
            | "use"
    ) {
        name.push('_');
    }
    name
}

impl TypeExpr {
    fn type_name(&self) -> &'static str {
        match self {
            Self::String => "string",
            Self::Int => "integer",
            Self::Float => "number",
            Self::Bool => "boolean",
            Self::Nil => "null",
            _ => "complex",
        }
    }
}

impl Literal {
    fn from_json(value: &Value) -> Option<Self> {
        match value {
            Value::String(value) => Some(Self::String(value.clone())),
            Value::Number(value) => value.as_i64().map(Self::Int),
            Value::Bool(value) => Some(Self::Bool(*value)),
            Value::Null => Some(Self::Nil),
            _ => None,
        }
    }

    fn type_name(&self) -> &'static str {
        match self {
            Self::String(_) => "string",
            Self::Int(_) => "integer",
            Self::Bool(_) => "boolean",
            Self::Nil => "null",
        }
    }

    fn constructor_fragment(&self) -> String {
        match self {
            Self::String(value) => value.to_upper_camel_case(),
            Self::Int(value) if *value < 0 => format!("Negative{}", value.unsigned_abs()),
            Self::Int(value) => format!("Value{value}"),
            Self::Bool(true) => "True".to_string(),
            Self::Bool(false) => "False".to_string(),
            Self::Nil => "Null".to_string(),
        }
    }
}

fn render(model: &Model) -> String {
    let mut output = String::from(
        "// This file is generated. Do not edit by hand.\n\n\
         import acp/json_value\n\
         import gleam/dict\n\
         import gleam/dynamic/decode.{type Decoder}\n\
         import gleam/json.{type Json}\n\
         import gleam/option\n\n",
    );

    output.push_str(
        "fn string_literal_decoder(expected: String) -> Decoder(Nil) {\n\
         \x20 decode.string\n\
         \x20 |> decode.then(fn(actual) {\n\
         \x20   case actual == expected {\n\
         \x20     True -> decode.success(Nil)\n\
         \x20     False -> decode.failure(Nil, expected: expected)\n\
         \x20   }\n\
         \x20 })\n\
         }\n\n\
         fn int_literal_decoder(expected: Int) -> Decoder(Nil) {\n\
         \x20 decode.int\n\
         \x20 |> decode.then(fn(actual) {\n\
         \x20   case actual == expected {\n\
         \x20     True -> decode.success(Nil)\n\
         \x20     False -> decode.failure(Nil, expected: \"integer literal\")\n\
         \x20   }\n\
         \x20 })\n\
         }\n\n",
    );

    for definition in model.definitions.values() {
        render_type(&mut output, definition);
        render_decoder(&mut output, definition);
        render_encoder(&mut output, definition);
    }
    output
}

fn render_type(output: &mut String, definition: &Definition) {
    match &definition.kind {
        DefinitionKind::Alias(ty) => {
            output.push_str(&format!(
                "pub type {} = {}\n\n",
                definition.name,
                render_type_expr(ty)
            ));
        }
        DefinitionKind::Record(fields) => {
            output.push_str(&format!("pub type {} {{\n", definition.name));
            if fields.iter().all(|field| field.constant.is_some()) {
                output.push_str(&format!("  {}\n", definition.name));
            } else {
                output.push_str(&format!("  {}(\n", definition.name));
                for field in fields.iter().filter(|field| field.constant.is_none()) {
                    output.push_str(&format!(
                        "    {}: {},\n",
                        field.name,
                        render_type_expr(&field.ty)
                    ));
                }
                output.push_str("  )\n");
            }
            output.push_str("}\n\n");
        }
        DefinitionKind::Union { variants, .. } => {
            output.push_str(&format!("pub type {} {{\n", definition.name));
            for variant in variants {
                match &variant.payload {
                    VariantPayload::Unit => output.push_str(&format!("  {}\n", variant.name)),
                    VariantPayload::Value(ty) => {
                        output.push_str(&format!("  {}({})\n", variant.name, render_type_expr(ty)))
                    }
                    VariantPayload::Record(fields) => {
                        output.push_str(&format!("  {}(\n", variant.name));
                        for field in fields.iter().filter(|field| field.constant.is_none()) {
                            output.push_str(&format!(
                                "    {}: {},\n",
                                field.name,
                                render_type_expr(&field.ty)
                            ));
                        }
                        output.push_str("  )\n");
                    }
                    VariantPayload::UnknownJson => {
                        output.push_str(&format!("  {}(json_value.JsonValue)\n", variant.name))
                    }
                }
            }
            output.push_str("}\n\n");
        }
    }
}

fn render_decoder(output: &mut String, definition: &Definition) {
    let function = decoder_name(&definition.name);
    output.push_str(&format!(
        "pub fn {function}() -> Decoder({}) {{\n",
        definition.name
    ));
    match &definition.kind {
        DefinitionKind::Alias(ty) => {
            output.push_str(&format!("  {}\n", render_decoder_expr(ty)));
        }
        DefinitionKind::Record(fields) => {
            render_record_decoder_body(output, &definition.name, fields, 2);
        }
        DefinitionKind::Union {
            discriminator: Some(discriminator),
            variants,
        } => render_tagged_union_decoder(output, definition, discriminator, variants),
        DefinitionKind::Union {
            discriminator: None,
            variants,
        } => render_untagged_union_decoder(output, variants),
    }
    output.push_str("}\n\n");
}

fn render_record_decoder_body(
    output: &mut String,
    constructor: &str,
    fields: &[Field],
    indent: usize,
) {
    let prefix = " ".repeat(indent);
    for field in fields {
        if let Some(literal) = &field.constant {
            output.push_str(&format!(
                "{prefix}use _ <- decode.field({}, {})\n",
                gleam_string(&field.wire_name),
                render_literal_decoder(literal)
            ));
        } else {
            output.push_str(&format!(
                "{prefix}use {} <- {}\n",
                field.name,
                render_field_decoder(field)
            ));
        }
    }
    let values = fields
        .iter()
        .filter(|field| field.constant.is_none())
        .map(|field| format!("{}:", field.name))
        .collect::<Vec<_>>()
        .join(", ");
    if values.is_empty() {
        output.push_str(&format!("{prefix}decode.success({constructor})\n"));
    } else {
        output.push_str(&format!(
            "{prefix}decode.success({constructor}({values}))\n"
        ));
    }
}

fn render_tagged_union_decoder(
    output: &mut String,
    definition: &Definition,
    discriminator: &str,
    variants: &[Variant],
) {
    let literal_type = variants
        .iter()
        .find_map(|variant| variant.wire_value.as_ref())
        .map(Literal::type_name)
        .unwrap_or("string");
    let decoder = match literal_type {
        "integer" => "decode.int",
        _ => "decode.string",
    };
    output.push_str(&format!(
        "  use discriminator <- decode.field({}, {decoder})\n  case discriminator {{\n",
        gleam_string(discriminator)
    ));
    let mut groups = BTreeMap::<String, Vec<&Variant>>::new();
    for variant in variants {
        if let Some(value) = &variant.wire_value {
            groups
                .entry(render_literal_pattern(value))
                .or_default()
                .push(variant);
        }
    }
    for (pattern, group) in groups {
        output.push_str(&format!("    {pattern} -> {{\n"));
        if group.len() == 1 {
            render_variant_decoder_body(output, &group[0].name, &group[0].payload, 6);
        } else {
            let decoders = group
                .iter()
                .map(|variant| render_variant_decoder_expr(variant))
                .collect::<Vec<_>>();
            output.push_str(&format!("      decode.one_of({}, or: [\n", decoders[0]));
            for decoder in &decoders[1..] {
                output.push_str(&format!("        {decoder},\n"));
            }
            output.push_str("      ])\n");
        }
        output.push_str("    }\n");
    }
    if let Some(other) = variants.iter().find(|variant| {
        variant.wire_value.is_none() && matches!(variant.payload, VariantPayload::UnknownJson)
    }) {
        output.push_str(&format!(
            "    _ -> json_value.decoder() |> decode.map({})\n",
            other.name
        ));
    } else {
        output.push_str(&format!(
            "    _ -> decode.failure(json_value.decoder_placeholder(), expected: {})\n",
            gleam_string(&definition.name)
        ));
    }
    output.push_str("  }\n");
}

fn render_untagged_union_decoder(output: &mut String, variants: &[Variant]) {
    let decoders = variants
        .iter()
        .map(render_variant_decoder_expr)
        .collect::<Vec<_>>();
    if let Some((first, rest)) = decoders.split_first() {
        output.push_str(&format!("  decode.one_of({first}, or: [\n"));
        for decoder in rest {
            output.push_str(&format!("    {decoder},\n"));
        }
        output.push_str("  ])\n");
    }
}

fn render_variant_decoder_expr(variant: &Variant) -> String {
    match &variant.payload {
        VariantPayload::Unit => {
            if let Some(literal) = &variant.wire_value {
                format!(
                    "{} |> decode.map(fn(_) {{ {} }})",
                    render_literal_decoder(literal),
                    variant.name
                )
            } else {
                format!(
                    "decode.optional(decode.dynamic) |> decode.map(fn(_) {{ {} }})",
                    variant.name
                )
            }
        }
        VariantPayload::Value(ty) => format!(
            "{} |> decode.map({})",
            render_decoder_expr(ty),
            variant.name
        ),
        VariantPayload::Record(fields) => render_inline_record_decoder(&variant.name, fields),
        VariantPayload::UnknownJson => {
            format!("json_value.decoder() |> decode.map({})", variant.name)
        }
    }
}

fn render_variant_decoder_body(
    output: &mut String,
    constructor: &str,
    payload: &VariantPayload,
    indent: usize,
) {
    let prefix = " ".repeat(indent);
    match payload {
        VariantPayload::Unit => {
            output.push_str(&format!("{prefix}decode.success({constructor})\n"))
        }
        VariantPayload::Value(ty) => output.push_str(&format!(
            "{prefix}{} |> decode.map({constructor})\n",
            render_decoder_expr(ty)
        )),
        VariantPayload::Record(fields) => {
            render_record_decoder_body(output, constructor, fields, indent)
        }
        VariantPayload::UnknownJson => output.push_str(&format!(
            "{prefix}json_value.decoder() |> decode.map({constructor})\n"
        )),
    }
}

fn render_inline_record_decoder(constructor: &str, fields: &[Field]) -> String {
    let mut output = String::from("{\n");
    for field in fields {
        if let Some(literal) = &field.constant {
            output.push_str(&format!(
                "      use _ <- decode.field({}, {})\n",
                gleam_string(&field.wire_name),
                render_literal_decoder(literal)
            ));
        } else {
            output.push_str(&format!(
                "      use {} <- {}\n",
                field.name,
                render_field_decoder(field)
            ));
        }
    }
    let values = fields
        .iter()
        .filter(|field| field.constant.is_none())
        .map(|field| format!("{}:", field.name))
        .collect::<Vec<_>>()
        .join(", ");
    if values.is_empty() {
        output.push_str(&format!("      decode.success({constructor})\n    }}"));
    } else {
        output.push_str(&format!(
            "      decode.success({constructor}({values}))\n    }}"
        ));
    }
    output
}

fn render_encoder(output: &mut String, definition: &Definition) {
    let function = encoder_name(&definition.name);
    output.push_str(&format!(
        "pub fn {function}(value: {}) -> Json {{\n",
        definition.name
    ));
    match &definition.kind {
        DefinitionKind::Alias(ty) => {
            output.push_str(&format!("  {}\n", render_encoder_expr(ty, "value")));
        }
        DefinitionKind::Record(fields) => {
            render_record_encoder_body(output, fields, "value", 2, &[]);
        }
        DefinitionKind::Union {
            discriminator,
            variants,
        } => {
            output.push_str("  case value {\n");
            for variant in variants {
                render_variant_encoder(output, discriminator.as_deref(), variant);
            }
            output.push_str("  }\n");
        }
    }
    output.push_str("}\n\n");
}

fn render_variant_encoder(output: &mut String, discriminator: Option<&str>, variant: &Variant) {
    match &variant.payload {
        VariantPayload::Unit => {
            output.push_str(&format!("    {} -> ", variant.name));
            if let (Some(key), Some(value)) = (discriminator, &variant.wire_value) {
                output.push_str(&format!(
                    "json.object([#({}, {})])\n",
                    gleam_string(key),
                    render_literal_encoder(value)
                ));
            } else if let Some(value) = &variant.wire_value {
                output.push_str(&format!("{}\n", render_literal_encoder(value)));
            } else {
                output.push_str("json.null()\n");
            }
        }
        VariantPayload::Value(ty) => {
            let binding = if matches!(ty, TypeExpr::Nil) {
                "_inner"
            } else {
                "inner"
            };
            output.push_str(&format!(
                "    {}({binding}) -> {}\n",
                variant.name,
                render_encoder_expr(ty, binding)
            ));
        }
        VariantPayload::Record(fields) => {
            let pattern = fields
                .iter()
                .filter(|field| field.constant.is_none())
                .map(|field| format!("{}:", field.name))
                .collect::<Vec<_>>()
                .join(", ");
            output.push_str(&format!("    {}({pattern}) -> {{\n", variant.name));
            let extra = discriminator
                .zip(variant.wire_value.as_ref())
                .into_iter()
                .collect::<Vec<_>>();
            render_record_encoder_body(output, fields, "", 6, &extra);
            output.push_str("    }\n");
        }
        VariantPayload::UnknownJson => output.push_str(&format!(
            "    {}(raw) -> json_value.to_json(raw)\n",
            variant.name
        )),
    }
}

fn render_record_encoder_body(
    output: &mut String,
    fields: &[Field],
    accessor: &str,
    indent: usize,
    extra: &[(&str, &Literal)],
) {
    let prefix = " ".repeat(indent);
    output.push_str(&format!("{prefix}let fields = [\n"));
    for (key, value) in extra {
        output.push_str(&format!(
            "{prefix}  #({}, {}),\n",
            gleam_string(key),
            render_literal_encoder(value)
        ));
    }
    for field in fields {
        if let Some(constant) = &field.constant {
            output.push_str(&format!(
                "{prefix}  #({}, {}),\n",
                gleam_string(&field.wire_name),
                render_literal_encoder(constant)
            ));
        } else if !matches!(field.ty, TypeExpr::Option(_)) {
            output.push_str(&format!(
                "{prefix}  #({}, {}),\n",
                gleam_string(&field.wire_name),
                render_encoder_expr(&field.ty, &field_access(accessor, &field.name))
            ));
        }
    }
    output.push_str(&format!("{prefix}]\n"));
    for field in fields
        .iter()
        .filter(|field| field.constant.is_none() && matches!(field.ty, TypeExpr::Option(_)))
    {
        let TypeExpr::Option(inner) = &field.ty else {
            unreachable!()
        };
        output.push_str(&format!(
            "{prefix}let fields = case {} {{\n\
             {prefix}  option.Some(inner) -> [#({}, {}), ..fields]\n\
             {prefix}  option.None -> fields\n\
             {prefix}}}\n",
            field_access(accessor, &field.name),
            gleam_string(&field.wire_name),
            render_encoder_expr(inner, "inner")
        ));
    }
    output.push_str(&format!("{prefix}json.object(fields)\n"));
}

fn field_access(accessor: &str, field: &str) -> String {
    if accessor.is_empty() {
        field.to_string()
    } else {
        format!("{accessor}.{field}")
    }
}

fn render_field_decoder(field: &Field) -> String {
    match &field.ty {
        TypeExpr::Option(inner) => format!(
            "decode.optional_field({}, option.None, {} |> decode.map(option.Some))",
            gleam_string(&field.wire_name),
            render_decoder_expr(inner)
        ),
        ty => format!(
            "decode.field({}, {})",
            gleam_string(&field.wire_name),
            render_decoder_expr(ty)
        ),
    }
}

fn render_type_expr(ty: &TypeExpr) -> String {
    match ty {
        TypeExpr::String => "String".to_string(),
        TypeExpr::Int => "Int".to_string(),
        TypeExpr::Float => "Float".to_string(),
        TypeExpr::Bool => "Bool".to_string(),
        TypeExpr::Nil => "Nil".to_string(),
        TypeExpr::JsonValue => "json_value.JsonValue".to_string(),
        TypeExpr::Named(name) => name.clone(),
        TypeExpr::List(inner) | TypeExpr::NonEmptyList(inner) => {
            format!("List({})", render_type_expr(inner))
        }
        TypeExpr::Dict(inner) => format!("dict.Dict(String, {})", render_type_expr(inner)),
        TypeExpr::Option(inner) => format!("option.Option({})", render_type_expr(inner)),
    }
}

fn render_decoder_expr(ty: &TypeExpr) -> String {
    match ty {
        TypeExpr::String => "decode.string".to_string(),
        TypeExpr::Int => "decode.int".to_string(),
        TypeExpr::Float => "json_value.number_decoder()".to_string(),
        TypeExpr::Bool => "decode.bool".to_string(),
        TypeExpr::Nil => "json_value.null_decoder()".to_string(),
        TypeExpr::JsonValue => "json_value.decoder()".to_string(),
        TypeExpr::Named(name) => format!("{}()", decoder_name(name)),
        TypeExpr::List(inner) => format!("decode.list(of: {})", render_decoder_expr(inner)),
        TypeExpr::NonEmptyList(inner) => format!(
            "decode.list(of: {}) |> decode.then(fn(items) {{ case items {{ [] -> decode.failure([], expected: \"non-empty list\") [_, ..] -> decode.success(items) }} }})",
            render_decoder_expr(inner)
        ),
        TypeExpr::Dict(inner) => {
            format!("decode.dict(decode.string, {})", render_decoder_expr(inner))
        }
        TypeExpr::Option(inner) => format!("decode.optional({})", render_decoder_expr(inner)),
    }
}

fn render_encoder_expr(ty: &TypeExpr, value: &str) -> String {
    match ty {
        TypeExpr::String => format!("json.string({value})"),
        TypeExpr::Int => format!("json.int({value})"),
        TypeExpr::Float => format!("json.float({value})"),
        TypeExpr::Bool => format!("json.bool({value})"),
        TypeExpr::Nil => "json.null()".to_string(),
        TypeExpr::JsonValue => format!("json_value.to_json({value})"),
        TypeExpr::Named(name) => format!("{}({value})", encoder_name(name)),
        TypeExpr::List(inner) | TypeExpr::NonEmptyList(inner) => format!(
            "json.array({value}, of: fn(inner) {{ {} }})",
            render_encoder_expr(inner, "inner")
        ),
        TypeExpr::Dict(inner) => format!(
            "json.dict({value}, fn(key) {{ key }}, fn(inner) {{ {} }})",
            render_encoder_expr(inner, "inner")
        ),
        TypeExpr::Option(inner) => format!(
            "json.nullable({value}, of: fn(inner) {{ {} }})",
            render_encoder_expr(inner, "inner")
        ),
    }
}

fn render_literal_decoder(literal: &Literal) -> String {
    match literal {
        Literal::String(value) => format!("string_literal_decoder({})", gleam_string(value)),
        Literal::Int(value) => format!("int_literal_decoder({value})"),
        Literal::Bool(true) => "decode.bool |> decode.then(fn(value) { case value { True -> decode.success(Nil) False -> decode.failure(Nil, expected: \"true\") } })".to_string(),
        Literal::Bool(false) => "decode.bool |> decode.then(fn(value) { case value { False -> decode.success(Nil) True -> decode.failure(Nil, expected: \"false\") } })".to_string(),
        Literal::Nil => "json_value.null_decoder()".to_string(),
    }
}

fn render_literal_encoder(literal: &Literal) -> String {
    match literal {
        Literal::String(value) => format!("json.string({})", gleam_string(value)),
        Literal::Int(value) => format!("json.int({value})"),
        Literal::Bool(value) => format!("json.bool({value})"),
        Literal::Nil => "json.null()".to_string(),
    }
}

fn render_literal_pattern(literal: &Literal) -> String {
    match literal {
        Literal::String(value) => gleam_string(value),
        Literal::Int(value) => value.to_string(),
        Literal::Bool(value) => value.to_string().to_upper_camel_case(),
        Literal::Nil => "Nil".to_string(),
    }
}

fn decoder_name(name: &str) -> String {
    format!("{}_decoder", name.to_snake_case())
}

fn encoder_name(name: &str) -> String {
    format!("{}_to_json", name.to_snake_case())
}

fn gleam_string(value: &str) -> String {
    serde_json::to_string(value).expect("strings always serialize")
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rejects_a_dangling_reference() {
        let schema = r##"{
          "$schema": "https://json-schema.org/draft/2020-12/schema",
          "$defs": { "Broken": { "$ref": "#/$defs/Missing" } }
        }"##;

        let error = generate(schema).expect_err("dangling ref must fail");

        assert!(error.contains("missing definition Missing"));
    }

    #[test]
    fn generates_a_record_and_open_enum() {
        let schema = r##"{
          "$schema": "https://json-schema.org/draft/2020-12/schema",
          "title": "Example",
          "$defs": {
            "Id": { "type": "string" },
            "Kind": { "anyOf": [
              { "type": "string", "const": "known" },
              { "type": "string" }
            ] },
            "Thing": {
              "type": "object",
              "properties": {
                "id": { "$ref": "#/$defs/Id" },
                "kind": { "$ref": "#/$defs/Kind" }
              },
              "required": ["id"]
            }
          },
          "anyOf": [{ "$ref": "#/$defs/Thing" }]
        }"##;

        let output = generate(schema).expect("generate");

        assert!(output.contains("pub type Thing"));
        assert!(output.contains("kind: option.Option(Kind)"));
        assert!(output.contains("KindVariantKnown"));
        assert!(output.contains("KindVariantUnknown(String)"));
    }
}
