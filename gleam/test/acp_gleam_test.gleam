import acp/json_value
import acp/v1
import acp/v2 as acp
import gleam/json
import gleam/option
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn v1_closed_union_rejects_unknown_discriminator_test() {
  let assert Error(_) =
    json.parse("{\"type\":\"future_content\"}", v1.content_block_decoder())
}

pub fn v1_request_id_round_trips_test() {
  let assert Ok(value) = json.parse("\"request-v1\"", v1.request_id_decoder())
  let encoded = value |> v1.request_id_to_json |> json.to_string

  assert json.parse(encoded, v1.request_id_decoder()) == Ok(value)
}

pub fn request_id_distinguishes_null_int_and_string_test() {
  assert json.parse("null", acp.request_id_decoder())
    == Ok(acp.RequestIdVariantNull(Nil))
  assert json.parse("42", acp.request_id_decoder())
    == Ok(acp.RequestIdVariantNumber(42))
  assert json.parse("\"request-42\"", acp.request_id_decoder())
    == Ok(acp.RequestIdVariantStr("request-42"))
}

pub fn open_enum_preserves_unknown_values_test() {
  assert json.parse("\"read\"", acp.tool_kind_decoder())
    == Ok(acp.ToolKindVariantRead)
  assert json.parse("\"future_kind\"", acp.tool_kind_decoder())
    == Ok(acp.ToolKindVariantUnknown("future_kind"))
}

pub fn arbitrary_json_round_trips_test() {
  let source = "{\"nested\":[null,true,1,2.5,\"text\"]}"
  let assert Ok(value) = json.parse(source, json_value.decoder())
  let encoded = value |> json_value.to_json |> json.to_string

  assert json.parse(encoded, json_value.decoder()) == Ok(value)
}

pub fn unknown_tagged_variant_round_trips_test() {
  let source = "{\"sessionUpdate\":\"future_update\",\"payload\":{\"x\":1}}"
  let assert Ok(value) = json.parse(source, acp.session_update_decoder())
  let encoded = value |> acp.session_update_to_json |> json.to_string

  assert json.parse(encoded, acp.session_update_decoder()) == Ok(value)
}

pub fn omitted_and_null_patch_values_remain_distinct_test() {
  let omitted =
    "{\"sessionUpdate\":\"tool_call_update\",\"toolCallId\":\"tool-1\"}"
  let explicit_null =
    "{\"sessionUpdate\":\"tool_call_update\",\"toolCallId\":\"tool-1\",\"title\":null}"
  let assert Ok(omitted_value) =
    json.parse(omitted, acp.session_update_decoder())
  let assert Ok(null_value) =
    json.parse(explicit_null, acp.session_update_decoder())

  case omitted_value, null_value {
    acp.SessionUpdateVariantToolCallUpdate(title: omitted_title, ..),
      acp.SessionUpdateVariantToolCallUpdate(title: null_title, ..)
    -> {
      assert omitted_title == option.None
      assert null_title == option.Some(option.None)
    }
    _, _ -> panic as "expected tool_call_update variants"
  }
}

pub fn non_empty_arrays_are_validated_test() {
  let source =
    "{\"sessionId\":\"session-1\",\"title\":\"Allow?\",\"options\":[]}"

  let assert Error(_) =
    json.parse(source, acp.request_permission_request_decoder())
}

pub fn directional_json_rpc_request_round_trips_test() {
  let source =
    "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"initialize\",\"params\":{\"protocolVersion\":2,\"info\":{\"name\":\"test-client\",\"version\":\"1.0\"}}}"
  let assert Ok(value) = json.parse(source, acp.acp_message_client_decoder())
  let encoded = value |> acp.acp_message_client_to_json |> json.to_string

  assert json.parse(encoded, acp.acp_message_client_decoder()) == Ok(value)
}
