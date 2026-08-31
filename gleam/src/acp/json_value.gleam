import gleam/dict.{type Dict}
import gleam/dynamic/decode.{type Decoder}
import gleam/int
import gleam/json.{type Json}
import gleam/option

/// Any JSON value, retained in a form that can be encoded again.
pub type JsonValue {
  Null
  Bool(Bool)
  Int(Int)
  Float(Float)
  String(String)
  Array(List(JsonValue))
  Object(Dict(String, JsonValue))
}

pub fn decoder() -> Decoder(JsonValue) {
  use <- decode.recursive
  decode.one_of(decode.string |> decode.map(String), or: [
    decode.bool |> decode.map(Bool),
    decode.int |> decode.map(Int),
    decode.float |> decode.map(Float),
    decode.list(of: decoder()) |> decode.map(Array),
    decode.dict(decode.string, decoder()) |> decode.map(Object),
    null_decoder() |> decode.map(fn(_) { Null }),
  ])
}

pub fn to_json(value: JsonValue) -> Json {
  case value {
    Null -> json.null()
    Bool(value) -> json.bool(value)
    Int(value) -> json.int(value)
    Float(value) -> json.float(value)
    String(value) -> json.string(value)
    Array(values) -> json.array(values, of: to_json)
    Object(values) -> json.dict(values, fn(key) { key }, to_json)
  }
}

pub fn number_decoder() -> Decoder(Float) {
  decode.one_of(decode.float, or: [decode.int |> decode.map(int.to_float)])
}

pub fn null_decoder() -> Decoder(Nil) {
  decode.optional(decode.dynamic)
  |> decode.then(fn(value) {
    case value {
      option.None -> decode.success(Nil)
      option.Some(_) -> decode.failure(Nil, expected: "Null")
    }
  })
}

/// Internal placeholder used only when constructing a decoder failure.
@external(erlang, "acp_json_value_ffi", "decoder_placeholder")
@external(javascript, "./json_value_ffi.mjs", "decoderPlaceholder")
pub fn decoder_placeholder() -> a
