// This file is generated. Do not edit by hand.

import acp/json_value
import gleam/dict
import gleam/dynamic/decode.{type Decoder}
import gleam/json.{type Json}
import gleam/option

fn string_literal_decoder(expected: String) -> Decoder(Nil) {
  decode.string
  |> decode.then(fn(actual) {
    case actual == expected {
      True -> decode.success(Nil)
      False -> decode.failure(Nil, expected: expected)
    }
  })
}

fn int_literal_decoder(expected: Int) -> Decoder(Nil) {
  decode.int
  |> decode.then(fn(actual) {
    case actual == expected {
      True -> decode.success(Nil)
      False -> decode.failure(Nil, expected: "integer literal")
    }
  })
}

pub type AbsolutePath =
  String

pub fn absolute_path_decoder() -> Decoder(AbsolutePath) {
  decode.string
}

pub fn absolute_path_to_json(value: AbsolutePath) -> Json {
  json.string(value)
}

pub type AcpMessage {
  AcpMessageVariantAgent(AcpMessageAgent)
  AcpMessageVariantClient(AcpMessageClient)
  AcpMessageVariantAgentBatchCall(List(AcpMessageAgentBatchCallItem))
  AcpMessageVariantAgentBatchResponse(List(AcpMessageAgentBatchResponseItem))
  AcpMessageVariantClientBatchCall(List(AcpMessageClientBatchCallItem))
  AcpMessageVariantClientBatchResponse(List(AcpMessageClientBatchResponseItem))
  AcpMessageVariantProtocolLevel(
    method: String,
    params: option.Option(option.Option(AcpMessageParams)),
  )
}

pub fn acp_message_decoder() -> Decoder(AcpMessage) {
  decode.one_of(
    acp_message_agent_decoder() |> decode.map(AcpMessageVariantAgent),
    or: [
      acp_message_client_decoder() |> decode.map(AcpMessageVariantClient),
      decode.list(of: acp_message_agent_batch_call_item_decoder())
        |> decode.then(fn(items) {
          case items {
            [] -> decode.failure([], expected: "non-empty list")
            [_, ..] -> decode.success(items)
          }
        })
        |> decode.map(AcpMessageVariantAgentBatchCall),
      decode.list(of: acp_message_agent_batch_response_item_decoder())
        |> decode.then(fn(items) {
          case items {
            [] -> decode.failure([], expected: "non-empty list")
            [_, ..] -> decode.success(items)
          }
        })
        |> decode.map(AcpMessageVariantAgentBatchResponse),
      decode.list(of: acp_message_client_batch_call_item_decoder())
        |> decode.then(fn(items) {
          case items {
            [] -> decode.failure([], expected: "non-empty list")
            [_, ..] -> decode.success(items)
          }
        })
        |> decode.map(AcpMessageVariantClientBatchCall),
      decode.list(of: acp_message_client_batch_response_item_decoder())
        |> decode.then(fn(items) {
          case items {
            [] -> decode.failure([], expected: "non-empty list")
            [_, ..] -> decode.success(items)
          }
        })
        |> decode.map(AcpMessageVariantClientBatchResponse),
      {
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use method <- decode.field("method", decode.string)
        use params <- decode.optional_field(
          "params",
          option.None,
          decode.optional(acp_message_params_decoder())
            |> decode.map(option.Some),
        )
        decode.success(AcpMessageVariantProtocolLevel(method:, params:))
      },
    ],
  )
}

pub fn acp_message_to_json(value: AcpMessage) -> Json {
  case value {
    AcpMessageVariantAgent(inner) -> acp_message_agent_to_json(inner)
    AcpMessageVariantClient(inner) -> acp_message_client_to_json(inner)
    AcpMessageVariantAgentBatchCall(inner) ->
      json.array(inner, of: fn(inner) {
        acp_message_agent_batch_call_item_to_json(inner)
      })
    AcpMessageVariantAgentBatchResponse(inner) ->
      json.array(inner, of: fn(inner) {
        acp_message_agent_batch_response_item_to_json(inner)
      })
    AcpMessageVariantClientBatchCall(inner) ->
      json.array(inner, of: fn(inner) {
        acp_message_client_batch_call_item_to_json(inner)
      })
    AcpMessageVariantClientBatchResponse(inner) ->
      json.array(inner, of: fn(inner) {
        acp_message_client_batch_response_item_to_json(inner)
      })
    AcpMessageVariantProtocolLevel(method:, params:) -> {
      let fields = [
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_params_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
  }
}

pub type AcpMessageAgent {
  AcpMessageAgentVariantRequest(
    id: RequestId,
    method: String,
    params: option.Option(option.Option(AcpMessageAgentParams)),
  )
  AcpMessageAgentVariantResponseResult(
    id: RequestId,
    result: AcpMessageAgentResult,
  )
  AcpMessageAgentVariantResponseError(error: Error, id: RequestId)
  AcpMessageAgentVariantNotification(
    method: String,
    params: option.Option(option.Option(AcpMessageAgentParams2)),
  )
}

pub fn acp_message_agent_decoder() -> Decoder(AcpMessageAgent) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
      use method <- decode.field("method", decode.string)
      use params <- decode.optional_field(
        "params",
        option.None,
        decode.optional(acp_message_agent_params_decoder())
          |> decode.map(option.Some),
      )
      decode.success(AcpMessageAgentVariantRequest(id:, method:, params:))
    },
    or: [
      {
        use id <- decode.field("id", request_id_decoder())
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use result <- decode.field("result", acp_message_agent_result_decoder())
        decode.success(AcpMessageAgentVariantResponseResult(id:, result:))
      },
      {
        use error <- decode.field("error", error_decoder())
        use id <- decode.field("id", request_id_decoder())
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        decode.success(AcpMessageAgentVariantResponseError(error:, id:))
      },
      {
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use method <- decode.field("method", decode.string)
        use params <- decode.optional_field(
          "params",
          option.None,
          decode.optional(acp_message_agent_params2_decoder())
            |> decode.map(option.Some),
        )
        decode.success(AcpMessageAgentVariantNotification(method:, params:))
      },
    ],
  )
}

pub fn acp_message_agent_to_json(value: AcpMessageAgent) -> Json {
  case value {
    AcpMessageAgentVariantRequest(id:, method:, params:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_agent_params_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentVariantResponseResult(id:, result:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #("result", acp_message_agent_result_to_json(result)),
      ]
      json.object(fields)
    }
    AcpMessageAgentVariantResponseError(error:, id:) -> {
      let fields = [
        #("error", error_to_json(error)),
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
      ]
      json.object(fields)
    }
    AcpMessageAgentVariantNotification(method:, params:) -> {
      let fields = [
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_agent_params2_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
  }
}

pub type AcpMessageAgentBatchCallItem {
  AcpMessageAgentBatchCallItemVariantRequest(
    id: RequestId,
    method: String,
    params: option.Option(option.Option(AcpMessageAgentBatchCallItemParams)),
  )
  AcpMessageAgentBatchCallItemVariantNotification(
    method: String,
    params: option.Option(option.Option(AcpMessageAgentBatchCallItemParams2)),
  )
  AcpMessageAgentBatchCallItemVariantProtocolLevelNotification(
    method: String,
    params: option.Option(option.Option(AcpMessageAgentBatchCallItemParams3)),
  )
}

pub fn acp_message_agent_batch_call_item_decoder() -> Decoder(
  AcpMessageAgentBatchCallItem,
) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
      use method <- decode.field("method", decode.string)
      use params <- decode.optional_field(
        "params",
        option.None,
        decode.optional(acp_message_agent_batch_call_item_params_decoder())
          |> decode.map(option.Some),
      )
      decode.success(AcpMessageAgentBatchCallItemVariantRequest(
        id:,
        method:,
        params:,
      ))
    },
    or: [
      {
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use method <- decode.field("method", decode.string)
        use params <- decode.optional_field(
          "params",
          option.None,
          decode.optional(acp_message_agent_batch_call_item_params2_decoder())
            |> decode.map(option.Some),
        )
        decode.success(AcpMessageAgentBatchCallItemVariantNotification(
          method:,
          params:,
        ))
      },
      {
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use method <- decode.field("method", decode.string)
        use params <- decode.optional_field(
          "params",
          option.None,
          decode.optional(acp_message_agent_batch_call_item_params3_decoder())
            |> decode.map(option.Some),
        )
        decode.success(
          AcpMessageAgentBatchCallItemVariantProtocolLevelNotification(
            method:,
            params:,
          ),
        )
      },
    ],
  )
}

pub fn acp_message_agent_batch_call_item_to_json(
  value: AcpMessageAgentBatchCallItem,
) -> Json {
  case value {
    AcpMessageAgentBatchCallItemVariantRequest(id:, method:, params:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_agent_batch_call_item_params_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentBatchCallItemVariantNotification(method:, params:) -> {
      let fields = [
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_agent_batch_call_item_params2_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentBatchCallItemVariantProtocolLevelNotification(
      method:,
      params:,
    ) -> {
      let fields = [
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_agent_batch_call_item_params3_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
  }
}

pub type AcpMessageAgentBatchCallItemParams {
  AcpMessageAgentBatchCallItemParamsVariantRequestPermissionRequest(
    RequestPermissionRequest,
  )
  AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationFormModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    requested_schema: ElicitationSchema,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
  AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationFormModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    request_id: RequestId,
    requested_schema: ElicitationSchema,
  )
  AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationUrlModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
    url: String,
  )
  AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    request_id: RequestId,
    url: String,
  )
  AcpMessageAgentBatchCallItemParamsVariantExtMethodRequest(ExtRequest)
  AcpMessageAgentBatchCallItemParamsVariantOther(json_value.JsonValue)
}

pub fn acp_message_agent_batch_call_item_params_decoder() -> Decoder(
  AcpMessageAgentBatchCallItemParams,
) {
  decode.one_of(
    request_permission_request_decoder()
      |> decode.map(
        AcpMessageAgentBatchCallItemParamsVariantRequestPermissionRequest,
      ),
    or: [
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use message <- decode.field("message", decode.string)
        use requested_schema <- decode.field(
          "requestedSchema",
          elicitation_schema_decoder(),
        )
        use session_id <- decode.field("sessionId", session_id_decoder())
        use tool_call_id <- decode.optional_field(
          "toolCallId",
          option.None,
          decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
        )
        decode.success(
          AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationFormModeSession(
            meta:,
            message:,
            requested_schema:,
            session_id:,
            tool_call_id:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use message <- decode.field("message", decode.string)
        use request_id <- decode.field("requestId", request_id_decoder())
        use requested_schema <- decode.field(
          "requestedSchema",
          elicitation_schema_decoder(),
        )
        decode.success(
          AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationFormModeRequest(
            meta:,
            message:,
            request_id:,
            requested_schema:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use elicitation_id <- decode.field(
          "elicitationId",
          elicitation_id_decoder(),
        )
        use message <- decode.field("message", decode.string)
        use session_id <- decode.field("sessionId", session_id_decoder())
        use tool_call_id <- decode.optional_field(
          "toolCallId",
          option.None,
          decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
        )
        use url <- decode.field("url", decode.string)
        decode.success(
          AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationUrlModeSession(
            meta:,
            elicitation_id:,
            message:,
            session_id:,
            tool_call_id:,
            url:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use elicitation_id <- decode.field(
          "elicitationId",
          elicitation_id_decoder(),
        )
        use message <- decode.field("message", decode.string)
        use request_id <- decode.field("requestId", request_id_decoder())
        use url <- decode.field("url", decode.string)
        decode.success(
          AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
            meta:,
            elicitation_id:,
            message:,
            request_id:,
            url:,
          ),
        )
      },
      ext_request_decoder()
        |> decode.map(AcpMessageAgentBatchCallItemParamsVariantExtMethodRequest),
      json_value.decoder()
        |> decode.map(AcpMessageAgentBatchCallItemParamsVariantOther),
    ],
  )
}

pub fn acp_message_agent_batch_call_item_params_to_json(
  value: AcpMessageAgentBatchCallItemParams,
) -> Json {
  case value {
    AcpMessageAgentBatchCallItemParamsVariantRequestPermissionRequest(inner) ->
      request_permission_request_to_json(inner)
    AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationFormModeSession(
      meta:,
      message:,
      requested_schema:,
      session_id:,
      tool_call_id:,
    ) -> {
      let fields = [
        #("message", json.string(message)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
        #("sessionId", session_id_to_json(session_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationFormModeRequest(
      meta:,
      message:,
      request_id:,
      requested_schema:,
    ) -> {
      let fields = [
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationUrlModeSession(
      meta:,
      elicitation_id:,
      message:,
      session_id:,
      tool_call_id:,
      url:,
    ) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("sessionId", session_id_to_json(session_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentBatchCallItemParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
      meta:,
      elicitation_id:,
      message:,
      request_id:,
      url:,
    ) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentBatchCallItemParamsVariantExtMethodRequest(inner) ->
      ext_request_to_json(inner)
    AcpMessageAgentBatchCallItemParamsVariantOther(raw) ->
      json_value.to_json(raw)
  }
}

pub type AcpMessageAgentBatchCallItemParams2 {
  AcpMessageAgentBatchCallItemParams2VariantUpdateSessionNotification(
    UpdateSessionNotification,
  )
  AcpMessageAgentBatchCallItemParams2VariantCompleteElicitationNotification(
    CompleteElicitationNotification,
  )
  AcpMessageAgentBatchCallItemParams2VariantExtNotification(ExtNotification)
}

pub fn acp_message_agent_batch_call_item_params2_decoder() -> Decoder(
  AcpMessageAgentBatchCallItemParams2,
) {
  decode.one_of(
    update_session_notification_decoder()
      |> decode.map(
        AcpMessageAgentBatchCallItemParams2VariantUpdateSessionNotification,
      ),
    or: [
      complete_elicitation_notification_decoder()
        |> decode.map(
          AcpMessageAgentBatchCallItemParams2VariantCompleteElicitationNotification,
        ),
      ext_notification_decoder()
        |> decode.map(AcpMessageAgentBatchCallItemParams2VariantExtNotification),
    ],
  )
}

pub fn acp_message_agent_batch_call_item_params2_to_json(
  value: AcpMessageAgentBatchCallItemParams2,
) -> Json {
  case value {
    AcpMessageAgentBatchCallItemParams2VariantUpdateSessionNotification(inner) ->
      update_session_notification_to_json(inner)
    AcpMessageAgentBatchCallItemParams2VariantCompleteElicitationNotification(
      inner,
    ) -> complete_elicitation_notification_to_json(inner)
    AcpMessageAgentBatchCallItemParams2VariantExtNotification(inner) ->
      ext_notification_to_json(inner)
  }
}

pub type AcpMessageAgentBatchCallItemParams3 {
  AcpMessageAgentBatchCallItemParams3VariantCancelRequestNotification(
    CancelRequestNotification,
  )
}

pub fn acp_message_agent_batch_call_item_params3_decoder() -> Decoder(
  AcpMessageAgentBatchCallItemParams3,
) {
  decode.one_of(
    cancel_request_notification_decoder()
      |> decode.map(
        AcpMessageAgentBatchCallItemParams3VariantCancelRequestNotification,
      ),
    or: [],
  )
}

pub fn acp_message_agent_batch_call_item_params3_to_json(
  value: AcpMessageAgentBatchCallItemParams3,
) -> Json {
  case value {
    AcpMessageAgentBatchCallItemParams3VariantCancelRequestNotification(inner) ->
      cancel_request_notification_to_json(inner)
  }
}

pub type AcpMessageAgentBatchResponseItem {
  AcpMessageAgentBatchResponseItemVariantResult(
    id: RequestId,
    result: AcpMessageAgentBatchResponseItemResult,
  )
  AcpMessageAgentBatchResponseItemVariantError(error: Error, id: RequestId)
}

pub fn acp_message_agent_batch_response_item_decoder() -> Decoder(
  AcpMessageAgentBatchResponseItem,
) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
      use result <- decode.field(
        "result",
        acp_message_agent_batch_response_item_result_decoder(),
      )
      decode.success(AcpMessageAgentBatchResponseItemVariantResult(id:, result:))
    },
    or: [
      {
        use error <- decode.field("error", error_decoder())
        use id <- decode.field("id", request_id_decoder())
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        decode.success(AcpMessageAgentBatchResponseItemVariantError(error:, id:))
      },
    ],
  )
}

pub fn acp_message_agent_batch_response_item_to_json(
  value: AcpMessageAgentBatchResponseItem,
) -> Json {
  case value {
    AcpMessageAgentBatchResponseItemVariantResult(id:, result:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #(
          "result",
          acp_message_agent_batch_response_item_result_to_json(result),
        ),
      ]
      json.object(fields)
    }
    AcpMessageAgentBatchResponseItemVariantError(error:, id:) -> {
      let fields = [
        #("error", error_to_json(error)),
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
      ]
      json.object(fields)
    }
  }
}

pub type AcpMessageAgentBatchResponseItemResult {
  AcpMessageAgentBatchResponseItemResultVariantInitializeResponse(
    InitializeResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantLoginAuthResponse(
    LoginAuthResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantLogoutAuthResponse(
    LogoutAuthResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantNewSessionResponse(
    NewSessionResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantListSessionsResponse(
    ListSessionsResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantDeleteSessionResponse(
    DeleteSessionResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantResumeSessionResponse(
    ResumeSessionResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantCloseSessionResponse(
    CloseSessionResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantSetSessionConfigOptionResponse(
    SetSessionConfigOptionResponse,
  )
  AcpMessageAgentBatchResponseItemResultVariantPromptResponse(PromptResponse)
  AcpMessageAgentBatchResponseItemResultVariantExtMethodResponse(ExtResponse)
}

pub fn acp_message_agent_batch_response_item_result_decoder() -> Decoder(
  AcpMessageAgentBatchResponseItemResult,
) {
  decode.one_of(
    initialize_response_decoder()
      |> decode.map(
        AcpMessageAgentBatchResponseItemResultVariantInitializeResponse,
      ),
    or: [
      login_auth_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantLoginAuthResponse,
        ),
      logout_auth_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantLogoutAuthResponse,
        ),
      new_session_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantNewSessionResponse,
        ),
      list_sessions_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantListSessionsResponse,
        ),
      delete_session_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantDeleteSessionResponse,
        ),
      resume_session_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantResumeSessionResponse,
        ),
      close_session_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantCloseSessionResponse,
        ),
      set_session_config_option_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantSetSessionConfigOptionResponse,
        ),
      prompt_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantPromptResponse,
        ),
      ext_response_decoder()
        |> decode.map(
          AcpMessageAgentBatchResponseItemResultVariantExtMethodResponse,
        ),
    ],
  )
}

pub fn acp_message_agent_batch_response_item_result_to_json(
  value: AcpMessageAgentBatchResponseItemResult,
) -> Json {
  case value {
    AcpMessageAgentBatchResponseItemResultVariantInitializeResponse(inner) ->
      initialize_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantLoginAuthResponse(inner) ->
      login_auth_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantLogoutAuthResponse(inner) ->
      logout_auth_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantNewSessionResponse(inner) ->
      new_session_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantListSessionsResponse(inner) ->
      list_sessions_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantDeleteSessionResponse(inner) ->
      delete_session_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantResumeSessionResponse(inner) ->
      resume_session_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantCloseSessionResponse(inner) ->
      close_session_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantSetSessionConfigOptionResponse(
      inner,
    ) -> set_session_config_option_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantPromptResponse(inner) ->
      prompt_response_to_json(inner)
    AcpMessageAgentBatchResponseItemResultVariantExtMethodResponse(inner) ->
      ext_response_to_json(inner)
  }
}

pub type AcpMessageAgentParams {
  AcpMessageAgentParamsVariantRequestPermissionRequest(RequestPermissionRequest)
  AcpMessageAgentParamsVariantCreateElicitationRequestElicitationFormModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    requested_schema: ElicitationSchema,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
  AcpMessageAgentParamsVariantCreateElicitationRequestElicitationFormModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    request_id: RequestId,
    requested_schema: ElicitationSchema,
  )
  AcpMessageAgentParamsVariantCreateElicitationRequestElicitationUrlModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
    url: String,
  )
  AcpMessageAgentParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    request_id: RequestId,
    url: String,
  )
  AcpMessageAgentParamsVariantExtMethodRequest(ExtRequest)
  AcpMessageAgentParamsVariantOther(json_value.JsonValue)
}

pub fn acp_message_agent_params_decoder() -> Decoder(AcpMessageAgentParams) {
  decode.one_of(
    request_permission_request_decoder()
      |> decode.map(AcpMessageAgentParamsVariantRequestPermissionRequest),
    or: [
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use message <- decode.field("message", decode.string)
        use requested_schema <- decode.field(
          "requestedSchema",
          elicitation_schema_decoder(),
        )
        use session_id <- decode.field("sessionId", session_id_decoder())
        use tool_call_id <- decode.optional_field(
          "toolCallId",
          option.None,
          decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
        )
        decode.success(
          AcpMessageAgentParamsVariantCreateElicitationRequestElicitationFormModeSession(
            meta:,
            message:,
            requested_schema:,
            session_id:,
            tool_call_id:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use message <- decode.field("message", decode.string)
        use request_id <- decode.field("requestId", request_id_decoder())
        use requested_schema <- decode.field(
          "requestedSchema",
          elicitation_schema_decoder(),
        )
        decode.success(
          AcpMessageAgentParamsVariantCreateElicitationRequestElicitationFormModeRequest(
            meta:,
            message:,
            request_id:,
            requested_schema:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use elicitation_id <- decode.field(
          "elicitationId",
          elicitation_id_decoder(),
        )
        use message <- decode.field("message", decode.string)
        use session_id <- decode.field("sessionId", session_id_decoder())
        use tool_call_id <- decode.optional_field(
          "toolCallId",
          option.None,
          decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
        )
        use url <- decode.field("url", decode.string)
        decode.success(
          AcpMessageAgentParamsVariantCreateElicitationRequestElicitationUrlModeSession(
            meta:,
            elicitation_id:,
            message:,
            session_id:,
            tool_call_id:,
            url:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use elicitation_id <- decode.field(
          "elicitationId",
          elicitation_id_decoder(),
        )
        use message <- decode.field("message", decode.string)
        use request_id <- decode.field("requestId", request_id_decoder())
        use url <- decode.field("url", decode.string)
        decode.success(
          AcpMessageAgentParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
            meta:,
            elicitation_id:,
            message:,
            request_id:,
            url:,
          ),
        )
      },
      ext_request_decoder()
        |> decode.map(AcpMessageAgentParamsVariantExtMethodRequest),
      json_value.decoder() |> decode.map(AcpMessageAgentParamsVariantOther),
    ],
  )
}

pub fn acp_message_agent_params_to_json(value: AcpMessageAgentParams) -> Json {
  case value {
    AcpMessageAgentParamsVariantRequestPermissionRequest(inner) ->
      request_permission_request_to_json(inner)
    AcpMessageAgentParamsVariantCreateElicitationRequestElicitationFormModeSession(
      meta:,
      message:,
      requested_schema:,
      session_id:,
      tool_call_id:,
    ) -> {
      let fields = [
        #("message", json.string(message)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
        #("sessionId", session_id_to_json(session_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentParamsVariantCreateElicitationRequestElicitationFormModeRequest(
      meta:,
      message:,
      request_id:,
      requested_schema:,
    ) -> {
      let fields = [
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentParamsVariantCreateElicitationRequestElicitationUrlModeSession(
      meta:,
      elicitation_id:,
      message:,
      session_id:,
      tool_call_id:,
      url:,
    ) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("sessionId", session_id_to_json(session_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
      meta:,
      elicitation_id:,
      message:,
      request_id:,
      url:,
    ) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageAgentParamsVariantExtMethodRequest(inner) ->
      ext_request_to_json(inner)
    AcpMessageAgentParamsVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type AcpMessageAgentParams2 {
  AcpMessageAgentParams2VariantUpdateSessionNotification(
    UpdateSessionNotification,
  )
  AcpMessageAgentParams2VariantCompleteElicitationNotification(
    CompleteElicitationNotification,
  )
  AcpMessageAgentParams2VariantExtNotification(ExtNotification)
}

pub fn acp_message_agent_params2_decoder() -> Decoder(AcpMessageAgentParams2) {
  decode.one_of(
    update_session_notification_decoder()
      |> decode.map(AcpMessageAgentParams2VariantUpdateSessionNotification),
    or: [
      complete_elicitation_notification_decoder()
        |> decode.map(
          AcpMessageAgentParams2VariantCompleteElicitationNotification,
        ),
      ext_notification_decoder()
        |> decode.map(AcpMessageAgentParams2VariantExtNotification),
    ],
  )
}

pub fn acp_message_agent_params2_to_json(
  value: AcpMessageAgentParams2,
) -> Json {
  case value {
    AcpMessageAgentParams2VariantUpdateSessionNotification(inner) ->
      update_session_notification_to_json(inner)
    AcpMessageAgentParams2VariantCompleteElicitationNotification(inner) ->
      complete_elicitation_notification_to_json(inner)
    AcpMessageAgentParams2VariantExtNotification(inner) ->
      ext_notification_to_json(inner)
  }
}

pub type AcpMessageAgentResult {
  AcpMessageAgentResultVariantInitializeResponse(InitializeResponse)
  AcpMessageAgentResultVariantLoginAuthResponse(LoginAuthResponse)
  AcpMessageAgentResultVariantLogoutAuthResponse(LogoutAuthResponse)
  AcpMessageAgentResultVariantNewSessionResponse(NewSessionResponse)
  AcpMessageAgentResultVariantListSessionsResponse(ListSessionsResponse)
  AcpMessageAgentResultVariantDeleteSessionResponse(DeleteSessionResponse)
  AcpMessageAgentResultVariantResumeSessionResponse(ResumeSessionResponse)
  AcpMessageAgentResultVariantCloseSessionResponse(CloseSessionResponse)
  AcpMessageAgentResultVariantSetSessionConfigOptionResponse(
    SetSessionConfigOptionResponse,
  )
  AcpMessageAgentResultVariantPromptResponse(PromptResponse)
  AcpMessageAgentResultVariantExtMethodResponse(ExtResponse)
}

pub fn acp_message_agent_result_decoder() -> Decoder(AcpMessageAgentResult) {
  decode.one_of(
    initialize_response_decoder()
      |> decode.map(AcpMessageAgentResultVariantInitializeResponse),
    or: [
      login_auth_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantLoginAuthResponse),
      logout_auth_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantLogoutAuthResponse),
      new_session_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantNewSessionResponse),
      list_sessions_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantListSessionsResponse),
      delete_session_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantDeleteSessionResponse),
      resume_session_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantResumeSessionResponse),
      close_session_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantCloseSessionResponse),
      set_session_config_option_response_decoder()
        |> decode.map(
          AcpMessageAgentResultVariantSetSessionConfigOptionResponse,
        ),
      prompt_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantPromptResponse),
      ext_response_decoder()
        |> decode.map(AcpMessageAgentResultVariantExtMethodResponse),
    ],
  )
}

pub fn acp_message_agent_result_to_json(value: AcpMessageAgentResult) -> Json {
  case value {
    AcpMessageAgentResultVariantInitializeResponse(inner) ->
      initialize_response_to_json(inner)
    AcpMessageAgentResultVariantLoginAuthResponse(inner) ->
      login_auth_response_to_json(inner)
    AcpMessageAgentResultVariantLogoutAuthResponse(inner) ->
      logout_auth_response_to_json(inner)
    AcpMessageAgentResultVariantNewSessionResponse(inner) ->
      new_session_response_to_json(inner)
    AcpMessageAgentResultVariantListSessionsResponse(inner) ->
      list_sessions_response_to_json(inner)
    AcpMessageAgentResultVariantDeleteSessionResponse(inner) ->
      delete_session_response_to_json(inner)
    AcpMessageAgentResultVariantResumeSessionResponse(inner) ->
      resume_session_response_to_json(inner)
    AcpMessageAgentResultVariantCloseSessionResponse(inner) ->
      close_session_response_to_json(inner)
    AcpMessageAgentResultVariantSetSessionConfigOptionResponse(inner) ->
      set_session_config_option_response_to_json(inner)
    AcpMessageAgentResultVariantPromptResponse(inner) ->
      prompt_response_to_json(inner)
    AcpMessageAgentResultVariantExtMethodResponse(inner) ->
      ext_response_to_json(inner)
  }
}

pub type AcpMessageClient {
  AcpMessageClientVariantRequest(
    id: RequestId,
    method: String,
    params: option.Option(option.Option(AcpMessageClientParams)),
  )
  AcpMessageClientVariantResponseResult(
    id: RequestId,
    result: AcpMessageClientResult,
  )
  AcpMessageClientVariantResponseError(error: Error, id: RequestId)
  AcpMessageClientVariantNotification(
    method: String,
    params: option.Option(option.Option(AcpMessageClientParams2)),
  )
}

pub fn acp_message_client_decoder() -> Decoder(AcpMessageClient) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
      use method <- decode.field("method", decode.string)
      use params <- decode.optional_field(
        "params",
        option.None,
        decode.optional(acp_message_client_params_decoder())
          |> decode.map(option.Some),
      )
      decode.success(AcpMessageClientVariantRequest(id:, method:, params:))
    },
    or: [
      {
        use id <- decode.field("id", request_id_decoder())
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use result <- decode.field(
          "result",
          acp_message_client_result_decoder(),
        )
        decode.success(AcpMessageClientVariantResponseResult(id:, result:))
      },
      {
        use error <- decode.field("error", error_decoder())
        use id <- decode.field("id", request_id_decoder())
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        decode.success(AcpMessageClientVariantResponseError(error:, id:))
      },
      {
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use method <- decode.field("method", decode.string)
        use params <- decode.optional_field(
          "params",
          option.None,
          decode.optional(acp_message_client_params2_decoder())
            |> decode.map(option.Some),
        )
        decode.success(AcpMessageClientVariantNotification(method:, params:))
      },
    ],
  )
}

pub fn acp_message_client_to_json(value: AcpMessageClient) -> Json {
  case value {
    AcpMessageClientVariantRequest(id:, method:, params:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_client_params_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientVariantResponseResult(id:, result:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #("result", acp_message_client_result_to_json(result)),
      ]
      json.object(fields)
    }
    AcpMessageClientVariantResponseError(error:, id:) -> {
      let fields = [
        #("error", error_to_json(error)),
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
      ]
      json.object(fields)
    }
    AcpMessageClientVariantNotification(method:, params:) -> {
      let fields = [
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_client_params2_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
  }
}

pub type AcpMessageClientBatchCallItem {
  AcpMessageClientBatchCallItemVariantRequest(
    id: RequestId,
    method: String,
    params: option.Option(option.Option(AcpMessageClientBatchCallItemParams)),
  )
  AcpMessageClientBatchCallItemVariantNotification(
    method: String,
    params: option.Option(option.Option(AcpMessageClientBatchCallItemParams2)),
  )
  AcpMessageClientBatchCallItemVariantProtocolLevelNotification(
    method: String,
    params: option.Option(option.Option(AcpMessageClientBatchCallItemParams3)),
  )
}

pub fn acp_message_client_batch_call_item_decoder() -> Decoder(
  AcpMessageClientBatchCallItem,
) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
      use method <- decode.field("method", decode.string)
      use params <- decode.optional_field(
        "params",
        option.None,
        decode.optional(acp_message_client_batch_call_item_params_decoder())
          |> decode.map(option.Some),
      )
      decode.success(AcpMessageClientBatchCallItemVariantRequest(
        id:,
        method:,
        params:,
      ))
    },
    or: [
      {
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use method <- decode.field("method", decode.string)
        use params <- decode.optional_field(
          "params",
          option.None,
          decode.optional(acp_message_client_batch_call_item_params2_decoder())
            |> decode.map(option.Some),
        )
        decode.success(AcpMessageClientBatchCallItemVariantNotification(
          method:,
          params:,
        ))
      },
      {
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        use method <- decode.field("method", decode.string)
        use params <- decode.optional_field(
          "params",
          option.None,
          decode.optional(acp_message_client_batch_call_item_params3_decoder())
            |> decode.map(option.Some),
        )
        decode.success(
          AcpMessageClientBatchCallItemVariantProtocolLevelNotification(
            method:,
            params:,
          ),
        )
      },
    ],
  )
}

pub fn acp_message_client_batch_call_item_to_json(
  value: AcpMessageClientBatchCallItem,
) -> Json {
  case value {
    AcpMessageClientBatchCallItemVariantRequest(id:, method:, params:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_client_batch_call_item_params_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientBatchCallItemVariantNotification(method:, params:) -> {
      let fields = [
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_client_batch_call_item_params2_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientBatchCallItemVariantProtocolLevelNotification(
      method:,
      params:,
    ) -> {
      let fields = [
        #("jsonrpc", json.string("2.0")),
        #("method", json.string(method)),
      ]
      let fields = case params {
        option.Some(inner) -> [
          #(
            "params",
            json.nullable(inner, of: fn(inner) {
              acp_message_client_batch_call_item_params3_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
  }
}

pub type AcpMessageClientBatchCallItemParams {
  AcpMessageClientBatchCallItemParamsVariantInitializeRequest(InitializeRequest)
  AcpMessageClientBatchCallItemParamsVariantLoginAuthRequest(LoginAuthRequest)
  AcpMessageClientBatchCallItemParamsVariantLogoutAuthRequest(LogoutAuthRequest)
  AcpMessageClientBatchCallItemParamsVariantNewSessionRequest(NewSessionRequest)
  AcpMessageClientBatchCallItemParamsVariantListSessionsRequest(
    ListSessionsRequest,
  )
  AcpMessageClientBatchCallItemParamsVariantDeleteSessionRequest(
    DeleteSessionRequest,
  )
  AcpMessageClientBatchCallItemParamsVariantResumeSessionRequest(
    ResumeSessionRequest,
  )
  AcpMessageClientBatchCallItemParamsVariantCloseSessionRequest(
    CloseSessionRequest,
  )
  AcpMessageClientBatchCallItemParamsVariantSetSessionConfigOptionRequestObject(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: SessionConfigValueId,
  )
  AcpMessageClientBatchCallItemParamsVariantSetSessionConfigOptionRequestObject2(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: Bool,
  )
  AcpMessageClientBatchCallItemParamsVariantPromptRequest(PromptRequest)
  AcpMessageClientBatchCallItemParamsVariantExtMethodRequest(ExtRequest)
  AcpMessageClientBatchCallItemParamsVariantOther(json_value.JsonValue)
}

pub fn acp_message_client_batch_call_item_params_decoder() -> Decoder(
  AcpMessageClientBatchCallItemParams,
) {
  decode.one_of(
    initialize_request_decoder()
      |> decode.map(AcpMessageClientBatchCallItemParamsVariantInitializeRequest),
    or: [
      login_auth_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantLoginAuthRequest,
        ),
      logout_auth_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantLogoutAuthRequest,
        ),
      new_session_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantNewSessionRequest,
        ),
      list_sessions_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantListSessionsRequest,
        ),
      delete_session_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantDeleteSessionRequest,
        ),
      resume_session_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantResumeSessionRequest,
        ),
      close_session_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantCloseSessionRequest,
        ),
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use config_id <- decode.field("configId", session_config_id_decoder())
        use session_id <- decode.field("sessionId", session_id_decoder())
        use _ <- decode.field("type", string_literal_decoder("id"))
        use value <- decode.field("value", session_config_value_id_decoder())
        decode.success(
          AcpMessageClientBatchCallItemParamsVariantSetSessionConfigOptionRequestObject(
            meta:,
            config_id:,
            session_id:,
            value:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use config_id <- decode.field("configId", session_config_id_decoder())
        use session_id <- decode.field("sessionId", session_id_decoder())
        use _ <- decode.field("type", string_literal_decoder("boolean"))
        use value <- decode.field("value", decode.bool)
        decode.success(
          AcpMessageClientBatchCallItemParamsVariantSetSessionConfigOptionRequestObject2(
            meta:,
            config_id:,
            session_id:,
            value:,
          ),
        )
      },
      prompt_request_decoder()
        |> decode.map(AcpMessageClientBatchCallItemParamsVariantPromptRequest),
      ext_request_decoder()
        |> decode.map(
          AcpMessageClientBatchCallItemParamsVariantExtMethodRequest,
        ),
      json_value.decoder()
        |> decode.map(AcpMessageClientBatchCallItemParamsVariantOther),
    ],
  )
}

pub fn acp_message_client_batch_call_item_params_to_json(
  value: AcpMessageClientBatchCallItemParams,
) -> Json {
  case value {
    AcpMessageClientBatchCallItemParamsVariantInitializeRequest(inner) ->
      initialize_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantLoginAuthRequest(inner) ->
      login_auth_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantLogoutAuthRequest(inner) ->
      logout_auth_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantNewSessionRequest(inner) ->
      new_session_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantListSessionsRequest(inner) ->
      list_sessions_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantDeleteSessionRequest(inner) ->
      delete_session_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantResumeSessionRequest(inner) ->
      resume_session_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantCloseSessionRequest(inner) ->
      close_session_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantSetSessionConfigOptionRequestObject(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("type", json.string("id")),
        #("value", session_config_value_id_to_json(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientBatchCallItemParamsVariantSetSessionConfigOptionRequestObject2(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("type", json.string("boolean")),
        #("value", json.bool(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientBatchCallItemParamsVariantPromptRequest(inner) ->
      prompt_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantExtMethodRequest(inner) ->
      ext_request_to_json(inner)
    AcpMessageClientBatchCallItemParamsVariantOther(raw) ->
      json_value.to_json(raw)
  }
}

pub type AcpMessageClientBatchCallItemParams2 {
  AcpMessageClientBatchCallItemParams2VariantCancelSessionNotification(
    CancelSessionNotification,
  )
  AcpMessageClientBatchCallItemParams2VariantExtNotification(ExtNotification)
}

pub fn acp_message_client_batch_call_item_params2_decoder() -> Decoder(
  AcpMessageClientBatchCallItemParams2,
) {
  decode.one_of(
    cancel_session_notification_decoder()
      |> decode.map(
        AcpMessageClientBatchCallItemParams2VariantCancelSessionNotification,
      ),
    or: [
      ext_notification_decoder()
      |> decode.map(AcpMessageClientBatchCallItemParams2VariantExtNotification),
    ],
  )
}

pub fn acp_message_client_batch_call_item_params2_to_json(
  value: AcpMessageClientBatchCallItemParams2,
) -> Json {
  case value {
    AcpMessageClientBatchCallItemParams2VariantCancelSessionNotification(inner) ->
      cancel_session_notification_to_json(inner)
    AcpMessageClientBatchCallItemParams2VariantExtNotification(inner) ->
      ext_notification_to_json(inner)
  }
}

pub type AcpMessageClientBatchCallItemParams3 {
  AcpMessageClientBatchCallItemParams3VariantCancelRequestNotification(
    CancelRequestNotification,
  )
}

pub fn acp_message_client_batch_call_item_params3_decoder() -> Decoder(
  AcpMessageClientBatchCallItemParams3,
) {
  decode.one_of(
    cancel_request_notification_decoder()
      |> decode.map(
        AcpMessageClientBatchCallItemParams3VariantCancelRequestNotification,
      ),
    or: [],
  )
}

pub fn acp_message_client_batch_call_item_params3_to_json(
  value: AcpMessageClientBatchCallItemParams3,
) -> Json {
  case value {
    AcpMessageClientBatchCallItemParams3VariantCancelRequestNotification(inner) ->
      cancel_request_notification_to_json(inner)
  }
}

pub type AcpMessageClientBatchResponseItem {
  AcpMessageClientBatchResponseItemVariantResult(
    id: RequestId,
    result: AcpMessageClientBatchResponseItemResult,
  )
  AcpMessageClientBatchResponseItemVariantError(error: Error, id: RequestId)
}

pub fn acp_message_client_batch_response_item_decoder() -> Decoder(
  AcpMessageClientBatchResponseItem,
) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
      use result <- decode.field(
        "result",
        acp_message_client_batch_response_item_result_decoder(),
      )
      decode.success(AcpMessageClientBatchResponseItemVariantResult(
        id:,
        result:,
      ))
    },
    or: [
      {
        use error <- decode.field("error", error_decoder())
        use id <- decode.field("id", request_id_decoder())
        use _ <- decode.field("jsonrpc", string_literal_decoder("2.0"))
        decode.success(AcpMessageClientBatchResponseItemVariantError(
          error:,
          id:,
        ))
      },
    ],
  )
}

pub fn acp_message_client_batch_response_item_to_json(
  value: AcpMessageClientBatchResponseItem,
) -> Json {
  case value {
    AcpMessageClientBatchResponseItemVariantResult(id:, result:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
        #(
          "result",
          acp_message_client_batch_response_item_result_to_json(result),
        ),
      ]
      json.object(fields)
    }
    AcpMessageClientBatchResponseItemVariantError(error:, id:) -> {
      let fields = [
        #("error", error_to_json(error)),
        #("id", request_id_to_json(id)),
        #("jsonrpc", json.string("2.0")),
      ]
      json.object(fields)
    }
  }
}

pub type AcpMessageClientBatchResponseItemResult {
  AcpMessageClientBatchResponseItemResultVariantRequestPermissionResponse(
    RequestPermissionResponse,
  )
  AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseElicitationAcceptAction(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(
      option.Option(dict.Dict(String, ElicitationContentValue)),
    ),
  )
  AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseObject(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseObject2(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  AcpMessageClientBatchResponseItemResultVariantExtMethodResponse(ExtResponse)
  AcpMessageClientBatchResponseItemResultVariantOther(json_value.JsonValue)
}

pub fn acp_message_client_batch_response_item_result_decoder() -> Decoder(
  AcpMessageClientBatchResponseItemResult,
) {
  decode.one_of(
    request_permission_response_decoder()
      |> decode.map(
        AcpMessageClientBatchResponseItemResultVariantRequestPermissionResponse,
      ),
    or: [
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("accept"))
        use content <- decode.optional_field(
          "content",
          option.None,
          decode.optional(decode.dict(
            decode.string,
            elicitation_content_value_decoder(),
          ))
            |> decode.map(option.Some),
        )
        decode.success(
          AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseElicitationAcceptAction(
            meta:,
            content:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("decline"))
        decode.success(
          AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseObject(
            meta:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("cancel"))
        decode.success(
          AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseObject2(
            meta:,
          ),
        )
      },
      ext_response_decoder()
        |> decode.map(
          AcpMessageClientBatchResponseItemResultVariantExtMethodResponse,
        ),
      json_value.decoder()
        |> decode.map(AcpMessageClientBatchResponseItemResultVariantOther),
    ],
  )
}

pub fn acp_message_client_batch_response_item_result_to_json(
  value: AcpMessageClientBatchResponseItemResult,
) -> Json {
  case value {
    AcpMessageClientBatchResponseItemResultVariantRequestPermissionResponse(
      inner,
    ) -> request_permission_response_to_json(inner)
    AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseElicitationAcceptAction(
      meta:,
      content:,
    ) -> {
      let fields = [
        #("action", json.string("accept")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                elicitation_content_value_to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseObject(
      meta:,
    ) -> {
      let fields = [
        #("action", json.string("decline")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientBatchResponseItemResultVariantCreateElicitationResponseObject2(
      meta:,
    ) -> {
      let fields = [
        #("action", json.string("cancel")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientBatchResponseItemResultVariantExtMethodResponse(inner) ->
      ext_response_to_json(inner)
    AcpMessageClientBatchResponseItemResultVariantOther(raw) ->
      json_value.to_json(raw)
  }
}

pub type AcpMessageClientParams {
  AcpMessageClientParamsVariantInitializeRequest(InitializeRequest)
  AcpMessageClientParamsVariantLoginAuthRequest(LoginAuthRequest)
  AcpMessageClientParamsVariantLogoutAuthRequest(LogoutAuthRequest)
  AcpMessageClientParamsVariantNewSessionRequest(NewSessionRequest)
  AcpMessageClientParamsVariantListSessionsRequest(ListSessionsRequest)
  AcpMessageClientParamsVariantDeleteSessionRequest(DeleteSessionRequest)
  AcpMessageClientParamsVariantResumeSessionRequest(ResumeSessionRequest)
  AcpMessageClientParamsVariantCloseSessionRequest(CloseSessionRequest)
  AcpMessageClientParamsVariantSetSessionConfigOptionRequestObject(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: SessionConfigValueId,
  )
  AcpMessageClientParamsVariantSetSessionConfigOptionRequestObject2(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: Bool,
  )
  AcpMessageClientParamsVariantPromptRequest(PromptRequest)
  AcpMessageClientParamsVariantExtMethodRequest(ExtRequest)
  AcpMessageClientParamsVariantOther(json_value.JsonValue)
}

pub fn acp_message_client_params_decoder() -> Decoder(AcpMessageClientParams) {
  decode.one_of(
    initialize_request_decoder()
      |> decode.map(AcpMessageClientParamsVariantInitializeRequest),
    or: [
      login_auth_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantLoginAuthRequest),
      logout_auth_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantLogoutAuthRequest),
      new_session_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantNewSessionRequest),
      list_sessions_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantListSessionsRequest),
      delete_session_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantDeleteSessionRequest),
      resume_session_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantResumeSessionRequest),
      close_session_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantCloseSessionRequest),
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use config_id <- decode.field("configId", session_config_id_decoder())
        use session_id <- decode.field("sessionId", session_id_decoder())
        use _ <- decode.field("type", string_literal_decoder("id"))
        use value <- decode.field("value", session_config_value_id_decoder())
        decode.success(
          AcpMessageClientParamsVariantSetSessionConfigOptionRequestObject(
            meta:,
            config_id:,
            session_id:,
            value:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use config_id <- decode.field("configId", session_config_id_decoder())
        use session_id <- decode.field("sessionId", session_id_decoder())
        use _ <- decode.field("type", string_literal_decoder("boolean"))
        use value <- decode.field("value", decode.bool)
        decode.success(
          AcpMessageClientParamsVariantSetSessionConfigOptionRequestObject2(
            meta:,
            config_id:,
            session_id:,
            value:,
          ),
        )
      },
      prompt_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantPromptRequest),
      ext_request_decoder()
        |> decode.map(AcpMessageClientParamsVariantExtMethodRequest),
      json_value.decoder() |> decode.map(AcpMessageClientParamsVariantOther),
    ],
  )
}

pub fn acp_message_client_params_to_json(
  value: AcpMessageClientParams,
) -> Json {
  case value {
    AcpMessageClientParamsVariantInitializeRequest(inner) ->
      initialize_request_to_json(inner)
    AcpMessageClientParamsVariantLoginAuthRequest(inner) ->
      login_auth_request_to_json(inner)
    AcpMessageClientParamsVariantLogoutAuthRequest(inner) ->
      logout_auth_request_to_json(inner)
    AcpMessageClientParamsVariantNewSessionRequest(inner) ->
      new_session_request_to_json(inner)
    AcpMessageClientParamsVariantListSessionsRequest(inner) ->
      list_sessions_request_to_json(inner)
    AcpMessageClientParamsVariantDeleteSessionRequest(inner) ->
      delete_session_request_to_json(inner)
    AcpMessageClientParamsVariantResumeSessionRequest(inner) ->
      resume_session_request_to_json(inner)
    AcpMessageClientParamsVariantCloseSessionRequest(inner) ->
      close_session_request_to_json(inner)
    AcpMessageClientParamsVariantSetSessionConfigOptionRequestObject(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("type", json.string("id")),
        #("value", session_config_value_id_to_json(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientParamsVariantSetSessionConfigOptionRequestObject2(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("type", json.string("boolean")),
        #("value", json.bool(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientParamsVariantPromptRequest(inner) ->
      prompt_request_to_json(inner)
    AcpMessageClientParamsVariantExtMethodRequest(inner) ->
      ext_request_to_json(inner)
    AcpMessageClientParamsVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type AcpMessageClientParams2 {
  AcpMessageClientParams2VariantCancelSessionNotification(
    CancelSessionNotification,
  )
  AcpMessageClientParams2VariantExtNotification(ExtNotification)
}

pub fn acp_message_client_params2_decoder() -> Decoder(AcpMessageClientParams2) {
  decode.one_of(
    cancel_session_notification_decoder()
      |> decode.map(AcpMessageClientParams2VariantCancelSessionNotification),
    or: [
      ext_notification_decoder()
      |> decode.map(AcpMessageClientParams2VariantExtNotification),
    ],
  )
}

pub fn acp_message_client_params2_to_json(
  value: AcpMessageClientParams2,
) -> Json {
  case value {
    AcpMessageClientParams2VariantCancelSessionNotification(inner) ->
      cancel_session_notification_to_json(inner)
    AcpMessageClientParams2VariantExtNotification(inner) ->
      ext_notification_to_json(inner)
  }
}

pub type AcpMessageClientResult {
  AcpMessageClientResultVariantRequestPermissionResponse(
    RequestPermissionResponse,
  )
  AcpMessageClientResultVariantCreateElicitationResponseElicitationAcceptAction(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(
      option.Option(dict.Dict(String, ElicitationContentValue)),
    ),
  )
  AcpMessageClientResultVariantCreateElicitationResponseObject(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  AcpMessageClientResultVariantCreateElicitationResponseObject2(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  AcpMessageClientResultVariantExtMethodResponse(ExtResponse)
  AcpMessageClientResultVariantOther(json_value.JsonValue)
}

pub fn acp_message_client_result_decoder() -> Decoder(AcpMessageClientResult) {
  decode.one_of(
    request_permission_response_decoder()
      |> decode.map(AcpMessageClientResultVariantRequestPermissionResponse),
    or: [
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("accept"))
        use content <- decode.optional_field(
          "content",
          option.None,
          decode.optional(decode.dict(
            decode.string,
            elicitation_content_value_decoder(),
          ))
            |> decode.map(option.Some),
        )
        decode.success(
          AcpMessageClientResultVariantCreateElicitationResponseElicitationAcceptAction(
            meta:,
            content:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("decline"))
        decode.success(
          AcpMessageClientResultVariantCreateElicitationResponseObject(meta:),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("cancel"))
        decode.success(
          AcpMessageClientResultVariantCreateElicitationResponseObject2(meta:),
        )
      },
      ext_response_decoder()
        |> decode.map(AcpMessageClientResultVariantExtMethodResponse),
      json_value.decoder() |> decode.map(AcpMessageClientResultVariantOther),
    ],
  )
}

pub fn acp_message_client_result_to_json(
  value: AcpMessageClientResult,
) -> Json {
  case value {
    AcpMessageClientResultVariantRequestPermissionResponse(inner) ->
      request_permission_response_to_json(inner)
    AcpMessageClientResultVariantCreateElicitationResponseElicitationAcceptAction(
      meta:,
      content:,
    ) -> {
      let fields = [
        #("action", json.string("accept")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                elicitation_content_value_to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientResultVariantCreateElicitationResponseObject(meta:) -> {
      let fields = [
        #("action", json.string("decline")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientResultVariantCreateElicitationResponseObject2(meta:) -> {
      let fields = [
        #("action", json.string("cancel")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AcpMessageClientResultVariantExtMethodResponse(inner) ->
      ext_response_to_json(inner)
    AcpMessageClientResultVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type AcpMessageParams {
  AcpMessageParamsVariantCancelRequestNotification(CancelRequestNotification)
}

pub fn acp_message_params_decoder() -> Decoder(AcpMessageParams) {
  decode.one_of(
    cancel_request_notification_decoder()
      |> decode.map(AcpMessageParamsVariantCancelRequestNotification),
    or: [],
  )
}

pub fn acp_message_params_to_json(value: AcpMessageParams) -> Json {
  case value {
    AcpMessageParamsVariantCancelRequestNotification(inner) ->
      cancel_request_notification_to_json(inner)
  }
}

pub type AgentAuthCapabilities {
  AgentAuthCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn agent_auth_capabilities_decoder() -> Decoder(AgentAuthCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(AgentAuthCapabilities(meta:))
}

pub fn agent_auth_capabilities_to_json(value: AgentAuthCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AgentCapabilities {
  AgentCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    auth: option.Option(option.Option(AgentAuthCapabilities)),
    session: option.Option(option.Option(SessionCapabilities)),
  )
}

pub fn agent_capabilities_decoder() -> Decoder(AgentCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use auth <- decode.optional_field(
    "auth",
    option.None,
    decode.optional(agent_auth_capabilities_decoder())
      |> decode.map(option.Some),
  )
  use session <- decode.optional_field(
    "session",
    option.None,
    decode.optional(session_capabilities_decoder()) |> decode.map(option.Some),
  )
  decode.success(AgentCapabilities(meta:, auth:, session:))
}

pub fn agent_capabilities_to_json(value: AgentCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.auth {
    option.Some(inner) -> [
      #(
        "auth",
        json.nullable(inner, of: fn(inner) {
          agent_auth_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.session {
    option.Some(inner) -> [
      #(
        "session",
        json.nullable(inner, of: fn(inner) {
          session_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AgentMessage {
  AgentMessage(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ContentBlock))),
    message_id: MessageId,
  )
}

pub fn agent_message_decoder() -> Decoder(AgentMessage) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.optional_field(
    "content",
    option.None,
    decode.optional(decode.list(of: content_block_decoder()))
      |> decode.map(option.Some),
  )
  use message_id <- decode.field("messageId", message_id_decoder())
  decode.success(AgentMessage(meta:, content:, message_id:))
}

pub fn agent_message_to_json(value: AgentMessage) -> Json {
  let fields = [
    #("messageId", message_id_to_json(value.message_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.content {
    option.Some(inner) -> [
      #(
        "content",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { content_block_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AgentNotification {
  AgentNotification(
    method: String,
    params: option.Option(option.Option(AgentNotificationParams)),
  )
}

pub fn agent_notification_decoder() -> Decoder(AgentNotification) {
  use method <- decode.field("method", decode.string)
  use params <- decode.optional_field(
    "params",
    option.None,
    decode.optional(agent_notification_params_decoder())
      |> decode.map(option.Some),
  )
  decode.success(AgentNotification(method:, params:))
}

pub fn agent_notification_to_json(value: AgentNotification) -> Json {
  let fields = [
    #("method", json.string(value.method)),
  ]
  let fields = case value.params {
    option.Some(inner) -> [
      #(
        "params",
        json.nullable(inner, of: fn(inner) {
          agent_notification_params_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AgentNotificationParams {
  AgentNotificationParamsVariantUpdateSessionNotification(
    UpdateSessionNotification,
  )
  AgentNotificationParamsVariantCompleteElicitationNotification(
    CompleteElicitationNotification,
  )
  AgentNotificationParamsVariantExtNotification(ExtNotification)
}

pub fn agent_notification_params_decoder() -> Decoder(AgentNotificationParams) {
  decode.one_of(
    update_session_notification_decoder()
      |> decode.map(AgentNotificationParamsVariantUpdateSessionNotification),
    or: [
      complete_elicitation_notification_decoder()
        |> decode.map(
          AgentNotificationParamsVariantCompleteElicitationNotification,
        ),
      ext_notification_decoder()
        |> decode.map(AgentNotificationParamsVariantExtNotification),
    ],
  )
}

pub fn agent_notification_params_to_json(
  value: AgentNotificationParams,
) -> Json {
  case value {
    AgentNotificationParamsVariantUpdateSessionNotification(inner) ->
      update_session_notification_to_json(inner)
    AgentNotificationParamsVariantCompleteElicitationNotification(inner) ->
      complete_elicitation_notification_to_json(inner)
    AgentNotificationParamsVariantExtNotification(inner) ->
      ext_notification_to_json(inner)
  }
}

pub type AgentRequest {
  AgentRequest(
    id: RequestId,
    method: String,
    params: option.Option(option.Option(AgentRequestParams)),
  )
}

pub fn agent_request_decoder() -> Decoder(AgentRequest) {
  use id <- decode.field("id", request_id_decoder())
  use method <- decode.field("method", decode.string)
  use params <- decode.optional_field(
    "params",
    option.None,
    decode.optional(agent_request_params_decoder()) |> decode.map(option.Some),
  )
  decode.success(AgentRequest(id:, method:, params:))
}

pub fn agent_request_to_json(value: AgentRequest) -> Json {
  let fields = [
    #("id", request_id_to_json(value.id)),
    #("method", json.string(value.method)),
  ]
  let fields = case value.params {
    option.Some(inner) -> [
      #(
        "params",
        json.nullable(inner, of: fn(inner) {
          agent_request_params_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AgentRequestParams {
  AgentRequestParamsVariantRequestPermissionRequest(RequestPermissionRequest)
  AgentRequestParamsVariantCreateElicitationRequestElicitationFormModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    requested_schema: ElicitationSchema,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
  AgentRequestParamsVariantCreateElicitationRequestElicitationFormModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    request_id: RequestId,
    requested_schema: ElicitationSchema,
  )
  AgentRequestParamsVariantCreateElicitationRequestElicitationUrlModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
    url: String,
  )
  AgentRequestParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    request_id: RequestId,
    url: String,
  )
  AgentRequestParamsVariantExtMethodRequest(ExtRequest)
  AgentRequestParamsVariantOther(json_value.JsonValue)
}

pub fn agent_request_params_decoder() -> Decoder(AgentRequestParams) {
  decode.one_of(
    request_permission_request_decoder()
      |> decode.map(AgentRequestParamsVariantRequestPermissionRequest),
    or: [
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use message <- decode.field("message", decode.string)
        use requested_schema <- decode.field(
          "requestedSchema",
          elicitation_schema_decoder(),
        )
        use session_id <- decode.field("sessionId", session_id_decoder())
        use tool_call_id <- decode.optional_field(
          "toolCallId",
          option.None,
          decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
        )
        decode.success(
          AgentRequestParamsVariantCreateElicitationRequestElicitationFormModeSession(
            meta:,
            message:,
            requested_schema:,
            session_id:,
            tool_call_id:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use message <- decode.field("message", decode.string)
        use request_id <- decode.field("requestId", request_id_decoder())
        use requested_schema <- decode.field(
          "requestedSchema",
          elicitation_schema_decoder(),
        )
        decode.success(
          AgentRequestParamsVariantCreateElicitationRequestElicitationFormModeRequest(
            meta:,
            message:,
            request_id:,
            requested_schema:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use elicitation_id <- decode.field(
          "elicitationId",
          elicitation_id_decoder(),
        )
        use message <- decode.field("message", decode.string)
        use session_id <- decode.field("sessionId", session_id_decoder())
        use tool_call_id <- decode.optional_field(
          "toolCallId",
          option.None,
          decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
        )
        use url <- decode.field("url", decode.string)
        decode.success(
          AgentRequestParamsVariantCreateElicitationRequestElicitationUrlModeSession(
            meta:,
            elicitation_id:,
            message:,
            session_id:,
            tool_call_id:,
            url:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use elicitation_id <- decode.field(
          "elicitationId",
          elicitation_id_decoder(),
        )
        use message <- decode.field("message", decode.string)
        use request_id <- decode.field("requestId", request_id_decoder())
        use url <- decode.field("url", decode.string)
        decode.success(
          AgentRequestParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
            meta:,
            elicitation_id:,
            message:,
            request_id:,
            url:,
          ),
        )
      },
      ext_request_decoder()
        |> decode.map(AgentRequestParamsVariantExtMethodRequest),
      json_value.decoder() |> decode.map(AgentRequestParamsVariantOther),
    ],
  )
}

pub fn agent_request_params_to_json(value: AgentRequestParams) -> Json {
  case value {
    AgentRequestParamsVariantRequestPermissionRequest(inner) ->
      request_permission_request_to_json(inner)
    AgentRequestParamsVariantCreateElicitationRequestElicitationFormModeSession(
      meta:,
      message:,
      requested_schema:,
      session_id:,
      tool_call_id:,
    ) -> {
      let fields = [
        #("message", json.string(message)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
        #("sessionId", session_id_to_json(session_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AgentRequestParamsVariantCreateElicitationRequestElicitationFormModeRequest(
      meta:,
      message:,
      request_id:,
      requested_schema:,
    ) -> {
      let fields = [
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AgentRequestParamsVariantCreateElicitationRequestElicitationUrlModeSession(
      meta:,
      elicitation_id:,
      message:,
      session_id:,
      tool_call_id:,
      url:,
    ) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("sessionId", session_id_to_json(session_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AgentRequestParamsVariantCreateElicitationRequestElicitationUrlModeRequest(
      meta:,
      elicitation_id:,
      message:,
      request_id:,
      url:,
    ) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AgentRequestParamsVariantExtMethodRequest(inner) ->
      ext_request_to_json(inner)
    AgentRequestParamsVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type AgentResponse {
  AgentResponseVariantResult(id: RequestId, result: AgentResponseResult)
  AgentResponseVariantError(error: Error, id: RequestId)
}

pub fn agent_response_decoder() -> Decoder(AgentResponse) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use result <- decode.field("result", agent_response_result_decoder())
      decode.success(AgentResponseVariantResult(id:, result:))
    },
    or: [
      {
        use error <- decode.field("error", error_decoder())
        use id <- decode.field("id", request_id_decoder())
        decode.success(AgentResponseVariantError(error:, id:))
      },
    ],
  )
}

pub fn agent_response_to_json(value: AgentResponse) -> Json {
  case value {
    AgentResponseVariantResult(id:, result:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("result", agent_response_result_to_json(result)),
      ]
      json.object(fields)
    }
    AgentResponseVariantError(error:, id:) -> {
      let fields = [
        #("error", error_to_json(error)),
        #("id", request_id_to_json(id)),
      ]
      json.object(fields)
    }
  }
}

pub type AgentResponseResult {
  AgentResponseResultVariantInitializeResponse(InitializeResponse)
  AgentResponseResultVariantLoginAuthResponse(LoginAuthResponse)
  AgentResponseResultVariantLogoutAuthResponse(LogoutAuthResponse)
  AgentResponseResultVariantNewSessionResponse(NewSessionResponse)
  AgentResponseResultVariantListSessionsResponse(ListSessionsResponse)
  AgentResponseResultVariantDeleteSessionResponse(DeleteSessionResponse)
  AgentResponseResultVariantResumeSessionResponse(ResumeSessionResponse)
  AgentResponseResultVariantCloseSessionResponse(CloseSessionResponse)
  AgentResponseResultVariantSetSessionConfigOptionResponse(
    SetSessionConfigOptionResponse,
  )
  AgentResponseResultVariantPromptResponse(PromptResponse)
  AgentResponseResultVariantExtMethodResponse(ExtResponse)
}

pub fn agent_response_result_decoder() -> Decoder(AgentResponseResult) {
  decode.one_of(
    initialize_response_decoder()
      |> decode.map(AgentResponseResultVariantInitializeResponse),
    or: [
      login_auth_response_decoder()
        |> decode.map(AgentResponseResultVariantLoginAuthResponse),
      logout_auth_response_decoder()
        |> decode.map(AgentResponseResultVariantLogoutAuthResponse),
      new_session_response_decoder()
        |> decode.map(AgentResponseResultVariantNewSessionResponse),
      list_sessions_response_decoder()
        |> decode.map(AgentResponseResultVariantListSessionsResponse),
      delete_session_response_decoder()
        |> decode.map(AgentResponseResultVariantDeleteSessionResponse),
      resume_session_response_decoder()
        |> decode.map(AgentResponseResultVariantResumeSessionResponse),
      close_session_response_decoder()
        |> decode.map(AgentResponseResultVariantCloseSessionResponse),
      set_session_config_option_response_decoder()
        |> decode.map(AgentResponseResultVariantSetSessionConfigOptionResponse),
      prompt_response_decoder()
        |> decode.map(AgentResponseResultVariantPromptResponse),
      ext_response_decoder()
        |> decode.map(AgentResponseResultVariantExtMethodResponse),
    ],
  )
}

pub fn agent_response_result_to_json(value: AgentResponseResult) -> Json {
  case value {
    AgentResponseResultVariantInitializeResponse(inner) ->
      initialize_response_to_json(inner)
    AgentResponseResultVariantLoginAuthResponse(inner) ->
      login_auth_response_to_json(inner)
    AgentResponseResultVariantLogoutAuthResponse(inner) ->
      logout_auth_response_to_json(inner)
    AgentResponseResultVariantNewSessionResponse(inner) ->
      new_session_response_to_json(inner)
    AgentResponseResultVariantListSessionsResponse(inner) ->
      list_sessions_response_to_json(inner)
    AgentResponseResultVariantDeleteSessionResponse(inner) ->
      delete_session_response_to_json(inner)
    AgentResponseResultVariantResumeSessionResponse(inner) ->
      resume_session_response_to_json(inner)
    AgentResponseResultVariantCloseSessionResponse(inner) ->
      close_session_response_to_json(inner)
    AgentResponseResultVariantSetSessionConfigOptionResponse(inner) ->
      set_session_config_option_response_to_json(inner)
    AgentResponseResultVariantPromptResponse(inner) ->
      prompt_response_to_json(inner)
    AgentResponseResultVariantExtMethodResponse(inner) ->
      ext_response_to_json(inner)
  }
}

pub type AgentThought {
  AgentThought(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ContentBlock))),
    message_id: MessageId,
  )
}

pub fn agent_thought_decoder() -> Decoder(AgentThought) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.optional_field(
    "content",
    option.None,
    decode.optional(decode.list(of: content_block_decoder()))
      |> decode.map(option.Some),
  )
  use message_id <- decode.field("messageId", message_id_decoder())
  decode.success(AgentThought(meta:, content:, message_id:))
}

pub fn agent_thought_to_json(value: AgentThought) -> Json {
  let fields = [
    #("messageId", message_id_to_json(value.message_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.content {
    option.Some(inner) -> [
      #(
        "content",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { content_block_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Annotations {
  Annotations(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    audience: option.Option(option.Option(List(Role))),
    last_modified: option.Option(option.Option(String)),
    priority: option.Option(option.Option(Float)),
  )
}

pub fn annotations_decoder() -> Decoder(Annotations) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use audience <- decode.optional_field(
    "audience",
    option.None,
    decode.optional(decode.list(of: role_decoder())) |> decode.map(option.Some),
  )
  use last_modified <- decode.optional_field(
    "lastModified",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use priority <- decode.optional_field(
    "priority",
    option.None,
    decode.optional(json_value.number_decoder()) |> decode.map(option.Some),
  )
  decode.success(Annotations(meta:, audience:, last_modified:, priority:))
}

pub fn annotations_to_json(value: Annotations) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.audience {
    option.Some(inner) -> [
      #(
        "audience",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { role_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.last_modified {
    option.Some(inner) -> [
      #(
        "lastModified",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.priority {
    option.Some(inner) -> [
      #("priority", json.nullable(inner, of: fn(inner) { json.float(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AudioContent {
  AudioContent(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    data: String,
    mime_type: MediaType,
  )
}

pub fn audio_content_decoder() -> Decoder(AudioContent) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use annotations <- decode.optional_field(
    "annotations",
    option.None,
    decode.optional(annotations_decoder()) |> decode.map(option.Some),
  )
  use data <- decode.field("data", decode.string)
  use mime_type <- decode.field("mimeType", media_type_decoder())
  decode.success(AudioContent(meta:, annotations:, data:, mime_type:))
}

pub fn audio_content_to_json(value: AudioContent) -> Json {
  let fields = [
    #("data", json.string(value.data)),
    #("mimeType", media_type_to_json(value.mime_type)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.annotations {
    option.Some(inner) -> [
      #(
        "annotations",
        json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AuthCapabilities {
  AuthCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    terminal: option.Option(option.Option(TerminalAuthCapabilities)),
  )
}

pub fn auth_capabilities_decoder() -> Decoder(AuthCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use terminal <- decode.optional_field(
    "terminal",
    option.None,
    decode.optional(terminal_auth_capabilities_decoder())
      |> decode.map(option.Some),
  )
  decode.success(AuthCapabilities(meta:, terminal:))
}

pub fn auth_capabilities_to_json(value: AuthCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.terminal {
    option.Some(inner) -> [
      #(
        "terminal",
        json.nullable(inner, of: fn(inner) {
          terminal_auth_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AuthMethod {
  AuthMethodVariantTerminal(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    args: option.Option(List(String)),
    description: option.Option(option.Option(String)),
    env: option.Option(List(EnvVariable)),
    method_id: AuthMethodId,
    name: String,
  )
  AuthMethodVariantAgent(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    description: option.Option(option.Option(String)),
    method_id: AuthMethodId,
    name: String,
  )
  AuthMethodVariantOther(json_value.JsonValue)
}

pub fn auth_method_decoder() -> Decoder(AuthMethod) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "agent" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use method_id <- decode.field("methodId", auth_method_id_decoder())
      use name <- decode.field("name", decode.string)
      decode.success(AuthMethodVariantAgent(
        meta:,
        description:,
        method_id:,
        name:,
      ))
    }
    "terminal" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use args <- decode.optional_field(
        "args",
        option.None,
        decode.list(of: decode.string) |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use env <- decode.optional_field(
        "env",
        option.None,
        decode.list(of: env_variable_decoder()) |> decode.map(option.Some),
      )
      use method_id <- decode.field("methodId", auth_method_id_decoder())
      use name <- decode.field("name", decode.string)
      decode.success(AuthMethodVariantTerminal(
        meta:,
        args:,
        description:,
        env:,
        method_id:,
        name:,
      ))
    }
    _ -> json_value.decoder() |> decode.map(AuthMethodVariantOther)
  }
}

pub fn auth_method_to_json(value: AuthMethod) -> Json {
  case value {
    AuthMethodVariantTerminal(
      meta:,
      args:,
      description:,
      env:,
      method_id:,
      name:,
    ) -> {
      let fields = [
        #("type", json.string("terminal")),
        #("methodId", auth_method_id_to_json(method_id)),
        #("name", json.string(name)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case args {
        option.Some(inner) -> [
          #("args", json.array(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case env {
        option.Some(inner) -> [
          #(
            "env",
            json.array(inner, of: fn(inner) { env_variable_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AuthMethodVariantAgent(meta:, description:, method_id:, name:) -> {
      let fields = [
        #("type", json.string("agent")),
        #("methodId", auth_method_id_to_json(method_id)),
        #("name", json.string(name)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    AuthMethodVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type AuthMethodAgent {
  AuthMethodAgent(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    description: option.Option(option.Option(String)),
    method_id: AuthMethodId,
    name: String,
  )
}

pub fn auth_method_agent_decoder() -> Decoder(AuthMethodAgent) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use method_id <- decode.field("methodId", auth_method_id_decoder())
  use name <- decode.field("name", decode.string)
  decode.success(AuthMethodAgent(meta:, description:, method_id:, name:))
}

pub fn auth_method_agent_to_json(value: AuthMethodAgent) -> Json {
  let fields = [
    #("methodId", auth_method_id_to_json(value.method_id)),
    #("name", json.string(value.name)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AuthMethodId =
  String

pub fn auth_method_id_decoder() -> Decoder(AuthMethodId) {
  decode.string
}

pub fn auth_method_id_to_json(value: AuthMethodId) -> Json {
  json.string(value)
}

pub type AuthMethodTerminal {
  AuthMethodTerminal(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    args: option.Option(List(String)),
    description: option.Option(option.Option(String)),
    env: option.Option(List(EnvVariable)),
    method_id: AuthMethodId,
    name: String,
  )
}

pub fn auth_method_terminal_decoder() -> Decoder(AuthMethodTerminal) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use args <- decode.optional_field(
    "args",
    option.None,
    decode.list(of: decode.string) |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use env <- decode.optional_field(
    "env",
    option.None,
    decode.list(of: env_variable_decoder()) |> decode.map(option.Some),
  )
  use method_id <- decode.field("methodId", auth_method_id_decoder())
  use name <- decode.field("name", decode.string)
  decode.success(AuthMethodTerminal(
    meta:,
    args:,
    description:,
    env:,
    method_id:,
    name:,
  ))
}

pub fn auth_method_terminal_to_json(value: AuthMethodTerminal) -> Json {
  let fields = [
    #("methodId", auth_method_id_to_json(value.method_id)),
    #("name", json.string(value.name)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.args {
    option.Some(inner) -> [
      #("args", json.array(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.env {
    option.Some(inner) -> [
      #("env", json.array(inner, of: fn(inner) { env_variable_to_json(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AvailableCommand {
  AvailableCommand(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    description: String,
    input: option.Option(option.Option(AvailableCommandInput)),
    name: String,
  )
}

pub fn available_command_decoder() -> Decoder(AvailableCommand) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use description <- decode.field("description", decode.string)
  use input <- decode.optional_field(
    "input",
    option.None,
    decode.optional(available_command_input_decoder())
      |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  decode.success(AvailableCommand(meta:, description:, input:, name:))
}

pub fn available_command_to_json(value: AvailableCommand) -> Json {
  let fields = [
    #("description", json.string(value.description)),
    #("name", json.string(value.name)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.input {
    option.Some(inner) -> [
      #(
        "input",
        json.nullable(inner, of: fn(inner) {
          available_command_input_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type AvailableCommandInput {
  AvailableCommandInputVariantTextCommandInput(TextCommandInput)
  AvailableCommandInputVariantOther(json_value.JsonValue)
}

pub fn available_command_input_decoder() -> Decoder(AvailableCommandInput) {
  decode.one_of(
    text_command_input_decoder()
      |> decode.map(AvailableCommandInputVariantTextCommandInput),
    or: [
      json_value.decoder() |> decode.map(AvailableCommandInputVariantOther),
    ],
  )
}

pub fn available_command_input_to_json(value: AvailableCommandInput) -> Json {
  case value {
    AvailableCommandInputVariantTextCommandInput(inner) ->
      text_command_input_to_json(inner)
    AvailableCommandInputVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type AvailableCommandsUpdate {
  AvailableCommandsUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    available_commands: List(AvailableCommand),
  )
}

pub fn available_commands_update_decoder() -> Decoder(AvailableCommandsUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use available_commands <- decode.field(
    "availableCommands",
    decode.list(of: available_command_decoder()),
  )
  decode.success(AvailableCommandsUpdate(meta:, available_commands:))
}

pub fn available_commands_update_to_json(
  value: AvailableCommandsUpdate,
) -> Json {
  let fields = [
    #(
      "availableCommands",
      json.array(value.available_commands, of: fn(inner) {
        available_command_to_json(inner)
      }),
    ),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type BlobResourceContents {
  BlobResourceContents(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    blob: String,
    mime_type: option.Option(option.Option(MediaType)),
    uri: String,
  )
}

pub fn blob_resource_contents_decoder() -> Decoder(BlobResourceContents) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use blob <- decode.field("blob", decode.string)
  use mime_type <- decode.optional_field(
    "mimeType",
    option.None,
    decode.optional(media_type_decoder()) |> decode.map(option.Some),
  )
  use uri <- decode.field("uri", decode.string)
  decode.success(BlobResourceContents(meta:, blob:, mime_type:, uri:))
}

pub fn blob_resource_contents_to_json(value: BlobResourceContents) -> Json {
  let fields = [
    #("blob", json.string(value.blob)),
    #("uri", json.string(value.uri)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.mime_type {
    option.Some(inner) -> [
      #(
        "mimeType",
        json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type BooleanPropertySchema {
  BooleanPropertySchema(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(Bool)),
    description: option.Option(option.Option(String)),
    title: option.Option(option.Option(String)),
  )
}

pub fn boolean_property_schema_decoder() -> Decoder(BooleanPropertySchema) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use default <- decode.optional_field(
    "default",
    option.None,
    decode.optional(decode.bool) |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(BooleanPropertySchema(meta:, default:, description:, title:))
}

pub fn boolean_property_schema_to_json(value: BooleanPropertySchema) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.default {
    option.Some(inner) -> [
      #("default", json.nullable(inner, of: fn(inner) { json.bool(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type CancelRequestNotification {
  CancelRequestNotification(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    request_id: RequestId,
  )
}

pub fn cancel_request_notification_decoder() -> Decoder(
  CancelRequestNotification,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use request_id <- decode.field("requestId", request_id_decoder())
  decode.success(CancelRequestNotification(meta:, request_id:))
}

pub fn cancel_request_notification_to_json(
  value: CancelRequestNotification,
) -> Json {
  let fields = [
    #("requestId", request_id_to_json(value.request_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type CancelSessionNotification {
  CancelSessionNotification(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    session_id: SessionId,
  )
}

pub fn cancel_session_notification_decoder() -> Decoder(
  CancelSessionNotification,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use session_id <- decode.field("sessionId", session_id_decoder())
  decode.success(CancelSessionNotification(meta:, session_id:))
}

pub fn cancel_session_notification_to_json(
  value: CancelSessionNotification,
) -> Json {
  let fields = [
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ClientCapabilities {
  ClientCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    auth: option.Option(option.Option(AuthCapabilities)),
    elicitation: option.Option(option.Option(ElicitationCapabilities)),
  )
}

pub fn client_capabilities_decoder() -> Decoder(ClientCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use auth <- decode.optional_field(
    "auth",
    option.None,
    decode.optional(auth_capabilities_decoder()) |> decode.map(option.Some),
  )
  use elicitation <- decode.optional_field(
    "elicitation",
    option.None,
    decode.optional(elicitation_capabilities_decoder())
      |> decode.map(option.Some),
  )
  decode.success(ClientCapabilities(meta:, auth:, elicitation:))
}

pub fn client_capabilities_to_json(value: ClientCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.auth {
    option.Some(inner) -> [
      #(
        "auth",
        json.nullable(inner, of: fn(inner) { auth_capabilities_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.elicitation {
    option.Some(inner) -> [
      #(
        "elicitation",
        json.nullable(inner, of: fn(inner) {
          elicitation_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ClientNotification {
  ClientNotification(
    method: String,
    params: option.Option(option.Option(ClientNotificationParams)),
  )
}

pub fn client_notification_decoder() -> Decoder(ClientNotification) {
  use method <- decode.field("method", decode.string)
  use params <- decode.optional_field(
    "params",
    option.None,
    decode.optional(client_notification_params_decoder())
      |> decode.map(option.Some),
  )
  decode.success(ClientNotification(method:, params:))
}

pub fn client_notification_to_json(value: ClientNotification) -> Json {
  let fields = [
    #("method", json.string(value.method)),
  ]
  let fields = case value.params {
    option.Some(inner) -> [
      #(
        "params",
        json.nullable(inner, of: fn(inner) {
          client_notification_params_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ClientNotificationParams {
  ClientNotificationParamsVariantCancelSessionNotification(
    CancelSessionNotification,
  )
  ClientNotificationParamsVariantExtNotification(ExtNotification)
}

pub fn client_notification_params_decoder() -> Decoder(ClientNotificationParams) {
  decode.one_of(
    cancel_session_notification_decoder()
      |> decode.map(ClientNotificationParamsVariantCancelSessionNotification),
    or: [
      ext_notification_decoder()
      |> decode.map(ClientNotificationParamsVariantExtNotification),
    ],
  )
}

pub fn client_notification_params_to_json(
  value: ClientNotificationParams,
) -> Json {
  case value {
    ClientNotificationParamsVariantCancelSessionNotification(inner) ->
      cancel_session_notification_to_json(inner)
    ClientNotificationParamsVariantExtNotification(inner) ->
      ext_notification_to_json(inner)
  }
}

pub type ClientRequest {
  ClientRequest(
    id: RequestId,
    method: String,
    params: option.Option(option.Option(ClientRequestParams)),
  )
}

pub fn client_request_decoder() -> Decoder(ClientRequest) {
  use id <- decode.field("id", request_id_decoder())
  use method <- decode.field("method", decode.string)
  use params <- decode.optional_field(
    "params",
    option.None,
    decode.optional(client_request_params_decoder()) |> decode.map(option.Some),
  )
  decode.success(ClientRequest(id:, method:, params:))
}

pub fn client_request_to_json(value: ClientRequest) -> Json {
  let fields = [
    #("id", request_id_to_json(value.id)),
    #("method", json.string(value.method)),
  ]
  let fields = case value.params {
    option.Some(inner) -> [
      #(
        "params",
        json.nullable(inner, of: fn(inner) {
          client_request_params_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ClientRequestParams {
  ClientRequestParamsVariantInitializeRequest(InitializeRequest)
  ClientRequestParamsVariantLoginAuthRequest(LoginAuthRequest)
  ClientRequestParamsVariantLogoutAuthRequest(LogoutAuthRequest)
  ClientRequestParamsVariantNewSessionRequest(NewSessionRequest)
  ClientRequestParamsVariantListSessionsRequest(ListSessionsRequest)
  ClientRequestParamsVariantDeleteSessionRequest(DeleteSessionRequest)
  ClientRequestParamsVariantResumeSessionRequest(ResumeSessionRequest)
  ClientRequestParamsVariantCloseSessionRequest(CloseSessionRequest)
  ClientRequestParamsVariantSetSessionConfigOptionRequestObject(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: SessionConfigValueId,
  )
  ClientRequestParamsVariantSetSessionConfigOptionRequestObject2(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: Bool,
  )
  ClientRequestParamsVariantPromptRequest(PromptRequest)
  ClientRequestParamsVariantExtMethodRequest(ExtRequest)
  ClientRequestParamsVariantOther(json_value.JsonValue)
}

pub fn client_request_params_decoder() -> Decoder(ClientRequestParams) {
  decode.one_of(
    initialize_request_decoder()
      |> decode.map(ClientRequestParamsVariantInitializeRequest),
    or: [
      login_auth_request_decoder()
        |> decode.map(ClientRequestParamsVariantLoginAuthRequest),
      logout_auth_request_decoder()
        |> decode.map(ClientRequestParamsVariantLogoutAuthRequest),
      new_session_request_decoder()
        |> decode.map(ClientRequestParamsVariantNewSessionRequest),
      list_sessions_request_decoder()
        |> decode.map(ClientRequestParamsVariantListSessionsRequest),
      delete_session_request_decoder()
        |> decode.map(ClientRequestParamsVariantDeleteSessionRequest),
      resume_session_request_decoder()
        |> decode.map(ClientRequestParamsVariantResumeSessionRequest),
      close_session_request_decoder()
        |> decode.map(ClientRequestParamsVariantCloseSessionRequest),
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use config_id <- decode.field("configId", session_config_id_decoder())
        use session_id <- decode.field("sessionId", session_id_decoder())
        use _ <- decode.field("type", string_literal_decoder("id"))
        use value <- decode.field("value", session_config_value_id_decoder())
        decode.success(
          ClientRequestParamsVariantSetSessionConfigOptionRequestObject(
            meta:,
            config_id:,
            session_id:,
            value:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use config_id <- decode.field("configId", session_config_id_decoder())
        use session_id <- decode.field("sessionId", session_id_decoder())
        use _ <- decode.field("type", string_literal_decoder("boolean"))
        use value <- decode.field("value", decode.bool)
        decode.success(
          ClientRequestParamsVariantSetSessionConfigOptionRequestObject2(
            meta:,
            config_id:,
            session_id:,
            value:,
          ),
        )
      },
      prompt_request_decoder()
        |> decode.map(ClientRequestParamsVariantPromptRequest),
      ext_request_decoder()
        |> decode.map(ClientRequestParamsVariantExtMethodRequest),
      json_value.decoder() |> decode.map(ClientRequestParamsVariantOther),
    ],
  )
}

pub fn client_request_params_to_json(value: ClientRequestParams) -> Json {
  case value {
    ClientRequestParamsVariantInitializeRequest(inner) ->
      initialize_request_to_json(inner)
    ClientRequestParamsVariantLoginAuthRequest(inner) ->
      login_auth_request_to_json(inner)
    ClientRequestParamsVariantLogoutAuthRequest(inner) ->
      logout_auth_request_to_json(inner)
    ClientRequestParamsVariantNewSessionRequest(inner) ->
      new_session_request_to_json(inner)
    ClientRequestParamsVariantListSessionsRequest(inner) ->
      list_sessions_request_to_json(inner)
    ClientRequestParamsVariantDeleteSessionRequest(inner) ->
      delete_session_request_to_json(inner)
    ClientRequestParamsVariantResumeSessionRequest(inner) ->
      resume_session_request_to_json(inner)
    ClientRequestParamsVariantCloseSessionRequest(inner) ->
      close_session_request_to_json(inner)
    ClientRequestParamsVariantSetSessionConfigOptionRequestObject(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("type", json.string("id")),
        #("value", session_config_value_id_to_json(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ClientRequestParamsVariantSetSessionConfigOptionRequestObject2(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("type", json.string("boolean")),
        #("value", json.bool(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ClientRequestParamsVariantPromptRequest(inner) ->
      prompt_request_to_json(inner)
    ClientRequestParamsVariantExtMethodRequest(inner) ->
      ext_request_to_json(inner)
    ClientRequestParamsVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type ClientResponse {
  ClientResponseVariantResult(id: RequestId, result: ClientResponseResult)
  ClientResponseVariantError(error: Error, id: RequestId)
}

pub fn client_response_decoder() -> Decoder(ClientResponse) {
  decode.one_of(
    {
      use id <- decode.field("id", request_id_decoder())
      use result <- decode.field("result", client_response_result_decoder())
      decode.success(ClientResponseVariantResult(id:, result:))
    },
    or: [
      {
        use error <- decode.field("error", error_decoder())
        use id <- decode.field("id", request_id_decoder())
        decode.success(ClientResponseVariantError(error:, id:))
      },
    ],
  )
}

pub fn client_response_to_json(value: ClientResponse) -> Json {
  case value {
    ClientResponseVariantResult(id:, result:) -> {
      let fields = [
        #("id", request_id_to_json(id)),
        #("result", client_response_result_to_json(result)),
      ]
      json.object(fields)
    }
    ClientResponseVariantError(error:, id:) -> {
      let fields = [
        #("error", error_to_json(error)),
        #("id", request_id_to_json(id)),
      ]
      json.object(fields)
    }
  }
}

pub type ClientResponseResult {
  ClientResponseResultVariantRequestPermissionResponse(
    RequestPermissionResponse,
  )
  ClientResponseResultVariantCreateElicitationResponseElicitationAcceptAction(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(
      option.Option(dict.Dict(String, ElicitationContentValue)),
    ),
  )
  ClientResponseResultVariantCreateElicitationResponseObject(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  ClientResponseResultVariantCreateElicitationResponseObject2(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  ClientResponseResultVariantExtMethodResponse(ExtResponse)
  ClientResponseResultVariantOther(json_value.JsonValue)
}

pub fn client_response_result_decoder() -> Decoder(ClientResponseResult) {
  decode.one_of(
    request_permission_response_decoder()
      |> decode.map(ClientResponseResultVariantRequestPermissionResponse),
    or: [
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("accept"))
        use content <- decode.optional_field(
          "content",
          option.None,
          decode.optional(decode.dict(
            decode.string,
            elicitation_content_value_decoder(),
          ))
            |> decode.map(option.Some),
        )
        decode.success(
          ClientResponseResultVariantCreateElicitationResponseElicitationAcceptAction(
            meta:,
            content:,
          ),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("decline"))
        decode.success(
          ClientResponseResultVariantCreateElicitationResponseObject(meta:),
        )
      },
      {
        use meta <- decode.optional_field(
          "_meta",
          option.None,
          decode.optional(decode.dict(decode.string, json_value.decoder()))
            |> decode.map(option.Some),
        )
        use _ <- decode.field("action", string_literal_decoder("cancel"))
        decode.success(
          ClientResponseResultVariantCreateElicitationResponseObject2(meta:),
        )
      },
      ext_response_decoder()
        |> decode.map(ClientResponseResultVariantExtMethodResponse),
      json_value.decoder() |> decode.map(ClientResponseResultVariantOther),
    ],
  )
}

pub fn client_response_result_to_json(value: ClientResponseResult) -> Json {
  case value {
    ClientResponseResultVariantRequestPermissionResponse(inner) ->
      request_permission_response_to_json(inner)
    ClientResponseResultVariantCreateElicitationResponseElicitationAcceptAction(
      meta:,
      content:,
    ) -> {
      let fields = [
        #("action", json.string("accept")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                elicitation_content_value_to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ClientResponseResultVariantCreateElicitationResponseObject(meta:) -> {
      let fields = [
        #("action", json.string("decline")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ClientResponseResultVariantCreateElicitationResponseObject2(meta:) -> {
      let fields = [
        #("action", json.string("cancel")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ClientResponseResultVariantExtMethodResponse(inner) ->
      ext_response_to_json(inner)
    ClientResponseResultVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type CloseSessionRequest {
  CloseSessionRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    session_id: SessionId,
  )
}

pub fn close_session_request_decoder() -> Decoder(CloseSessionRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use session_id <- decode.field("sessionId", session_id_decoder())
  decode.success(CloseSessionRequest(meta:, session_id:))
}

pub fn close_session_request_to_json(value: CloseSessionRequest) -> Json {
  let fields = [
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type CloseSessionResponse {
  CloseSessionResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn close_session_response_decoder() -> Decoder(CloseSessionResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(CloseSessionResponse(meta:))
}

pub fn close_session_response_to_json(value: CloseSessionResponse) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type CommandPermissionSubject {
  CommandPermissionSubject(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    command: String,
    cwd: AbsolutePath,
    terminal_id: option.Option(option.Option(TerminalId)),
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
}

pub fn command_permission_subject_decoder() -> Decoder(CommandPermissionSubject) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use command <- decode.field("command", decode.string)
  use cwd <- decode.field("cwd", absolute_path_decoder())
  use terminal_id <- decode.optional_field(
    "terminalId",
    option.None,
    decode.optional(terminal_id_decoder()) |> decode.map(option.Some),
  )
  use tool_call_id <- decode.optional_field(
    "toolCallId",
    option.None,
    decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
  )
  decode.success(CommandPermissionSubject(
    meta:,
    command:,
    cwd:,
    terminal_id:,
    tool_call_id:,
  ))
}

pub fn command_permission_subject_to_json(
  value: CommandPermissionSubject,
) -> Json {
  let fields = [
    #("command", json.string(value.command)),
    #("cwd", absolute_path_to_json(value.cwd)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.terminal_id {
    option.Some(inner) -> [
      #(
        "terminalId",
        json.nullable(inner, of: fn(inner) { terminal_id_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.tool_call_id {
    option.Some(inner) -> [
      #(
        "toolCallId",
        json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type CompleteElicitationNotification {
  CompleteElicitationNotification(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
  )
}

pub fn complete_elicitation_notification_decoder() -> Decoder(
  CompleteElicitationNotification,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use elicitation_id <- decode.field("elicitationId", elicitation_id_decoder())
  decode.success(CompleteElicitationNotification(meta:, elicitation_id:))
}

pub fn complete_elicitation_notification_to_json(
  value: CompleteElicitationNotification,
) -> Json {
  let fields = [
    #("elicitationId", elicitation_id_to_json(value.elicitation_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ConfigOptionUpdate {
  ConfigOptionUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_options: List(SessionConfigOption),
  )
}

pub fn config_option_update_decoder() -> Decoder(ConfigOptionUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use config_options <- decode.field(
    "configOptions",
    decode.list(of: session_config_option_decoder()),
  )
  decode.success(ConfigOptionUpdate(meta:, config_options:))
}

pub fn config_option_update_to_json(value: ConfigOptionUpdate) -> Json {
  let fields = [
    #(
      "configOptions",
      json.array(value.config_options, of: fn(inner) {
        session_config_option_to_json(inner)
      }),
    ),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Content {
  Content(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ContentBlock,
  )
}

pub fn content_decoder() -> Decoder(Content) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.field("content", content_block_decoder())
  decode.success(Content(meta:, content:))
}

pub fn content_to_json(value: Content) -> Json {
  let fields = [
    #("content", content_block_to_json(value.content)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ContentBlock {
  ContentBlockVariantText(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    text: String,
  )
  ContentBlockVariantImage(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    data: String,
    mime_type: MediaType,
    uri: option.Option(option.Option(String)),
  )
  ContentBlockVariantAudio(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    data: String,
    mime_type: MediaType,
  )
  ContentBlockVariantResourceLink(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    description: option.Option(option.Option(String)),
    icons: option.Option(option.Option(List(Icon))),
    mime_type: option.Option(option.Option(MediaType)),
    name: String,
    size: option.Option(option.Option(Int)),
    title: option.Option(option.Option(String)),
    uri: String,
  )
  ContentBlockVariantResource(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    resource: EmbeddedResourceResource,
  )
  ContentBlockVariantOther(json_value.JsonValue)
}

pub fn content_block_decoder() -> Decoder(ContentBlock) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "audio" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use annotations <- decode.optional_field(
        "annotations",
        option.None,
        decode.optional(annotations_decoder()) |> decode.map(option.Some),
      )
      use data <- decode.field("data", decode.string)
      use mime_type <- decode.field("mimeType", media_type_decoder())
      decode.success(ContentBlockVariantAudio(
        meta:,
        annotations:,
        data:,
        mime_type:,
      ))
    }
    "image" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use annotations <- decode.optional_field(
        "annotations",
        option.None,
        decode.optional(annotations_decoder()) |> decode.map(option.Some),
      )
      use data <- decode.field("data", decode.string)
      use mime_type <- decode.field("mimeType", media_type_decoder())
      use uri <- decode.optional_field(
        "uri",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      decode.success(ContentBlockVariantImage(
        meta:,
        annotations:,
        data:,
        mime_type:,
        uri:,
      ))
    }
    "resource" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use annotations <- decode.optional_field(
        "annotations",
        option.None,
        decode.optional(annotations_decoder()) |> decode.map(option.Some),
      )
      use resource <- decode.field(
        "resource",
        embedded_resource_resource_decoder(),
      )
      decode.success(ContentBlockVariantResource(meta:, annotations:, resource:))
    }
    "resource_link" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use annotations <- decode.optional_field(
        "annotations",
        option.None,
        decode.optional(annotations_decoder()) |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use icons <- decode.optional_field(
        "icons",
        option.None,
        decode.optional(decode.list(of: icon_decoder()))
          |> decode.map(option.Some),
      )
      use mime_type <- decode.optional_field(
        "mimeType",
        option.None,
        decode.optional(media_type_decoder()) |> decode.map(option.Some),
      )
      use name <- decode.field("name", decode.string)
      use size <- decode.optional_field(
        "size",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use uri <- decode.field("uri", decode.string)
      decode.success(ContentBlockVariantResourceLink(
        meta:,
        annotations:,
        description:,
        icons:,
        mime_type:,
        name:,
        size:,
        title:,
        uri:,
      ))
    }
    "text" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use annotations <- decode.optional_field(
        "annotations",
        option.None,
        decode.optional(annotations_decoder()) |> decode.map(option.Some),
      )
      use text <- decode.field("text", decode.string)
      decode.success(ContentBlockVariantText(meta:, annotations:, text:))
    }
    _ -> json_value.decoder() |> decode.map(ContentBlockVariantOther)
  }
}

pub fn content_block_to_json(value: ContentBlock) -> Json {
  case value {
    ContentBlockVariantText(meta:, annotations:, text:) -> {
      let fields = [
        #("type", json.string("text")),
        #("text", json.string(text)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case annotations {
        option.Some(inner) -> [
          #(
            "annotations",
            json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ContentBlockVariantImage(meta:, annotations:, data:, mime_type:, uri:) -> {
      let fields = [
        #("type", json.string("image")),
        #("data", json.string(data)),
        #("mimeType", media_type_to_json(mime_type)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case annotations {
        option.Some(inner) -> [
          #(
            "annotations",
            json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case uri {
        option.Some(inner) -> [
          #("uri", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ContentBlockVariantAudio(meta:, annotations:, data:, mime_type:) -> {
      let fields = [
        #("type", json.string("audio")),
        #("data", json.string(data)),
        #("mimeType", media_type_to_json(mime_type)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case annotations {
        option.Some(inner) -> [
          #(
            "annotations",
            json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ContentBlockVariantResourceLink(
      meta:,
      annotations:,
      description:,
      icons:,
      mime_type:,
      name:,
      size:,
      title:,
      uri:,
    ) -> {
      let fields = [
        #("type", json.string("resource_link")),
        #("name", json.string(name)),
        #("uri", json.string(uri)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case annotations {
        option.Some(inner) -> [
          #(
            "annotations",
            json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case icons {
        option.Some(inner) -> [
          #(
            "icons",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) { icon_to_json(inner) })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case mime_type {
        option.Some(inner) -> [
          #(
            "mimeType",
            json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case size {
        option.Some(inner) -> [
          #("size", json.nullable(inner, of: fn(inner) { json.int(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ContentBlockVariantResource(meta:, annotations:, resource:) -> {
      let fields = [
        #("type", json.string("resource")),
        #("resource", embedded_resource_resource_to_json(resource)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case annotations {
        option.Some(inner) -> [
          #(
            "annotations",
            json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ContentBlockVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type ContentChunk {
  ContentChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ContentBlock,
    message_id: MessageId,
  )
}

pub fn content_chunk_decoder() -> Decoder(ContentChunk) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.field("content", content_block_decoder())
  use message_id <- decode.field("messageId", message_id_decoder())
  decode.success(ContentChunk(meta:, content:, message_id:))
}

pub fn content_chunk_to_json(value: ContentChunk) -> Json {
  let fields = [
    #("content", content_block_to_json(value.content)),
    #("messageId", message_id_to_json(value.message_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Cost {
  Cost(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    amount: Float,
    currency: String,
  )
}

pub fn cost_decoder() -> Decoder(Cost) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use amount <- decode.field("amount", json_value.number_decoder())
  use currency <- decode.field("currency", decode.string)
  decode.success(Cost(meta:, amount:, currency:))
}

pub fn cost_to_json(value: Cost) -> Json {
  let fields = [
    #("amount", json.float(value.amount)),
    #("currency", json.string(value.currency)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type CreateElicitationRequest {
  CreateElicitationRequestVariantElicitationFormModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    requested_schema: ElicitationSchema,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
  CreateElicitationRequestVariantElicitationFormModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    message: String,
    request_id: RequestId,
    requested_schema: ElicitationSchema,
  )
  CreateElicitationRequestVariantElicitationUrlModeSession(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
    url: String,
  )
  CreateElicitationRequestVariantElicitationUrlModeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    elicitation_id: ElicitationId,
    message: String,
    request_id: RequestId,
    url: String,
  )
  CreateElicitationRequestVariantOther(json_value.JsonValue)
}

pub fn create_elicitation_request_decoder() -> Decoder(CreateElicitationRequest) {
  use discriminator <- decode.field("mode", decode.string)
  case discriminator {
    "form" -> {
      decode.one_of(
        {
          use meta <- decode.optional_field(
            "_meta",
            option.None,
            decode.optional(decode.dict(decode.string, json_value.decoder()))
              |> decode.map(option.Some),
          )
          use message <- decode.field("message", decode.string)
          use requested_schema <- decode.field(
            "requestedSchema",
            elicitation_schema_decoder(),
          )
          use session_id <- decode.field("sessionId", session_id_decoder())
          use tool_call_id <- decode.optional_field(
            "toolCallId",
            option.None,
            decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
          )
          decode.success(
            CreateElicitationRequestVariantElicitationFormModeSession(
              meta:,
              message:,
              requested_schema:,
              session_id:,
              tool_call_id:,
            ),
          )
        },
        or: [
          {
            use meta <- decode.optional_field(
              "_meta",
              option.None,
              decode.optional(decode.dict(decode.string, json_value.decoder()))
                |> decode.map(option.Some),
            )
            use message <- decode.field("message", decode.string)
            use request_id <- decode.field("requestId", request_id_decoder())
            use requested_schema <- decode.field(
              "requestedSchema",
              elicitation_schema_decoder(),
            )
            decode.success(
              CreateElicitationRequestVariantElicitationFormModeRequest(
                meta:,
                message:,
                request_id:,
                requested_schema:,
              ),
            )
          },
        ],
      )
    }
    "url" -> {
      decode.one_of(
        {
          use meta <- decode.optional_field(
            "_meta",
            option.None,
            decode.optional(decode.dict(decode.string, json_value.decoder()))
              |> decode.map(option.Some),
          )
          use elicitation_id <- decode.field(
            "elicitationId",
            elicitation_id_decoder(),
          )
          use message <- decode.field("message", decode.string)
          use session_id <- decode.field("sessionId", session_id_decoder())
          use tool_call_id <- decode.optional_field(
            "toolCallId",
            option.None,
            decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
          )
          use url <- decode.field("url", decode.string)
          decode.success(
            CreateElicitationRequestVariantElicitationUrlModeSession(
              meta:,
              elicitation_id:,
              message:,
              session_id:,
              tool_call_id:,
              url:,
            ),
          )
        },
        or: [
          {
            use meta <- decode.optional_field(
              "_meta",
              option.None,
              decode.optional(decode.dict(decode.string, json_value.decoder()))
                |> decode.map(option.Some),
            )
            use elicitation_id <- decode.field(
              "elicitationId",
              elicitation_id_decoder(),
            )
            use message <- decode.field("message", decode.string)
            use request_id <- decode.field("requestId", request_id_decoder())
            use url <- decode.field("url", decode.string)
            decode.success(
              CreateElicitationRequestVariantElicitationUrlModeRequest(
                meta:,
                elicitation_id:,
                message:,
                request_id:,
                url:,
              ),
            )
          },
        ],
      )
    }
    _ ->
      json_value.decoder() |> decode.map(CreateElicitationRequestVariantOther)
  }
}

pub fn create_elicitation_request_to_json(
  value: CreateElicitationRequest,
) -> Json {
  case value {
    CreateElicitationRequestVariantElicitationFormModeSession(
      meta:,
      message:,
      requested_schema:,
      session_id:,
      tool_call_id:,
    ) -> {
      let fields = [
        #("mode", json.string("form")),
        #("message", json.string(message)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
        #("sessionId", session_id_to_json(session_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    CreateElicitationRequestVariantElicitationFormModeRequest(
      meta:,
      message:,
      request_id:,
      requested_schema:,
    ) -> {
      let fields = [
        #("mode", json.string("form")),
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    CreateElicitationRequestVariantElicitationUrlModeSession(
      meta:,
      elicitation_id:,
      message:,
      session_id:,
      tool_call_id:,
      url:,
    ) -> {
      let fields = [
        #("mode", json.string("url")),
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("sessionId", session_id_to_json(session_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    CreateElicitationRequestVariantElicitationUrlModeRequest(
      meta:,
      elicitation_id:,
      message:,
      request_id:,
      url:,
    ) -> {
      let fields = [
        #("mode", json.string("url")),
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("message", json.string(message)),
        #("requestId", request_id_to_json(request_id)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    CreateElicitationRequestVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type CreateElicitationResponse {
  CreateElicitationResponseVariantAccept(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(
      option.Option(dict.Dict(String, ElicitationContentValue)),
    ),
  )
  CreateElicitationResponseVariantDecline(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  CreateElicitationResponseVariantCancel(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  CreateElicitationResponseVariantOther(json_value.JsonValue)
}

pub fn create_elicitation_response_decoder() -> Decoder(
  CreateElicitationResponse,
) {
  use discriminator <- decode.field("action", decode.string)
  case discriminator {
    "accept" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.optional_field(
        "content",
        option.None,
        decode.optional(decode.dict(
          decode.string,
          elicitation_content_value_decoder(),
        ))
          |> decode.map(option.Some),
      )
      decode.success(CreateElicitationResponseVariantAccept(meta:, content:))
    }
    "cancel" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      decode.success(CreateElicitationResponseVariantCancel(meta:))
    }
    "decline" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      decode.success(CreateElicitationResponseVariantDecline(meta:))
    }
    _ ->
      json_value.decoder() |> decode.map(CreateElicitationResponseVariantOther)
  }
}

pub fn create_elicitation_response_to_json(
  value: CreateElicitationResponse,
) -> Json {
  case value {
    CreateElicitationResponseVariantAccept(meta:, content:) -> {
      let fields = [
        #("action", json.string("accept")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                elicitation_content_value_to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    CreateElicitationResponseVariantDecline(meta:) -> {
      let fields = [
        #("action", json.string("decline")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    CreateElicitationResponseVariantCancel(meta:) -> {
      let fields = [
        #("action", json.string("cancel")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    CreateElicitationResponseVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type DeleteSessionRequest {
  DeleteSessionRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    session_id: SessionId,
  )
}

pub fn delete_session_request_decoder() -> Decoder(DeleteSessionRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use session_id <- decode.field("sessionId", session_id_decoder())
  decode.success(DeleteSessionRequest(meta:, session_id:))
}

pub fn delete_session_request_to_json(value: DeleteSessionRequest) -> Json {
  let fields = [
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type DeleteSessionResponse {
  DeleteSessionResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn delete_session_response_decoder() -> Decoder(DeleteSessionResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(DeleteSessionResponse(meta:))
}

pub fn delete_session_response_to_json(value: DeleteSessionResponse) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Diff {
  Diff(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    changes: List(DiffChange),
    patch: option.Option(option.Option(DiffPatch)),
  )
}

pub fn diff_decoder() -> Decoder(Diff) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use changes <- decode.field("changes", decode.list(of: diff_change_decoder()))
  use patch <- decode.optional_field(
    "patch",
    option.None,
    decode.optional(diff_patch_decoder()) |> decode.map(option.Some),
  )
  decode.success(Diff(meta:, changes:, patch:))
}

pub fn diff_to_json(value: Diff) -> Json {
  let fields = [
    #(
      "changes",
      json.array(value.changes, of: fn(inner) { diff_change_to_json(inner) }),
    ),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.patch {
    option.Some(inner) -> [
      #(
        "patch",
        json.nullable(inner, of: fn(inner) { diff_patch_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type DiffChange {
  DiffChangeVariantAdd(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    file_type: option.Option(option.Option(DiffFileType)),
    mime_type: option.Option(option.Option(MediaType)),
    path: AbsolutePath,
  )
  DiffChangeVariantDelete(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    file_type: option.Option(option.Option(DiffFileType)),
    mime_type: option.Option(option.Option(MediaType)),
    path: AbsolutePath,
  )
  DiffChangeVariantModify(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    file_type: option.Option(option.Option(DiffFileType)),
    mime_type: option.Option(option.Option(MediaType)),
    path: AbsolutePath,
  )
  DiffChangeVariantMove(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    file_type: option.Option(option.Option(DiffFileType)),
    mime_type: option.Option(option.Option(MediaType)),
    old_path: AbsolutePath,
    path: AbsolutePath,
  )
  DiffChangeVariantCopy(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    file_type: option.Option(option.Option(DiffFileType)),
    mime_type: option.Option(option.Option(MediaType)),
    old_path: AbsolutePath,
    path: AbsolutePath,
  )
  DiffChangeVariantOther(json_value.JsonValue)
}

pub fn diff_change_decoder() -> Decoder(DiffChange) {
  use discriminator <- decode.field("operation", decode.string)
  case discriminator {
    "add" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use file_type <- decode.optional_field(
        "fileType",
        option.None,
        decode.optional(diff_file_type_decoder()) |> decode.map(option.Some),
      )
      use mime_type <- decode.optional_field(
        "mimeType",
        option.None,
        decode.optional(media_type_decoder()) |> decode.map(option.Some),
      )
      use path <- decode.field("path", absolute_path_decoder())
      decode.success(DiffChangeVariantAdd(meta:, file_type:, mime_type:, path:))
    }
    "copy" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use file_type <- decode.optional_field(
        "fileType",
        option.None,
        decode.optional(diff_file_type_decoder()) |> decode.map(option.Some),
      )
      use mime_type <- decode.optional_field(
        "mimeType",
        option.None,
        decode.optional(media_type_decoder()) |> decode.map(option.Some),
      )
      use old_path <- decode.field("oldPath", absolute_path_decoder())
      use path <- decode.field("path", absolute_path_decoder())
      decode.success(DiffChangeVariantCopy(
        meta:,
        file_type:,
        mime_type:,
        old_path:,
        path:,
      ))
    }
    "delete" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use file_type <- decode.optional_field(
        "fileType",
        option.None,
        decode.optional(diff_file_type_decoder()) |> decode.map(option.Some),
      )
      use mime_type <- decode.optional_field(
        "mimeType",
        option.None,
        decode.optional(media_type_decoder()) |> decode.map(option.Some),
      )
      use path <- decode.field("path", absolute_path_decoder())
      decode.success(DiffChangeVariantDelete(
        meta:,
        file_type:,
        mime_type:,
        path:,
      ))
    }
    "modify" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use file_type <- decode.optional_field(
        "fileType",
        option.None,
        decode.optional(diff_file_type_decoder()) |> decode.map(option.Some),
      )
      use mime_type <- decode.optional_field(
        "mimeType",
        option.None,
        decode.optional(media_type_decoder()) |> decode.map(option.Some),
      )
      use path <- decode.field("path", absolute_path_decoder())
      decode.success(DiffChangeVariantModify(
        meta:,
        file_type:,
        mime_type:,
        path:,
      ))
    }
    "move" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use file_type <- decode.optional_field(
        "fileType",
        option.None,
        decode.optional(diff_file_type_decoder()) |> decode.map(option.Some),
      )
      use mime_type <- decode.optional_field(
        "mimeType",
        option.None,
        decode.optional(media_type_decoder()) |> decode.map(option.Some),
      )
      use old_path <- decode.field("oldPath", absolute_path_decoder())
      use path <- decode.field("path", absolute_path_decoder())
      decode.success(DiffChangeVariantMove(
        meta:,
        file_type:,
        mime_type:,
        old_path:,
        path:,
      ))
    }
    _ -> json_value.decoder() |> decode.map(DiffChangeVariantOther)
  }
}

pub fn diff_change_to_json(value: DiffChange) -> Json {
  case value {
    DiffChangeVariantAdd(meta:, file_type:, mime_type:, path:) -> {
      let fields = [
        #("operation", json.string("add")),
        #("path", absolute_path_to_json(path)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case file_type {
        option.Some(inner) -> [
          #(
            "fileType",
            json.nullable(inner, of: fn(inner) { diff_file_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case mime_type {
        option.Some(inner) -> [
          #(
            "mimeType",
            json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    DiffChangeVariantDelete(meta:, file_type:, mime_type:, path:) -> {
      let fields = [
        #("operation", json.string("delete")),
        #("path", absolute_path_to_json(path)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case file_type {
        option.Some(inner) -> [
          #(
            "fileType",
            json.nullable(inner, of: fn(inner) { diff_file_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case mime_type {
        option.Some(inner) -> [
          #(
            "mimeType",
            json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    DiffChangeVariantModify(meta:, file_type:, mime_type:, path:) -> {
      let fields = [
        #("operation", json.string("modify")),
        #("path", absolute_path_to_json(path)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case file_type {
        option.Some(inner) -> [
          #(
            "fileType",
            json.nullable(inner, of: fn(inner) { diff_file_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case mime_type {
        option.Some(inner) -> [
          #(
            "mimeType",
            json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    DiffChangeVariantMove(meta:, file_type:, mime_type:, old_path:, path:) -> {
      let fields = [
        #("operation", json.string("move")),
        #("oldPath", absolute_path_to_json(old_path)),
        #("path", absolute_path_to_json(path)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case file_type {
        option.Some(inner) -> [
          #(
            "fileType",
            json.nullable(inner, of: fn(inner) { diff_file_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case mime_type {
        option.Some(inner) -> [
          #(
            "mimeType",
            json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    DiffChangeVariantCopy(meta:, file_type:, mime_type:, old_path:, path:) -> {
      let fields = [
        #("operation", json.string("copy")),
        #("oldPath", absolute_path_to_json(old_path)),
        #("path", absolute_path_to_json(path)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case file_type {
        option.Some(inner) -> [
          #(
            "fileType",
            json.nullable(inner, of: fn(inner) { diff_file_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case mime_type {
        option.Some(inner) -> [
          #(
            "mimeType",
            json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    DiffChangeVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type DiffFileType {
  DiffFileTypeVariantText
  DiffFileTypeVariantBinary
  DiffFileTypeVariantDirectory
  DiffFileTypeVariantSymlink
  DiffFileTypeVariantUnknown(String)
}

pub fn diff_file_type_decoder() -> Decoder(DiffFileType) {
  decode.one_of(
    string_literal_decoder("text")
      |> decode.map(fn(_) { DiffFileTypeVariantText }),
    or: [
      string_literal_decoder("binary")
        |> decode.map(fn(_) { DiffFileTypeVariantBinary }),
      string_literal_decoder("directory")
        |> decode.map(fn(_) { DiffFileTypeVariantDirectory }),
      string_literal_decoder("symlink")
        |> decode.map(fn(_) { DiffFileTypeVariantSymlink }),
      decode.string |> decode.map(DiffFileTypeVariantUnknown),
    ],
  )
}

pub fn diff_file_type_to_json(value: DiffFileType) -> Json {
  case value {
    DiffFileTypeVariantText -> json.string("text")
    DiffFileTypeVariantBinary -> json.string("binary")
    DiffFileTypeVariantDirectory -> json.string("directory")
    DiffFileTypeVariantSymlink -> json.string("symlink")
    DiffFileTypeVariantUnknown(inner) -> json.string(inner)
  }
}

pub type DiffPatch {
  DiffPatch(format: DiffPatchFormat, text: String)
}

pub fn diff_patch_decoder() -> Decoder(DiffPatch) {
  use format <- decode.field("format", diff_patch_format_decoder())
  use text <- decode.field("text", decode.string)
  decode.success(DiffPatch(format:, text:))
}

pub fn diff_patch_to_json(value: DiffPatch) -> Json {
  let fields = [
    #("format", diff_patch_format_to_json(value.format)),
    #("text", json.string(value.text)),
  ]
  json.object(fields)
}

pub type DiffPatchFormat {
  DiffPatchFormatVariantGitPatch
  DiffPatchFormatVariantUnknown(String)
}

pub fn diff_patch_format_decoder() -> Decoder(DiffPatchFormat) {
  decode.one_of(
    string_literal_decoder("git_patch")
      |> decode.map(fn(_) { DiffPatchFormatVariantGitPatch }),
    or: [
      decode.string |> decode.map(DiffPatchFormatVariantUnknown),
    ],
  )
}

pub fn diff_patch_format_to_json(value: DiffPatchFormat) -> Json {
  case value {
    DiffPatchFormatVariantGitPatch -> json.string("git_patch")
    DiffPatchFormatVariantUnknown(inner) -> json.string(inner)
  }
}

pub type DiffPathChange {
  DiffPathChange(path: AbsolutePath)
}

pub fn diff_path_change_decoder() -> Decoder(DiffPathChange) {
  use path <- decode.field("path", absolute_path_decoder())
  decode.success(DiffPathChange(path:))
}

pub fn diff_path_change_to_json(value: DiffPathChange) -> Json {
  let fields = [
    #("path", absolute_path_to_json(value.path)),
  ]
  json.object(fields)
}

pub type DiffPathPairChange {
  DiffPathPairChange(old_path: AbsolutePath, path: AbsolutePath)
}

pub fn diff_path_pair_change_decoder() -> Decoder(DiffPathPairChange) {
  use old_path <- decode.field("oldPath", absolute_path_decoder())
  use path <- decode.field("path", absolute_path_decoder())
  decode.success(DiffPathPairChange(old_path:, path:))
}

pub fn diff_path_pair_change_to_json(value: DiffPathPairChange) -> Json {
  let fields = [
    #("oldPath", absolute_path_to_json(value.old_path)),
    #("path", absolute_path_to_json(value.path)),
  ]
  json.object(fields)
}

pub type ElicitationAcceptAction {
  ElicitationAcceptAction(
    content: option.Option(
      option.Option(dict.Dict(String, ElicitationContentValue)),
    ),
  )
}

pub fn elicitation_accept_action_decoder() -> Decoder(ElicitationAcceptAction) {
  use content <- decode.optional_field(
    "content",
    option.None,
    decode.optional(decode.dict(
      decode.string,
      elicitation_content_value_decoder(),
    ))
      |> decode.map(option.Some),
  )
  decode.success(ElicitationAcceptAction(content:))
}

pub fn elicitation_accept_action_to_json(
  value: ElicitationAcceptAction,
) -> Json {
  let fields = []
  let fields = case value.content {
    option.Some(inner) -> [
      #(
        "content",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            elicitation_content_value_to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ElicitationCapabilities {
  ElicitationCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    form: option.Option(option.Option(ElicitationFormCapabilities)),
    url: option.Option(option.Option(ElicitationUrlCapabilities)),
  )
}

pub fn elicitation_capabilities_decoder() -> Decoder(ElicitationCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use form <- decode.optional_field(
    "form",
    option.None,
    decode.optional(elicitation_form_capabilities_decoder())
      |> decode.map(option.Some),
  )
  use url <- decode.optional_field(
    "url",
    option.None,
    decode.optional(elicitation_url_capabilities_decoder())
      |> decode.map(option.Some),
  )
  decode.success(ElicitationCapabilities(meta:, form:, url:))
}

pub fn elicitation_capabilities_to_json(
  value: ElicitationCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.form {
    option.Some(inner) -> [
      #(
        "form",
        json.nullable(inner, of: fn(inner) {
          elicitation_form_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.url {
    option.Some(inner) -> [
      #(
        "url",
        json.nullable(inner, of: fn(inner) {
          elicitation_url_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ElicitationContentValue {
  ElicitationContentValueVariantString(String)
  ElicitationContentValueVariantInteger(Int)
  ElicitationContentValueVariantNumber(Float)
  ElicitationContentValueVariantBoolean(Bool)
  ElicitationContentValueVariantStringArray(List(String))
}

pub fn elicitation_content_value_decoder() -> Decoder(ElicitationContentValue) {
  decode.one_of(
    decode.string |> decode.map(ElicitationContentValueVariantString),
    or: [
      decode.int |> decode.map(ElicitationContentValueVariantInteger),
      json_value.number_decoder()
        |> decode.map(ElicitationContentValueVariantNumber),
      decode.bool |> decode.map(ElicitationContentValueVariantBoolean),
      decode.list(of: decode.string)
        |> decode.map(ElicitationContentValueVariantStringArray),
    ],
  )
}

pub fn elicitation_content_value_to_json(
  value: ElicitationContentValue,
) -> Json {
  case value {
    ElicitationContentValueVariantString(inner) -> json.string(inner)
    ElicitationContentValueVariantInteger(inner) -> json.int(inner)
    ElicitationContentValueVariantNumber(inner) -> json.float(inner)
    ElicitationContentValueVariantBoolean(inner) -> json.bool(inner)
    ElicitationContentValueVariantStringArray(inner) ->
      json.array(inner, of: fn(inner) { json.string(inner) })
  }
}

pub type ElicitationFormCapabilities {
  ElicitationFormCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn elicitation_form_capabilities_decoder() -> Decoder(
  ElicitationFormCapabilities,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(ElicitationFormCapabilities(meta:))
}

pub fn elicitation_form_capabilities_to_json(
  value: ElicitationFormCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ElicitationFormMode {
  ElicitationFormModeVariantSession(
    requested_schema: ElicitationSchema,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
  ElicitationFormModeVariantRequest(
    request_id: RequestId,
    requested_schema: ElicitationSchema,
  )
}

pub fn elicitation_form_mode_decoder() -> Decoder(ElicitationFormMode) {
  decode.one_of(
    {
      use requested_schema <- decode.field(
        "requestedSchema",
        elicitation_schema_decoder(),
      )
      use session_id <- decode.field("sessionId", session_id_decoder())
      use tool_call_id <- decode.optional_field(
        "toolCallId",
        option.None,
        decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
      )
      decode.success(ElicitationFormModeVariantSession(
        requested_schema:,
        session_id:,
        tool_call_id:,
      ))
    },
    or: [
      {
        use request_id <- decode.field("requestId", request_id_decoder())
        use requested_schema <- decode.field(
          "requestedSchema",
          elicitation_schema_decoder(),
        )
        decode.success(ElicitationFormModeVariantRequest(
          request_id:,
          requested_schema:,
        ))
      },
    ],
  )
}

pub fn elicitation_form_mode_to_json(value: ElicitationFormMode) -> Json {
  case value {
    ElicitationFormModeVariantSession(
      requested_schema:,
      session_id:,
      tool_call_id:,
    ) -> {
      let fields = [
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
        #("sessionId", session_id_to_json(session_id)),
      ]
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ElicitationFormModeVariantRequest(request_id:, requested_schema:) -> {
      let fields = [
        #("requestId", request_id_to_json(request_id)),
        #("requestedSchema", elicitation_schema_to_json(requested_schema)),
      ]
      json.object(fields)
    }
  }
}

pub type ElicitationId =
  String

pub fn elicitation_id_decoder() -> Decoder(ElicitationId) {
  decode.string
}

pub fn elicitation_id_to_json(value: ElicitationId) -> Json {
  json.string(value)
}

pub type ElicitationPropertySchema {
  ElicitationPropertySchemaVariantString(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(String)),
    description: option.Option(option.Option(String)),
    enum: option.Option(option.Option(List(String))),
    format: option.Option(option.Option(StringFormat)),
    max_length: option.Option(option.Option(Int)),
    min_length: option.Option(option.Option(Int)),
    one_of: option.Option(option.Option(List(EnumOption))),
    pattern: option.Option(option.Option(String)),
    title: option.Option(option.Option(String)),
  )
  ElicitationPropertySchemaVariantNumber(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(Float)),
    description: option.Option(option.Option(String)),
    maximum: option.Option(option.Option(Float)),
    minimum: option.Option(option.Option(Float)),
    title: option.Option(option.Option(String)),
  )
  ElicitationPropertySchemaVariantInteger(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(Int)),
    description: option.Option(option.Option(String)),
    maximum: option.Option(option.Option(Int)),
    minimum: option.Option(option.Option(Int)),
    title: option.Option(option.Option(String)),
  )
  ElicitationPropertySchemaVariantBoolean(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(Bool)),
    description: option.Option(option.Option(String)),
    title: option.Option(option.Option(String)),
  )
  ElicitationPropertySchemaVariantArray(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(List(String))),
    description: option.Option(option.Option(String)),
    items: MultiSelectItems,
    max_items: option.Option(option.Option(Int)),
    min_items: option.Option(option.Option(Int)),
    title: option.Option(option.Option(String)),
  )
  ElicitationPropertySchemaVariantOther(json_value.JsonValue)
}

pub fn elicitation_property_schema_decoder() -> Decoder(
  ElicitationPropertySchema,
) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "array" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use default <- decode.optional_field(
        "default",
        option.None,
        decode.optional(decode.list(of: decode.string))
          |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use items <- decode.field("items", multi_select_items_decoder())
      use max_items <- decode.optional_field(
        "maxItems",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use min_items <- decode.optional_field(
        "minItems",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      decode.success(ElicitationPropertySchemaVariantArray(
        meta:,
        default:,
        description:,
        items:,
        max_items:,
        min_items:,
        title:,
      ))
    }
    "boolean" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use default <- decode.optional_field(
        "default",
        option.None,
        decode.optional(decode.bool) |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      decode.success(ElicitationPropertySchemaVariantBoolean(
        meta:,
        default:,
        description:,
        title:,
      ))
    }
    "integer" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use default <- decode.optional_field(
        "default",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use maximum <- decode.optional_field(
        "maximum",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use minimum <- decode.optional_field(
        "minimum",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      decode.success(ElicitationPropertySchemaVariantInteger(
        meta:,
        default:,
        description:,
        maximum:,
        minimum:,
        title:,
      ))
    }
    "number" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use default <- decode.optional_field(
        "default",
        option.None,
        decode.optional(json_value.number_decoder()) |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use maximum <- decode.optional_field(
        "maximum",
        option.None,
        decode.optional(json_value.number_decoder()) |> decode.map(option.Some),
      )
      use minimum <- decode.optional_field(
        "minimum",
        option.None,
        decode.optional(json_value.number_decoder()) |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      decode.success(ElicitationPropertySchemaVariantNumber(
        meta:,
        default:,
        description:,
        maximum:,
        minimum:,
        title:,
      ))
    }
    "string" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use default <- decode.optional_field(
        "default",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use enum <- decode.optional_field(
        "enum",
        option.None,
        decode.optional(
          decode.list(of: decode.string)
          |> decode.then(fn(items) {
            case items {
              [] -> decode.failure([], expected: "non-empty list")
              [_, ..] -> decode.success(items)
            }
          }),
        )
          |> decode.map(option.Some),
      )
      use format <- decode.optional_field(
        "format",
        option.None,
        decode.optional(string_format_decoder()) |> decode.map(option.Some),
      )
      use max_length <- decode.optional_field(
        "maxLength",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use min_length <- decode.optional_field(
        "minLength",
        option.None,
        decode.optional(decode.int) |> decode.map(option.Some),
      )
      use one_of <- decode.optional_field(
        "oneOf",
        option.None,
        decode.optional(
          decode.list(of: enum_option_decoder())
          |> decode.then(fn(items) {
            case items {
              [] -> decode.failure([], expected: "non-empty list")
              [_, ..] -> decode.success(items)
            }
          }),
        )
          |> decode.map(option.Some),
      )
      use pattern <- decode.optional_field(
        "pattern",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      decode.success(ElicitationPropertySchemaVariantString(
        meta:,
        default:,
        description:,
        enum:,
        format:,
        max_length:,
        min_length:,
        one_of:,
        pattern:,
        title:,
      ))
    }
    _ ->
      json_value.decoder() |> decode.map(ElicitationPropertySchemaVariantOther)
  }
}

pub fn elicitation_property_schema_to_json(
  value: ElicitationPropertySchema,
) -> Json {
  case value {
    ElicitationPropertySchemaVariantString(
      meta:,
      default:,
      description:,
      enum:,
      format:,
      max_length:,
      min_length:,
      one_of:,
      pattern:,
      title:,
    ) -> {
      let fields = [
        #("type", json.string("string")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case default {
        option.Some(inner) -> [
          #(
            "default",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case enum {
        option.Some(inner) -> [
          #(
            "enum",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) { json.string(inner) })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case format {
        option.Some(inner) -> [
          #(
            "format",
            json.nullable(inner, of: fn(inner) { string_format_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case max_length {
        option.Some(inner) -> [
          #(
            "maxLength",
            json.nullable(inner, of: fn(inner) { json.int(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case min_length {
        option.Some(inner) -> [
          #(
            "minLength",
            json.nullable(inner, of: fn(inner) { json.int(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case one_of {
        option.Some(inner) -> [
          #(
            "oneOf",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) { enum_option_to_json(inner) })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case pattern {
        option.Some(inner) -> [
          #(
            "pattern",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ElicitationPropertySchemaVariantNumber(
      meta:,
      default:,
      description:,
      maximum:,
      minimum:,
      title:,
    ) -> {
      let fields = [
        #("type", json.string("number")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case default {
        option.Some(inner) -> [
          #(
            "default",
            json.nullable(inner, of: fn(inner) { json.float(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case maximum {
        option.Some(inner) -> [
          #(
            "maximum",
            json.nullable(inner, of: fn(inner) { json.float(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case minimum {
        option.Some(inner) -> [
          #(
            "minimum",
            json.nullable(inner, of: fn(inner) { json.float(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ElicitationPropertySchemaVariantInteger(
      meta:,
      default:,
      description:,
      maximum:,
      minimum:,
      title:,
    ) -> {
      let fields = [
        #("type", json.string("integer")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case default {
        option.Some(inner) -> [
          #("default", json.nullable(inner, of: fn(inner) { json.int(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case maximum {
        option.Some(inner) -> [
          #("maximum", json.nullable(inner, of: fn(inner) { json.int(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case minimum {
        option.Some(inner) -> [
          #("minimum", json.nullable(inner, of: fn(inner) { json.int(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ElicitationPropertySchemaVariantBoolean(
      meta:,
      default:,
      description:,
      title:,
    ) -> {
      let fields = [
        #("type", json.string("boolean")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case default {
        option.Some(inner) -> [
          #("default", json.nullable(inner, of: fn(inner) { json.bool(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ElicitationPropertySchemaVariantArray(
      meta:,
      default:,
      description:,
      items:,
      max_items:,
      min_items:,
      title:,
    ) -> {
      let fields = [
        #("type", json.string("array")),
        #("items", multi_select_items_to_json(items)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case default {
        option.Some(inner) -> [
          #(
            "default",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) { json.string(inner) })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case max_items {
        option.Some(inner) -> [
          #("maxItems", json.nullable(inner, of: fn(inner) { json.int(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case min_items {
        option.Some(inner) -> [
          #("minItems", json.nullable(inner, of: fn(inner) { json.int(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ElicitationPropertySchemaVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type ElicitationRequestScope {
  ElicitationRequestScope(request_id: RequestId)
}

pub fn elicitation_request_scope_decoder() -> Decoder(ElicitationRequestScope) {
  use request_id <- decode.field("requestId", request_id_decoder())
  decode.success(ElicitationRequestScope(request_id:))
}

pub fn elicitation_request_scope_to_json(
  value: ElicitationRequestScope,
) -> Json {
  let fields = [
    #("requestId", request_id_to_json(value.request_id)),
  ]
  json.object(fields)
}

pub type ElicitationSchema {
  ElicitationSchema(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    description: option.Option(option.Option(String)),
    properties: option.Option(dict.Dict(String, ElicitationPropertySchema)),
    required: option.Option(option.Option(List(String))),
    title: option.Option(option.Option(String)),
    type_: option.Option(ElicitationSchemaType),
  )
}

pub fn elicitation_schema_decoder() -> Decoder(ElicitationSchema) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use properties <- decode.optional_field(
    "properties",
    option.None,
    decode.dict(decode.string, elicitation_property_schema_decoder())
      |> decode.map(option.Some),
  )
  use required <- decode.optional_field(
    "required",
    option.None,
    decode.optional(decode.list(of: decode.string)) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use type_ <- decode.optional_field(
    "type",
    option.None,
    elicitation_schema_type_decoder() |> decode.map(option.Some),
  )
  decode.success(ElicitationSchema(
    meta:,
    description:,
    properties:,
    required:,
    title:,
    type_:,
  ))
}

pub fn elicitation_schema_to_json(value: ElicitationSchema) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.properties {
    option.Some(inner) -> [
      #(
        "properties",
        json.dict(inner, fn(key) { key }, fn(inner) {
          elicitation_property_schema_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.required {
    option.Some(inner) -> [
      #(
        "required",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { json.string(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.type_ {
    option.Some(inner) -> [
      #("type", elicitation_schema_type_to_json(inner)),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ElicitationSchemaType {
  ElicitationSchemaTypeVariantObject
}

pub fn elicitation_schema_type_decoder() -> Decoder(ElicitationSchemaType) {
  decode.one_of(
    string_literal_decoder("object")
      |> decode.map(fn(_) { ElicitationSchemaTypeVariantObject }),
    or: [],
  )
}

pub fn elicitation_schema_type_to_json(value: ElicitationSchemaType) -> Json {
  case value {
    ElicitationSchemaTypeVariantObject -> json.string("object")
  }
}

pub type ElicitationSessionScope {
  ElicitationSessionScope(
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
}

pub fn elicitation_session_scope_decoder() -> Decoder(ElicitationSessionScope) {
  use session_id <- decode.field("sessionId", session_id_decoder())
  use tool_call_id <- decode.optional_field(
    "toolCallId",
    option.None,
    decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
  )
  decode.success(ElicitationSessionScope(session_id:, tool_call_id:))
}

pub fn elicitation_session_scope_to_json(
  value: ElicitationSessionScope,
) -> Json {
  let fields = [
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.tool_call_id {
    option.Some(inner) -> [
      #(
        "toolCallId",
        json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ElicitationUrlCapabilities {
  ElicitationUrlCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn elicitation_url_capabilities_decoder() -> Decoder(
  ElicitationUrlCapabilities,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(ElicitationUrlCapabilities(meta:))
}

pub fn elicitation_url_capabilities_to_json(
  value: ElicitationUrlCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ElicitationUrlMode {
  ElicitationUrlModeVariantSession(
    elicitation_id: ElicitationId,
    session_id: SessionId,
    tool_call_id: option.Option(option.Option(ToolCallId)),
    url: String,
  )
  ElicitationUrlModeVariantRequest(
    elicitation_id: ElicitationId,
    request_id: RequestId,
    url: String,
  )
}

pub fn elicitation_url_mode_decoder() -> Decoder(ElicitationUrlMode) {
  decode.one_of(
    {
      use elicitation_id <- decode.field(
        "elicitationId",
        elicitation_id_decoder(),
      )
      use session_id <- decode.field("sessionId", session_id_decoder())
      use tool_call_id <- decode.optional_field(
        "toolCallId",
        option.None,
        decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
      )
      use url <- decode.field("url", decode.string)
      decode.success(ElicitationUrlModeVariantSession(
        elicitation_id:,
        session_id:,
        tool_call_id:,
        url:,
      ))
    },
    or: [
      {
        use elicitation_id <- decode.field(
          "elicitationId",
          elicitation_id_decoder(),
        )
        use request_id <- decode.field("requestId", request_id_decoder())
        use url <- decode.field("url", decode.string)
        decode.success(ElicitationUrlModeVariantRequest(
          elicitation_id:,
          request_id:,
          url:,
        ))
      },
    ],
  )
}

pub fn elicitation_url_mode_to_json(value: ElicitationUrlMode) -> Json {
  case value {
    ElicitationUrlModeVariantSession(
      elicitation_id:,
      session_id:,
      tool_call_id:,
      url:,
    ) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("url", json.string(url)),
      ]
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ElicitationUrlModeVariantRequest(elicitation_id:, request_id:, url:) -> {
      let fields = [
        #("elicitationId", elicitation_id_to_json(elicitation_id)),
        #("requestId", request_id_to_json(request_id)),
        #("url", json.string(url)),
      ]
      json.object(fields)
    }
  }
}

pub type EmbeddedResource {
  EmbeddedResource(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    resource: EmbeddedResourceResource,
  )
}

pub fn embedded_resource_decoder() -> Decoder(EmbeddedResource) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use annotations <- decode.optional_field(
    "annotations",
    option.None,
    decode.optional(annotations_decoder()) |> decode.map(option.Some),
  )
  use resource <- decode.field("resource", embedded_resource_resource_decoder())
  decode.success(EmbeddedResource(meta:, annotations:, resource:))
}

pub fn embedded_resource_to_json(value: EmbeddedResource) -> Json {
  let fields = [
    #("resource", embedded_resource_resource_to_json(value.resource)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.annotations {
    option.Some(inner) -> [
      #(
        "annotations",
        json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type EmbeddedResourceResource {
  EmbeddedResourceResourceVariantTextResourceContents(TextResourceContents)
  EmbeddedResourceResourceVariantBlobResourceContents(BlobResourceContents)
}

pub fn embedded_resource_resource_decoder() -> Decoder(EmbeddedResourceResource) {
  decode.one_of(
    text_resource_contents_decoder()
      |> decode.map(EmbeddedResourceResourceVariantTextResourceContents),
    or: [
      blob_resource_contents_decoder()
      |> decode.map(EmbeddedResourceResourceVariantBlobResourceContents),
    ],
  )
}

pub fn embedded_resource_resource_to_json(
  value: EmbeddedResourceResource,
) -> Json {
  case value {
    EmbeddedResourceResourceVariantTextResourceContents(inner) ->
      text_resource_contents_to_json(inner)
    EmbeddedResourceResourceVariantBlobResourceContents(inner) ->
      blob_resource_contents_to_json(inner)
  }
}

pub type EnumOption {
  EnumOption(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    const_: String,
    description: option.Option(option.Option(String)),
    title: String,
  )
}

pub fn enum_option_decoder() -> Decoder(EnumOption) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use const_ <- decode.field("const", decode.string)
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use title <- decode.field("title", decode.string)
  decode.success(EnumOption(meta:, const_:, description:, title:))
}

pub fn enum_option_to_json(value: EnumOption) -> Json {
  let fields = [
    #("const", json.string(value.const_)),
    #("title", json.string(value.title)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type EnvVariable {
  EnvVariable(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    name: String,
    value: String,
  )
}

pub fn env_variable_decoder() -> Decoder(EnvVariable) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  use value <- decode.field("value", decode.string)
  decode.success(EnvVariable(meta:, name:, value:))
}

pub fn env_variable_to_json(value: EnvVariable) -> Json {
  let fields = [
    #("name", json.string(value.name)),
    #("value", json.string(value.value)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Error {
  Error(
    code: ErrorCode,
    data: option.Option(json_value.JsonValue),
    message: String,
  )
}

pub fn error_decoder() -> Decoder(Error) {
  use code <- decode.field("code", error_code_decoder())
  use data <- decode.optional_field(
    "data",
    option.None,
    json_value.decoder() |> decode.map(option.Some),
  )
  use message <- decode.field("message", decode.string)
  decode.success(Error(code:, data:, message:))
}

pub fn error_to_json(value: Error) -> Json {
  let fields = [
    #("code", error_code_to_json(value.code)),
    #("message", json.string(value.message)),
  ]
  let fields = case value.data {
    option.Some(inner) -> [#("data", json_value.to_json(inner)), ..fields]
    option.None -> fields
  }
  json.object(fields)
}

pub type ErrorCode {
  ErrorCodeVariantParseError
  ErrorCodeVariantInvalidRequest
  ErrorCodeVariantMethodNotFound
  ErrorCodeVariantInvalidParams
  ErrorCodeVariantInternalError
  ErrorCodeVariantRequestCancelled
  ErrorCodeVariantAuthenticationRequired
  ErrorCodeVariantResourceNotFound
  ErrorCodeVariantUnknown(Int)
}

pub fn error_code_decoder() -> Decoder(ErrorCode) {
  decode.one_of(
    int_literal_decoder(-32_700)
      |> decode.map(fn(_) { ErrorCodeVariantParseError }),
    or: [
      int_literal_decoder(-32_600)
        |> decode.map(fn(_) { ErrorCodeVariantInvalidRequest }),
      int_literal_decoder(-32_601)
        |> decode.map(fn(_) { ErrorCodeVariantMethodNotFound }),
      int_literal_decoder(-32_602)
        |> decode.map(fn(_) { ErrorCodeVariantInvalidParams }),
      int_literal_decoder(-32_603)
        |> decode.map(fn(_) { ErrorCodeVariantInternalError }),
      int_literal_decoder(-32_800)
        |> decode.map(fn(_) { ErrorCodeVariantRequestCancelled }),
      int_literal_decoder(-32_000)
        |> decode.map(fn(_) { ErrorCodeVariantAuthenticationRequired }),
      int_literal_decoder(-32_002)
        |> decode.map(fn(_) { ErrorCodeVariantResourceNotFound }),
      decode.int |> decode.map(ErrorCodeVariantUnknown),
    ],
  )
}

pub fn error_code_to_json(value: ErrorCode) -> Json {
  case value {
    ErrorCodeVariantParseError -> json.int(-32_700)
    ErrorCodeVariantInvalidRequest -> json.int(-32_600)
    ErrorCodeVariantMethodNotFound -> json.int(-32_601)
    ErrorCodeVariantInvalidParams -> json.int(-32_602)
    ErrorCodeVariantInternalError -> json.int(-32_603)
    ErrorCodeVariantRequestCancelled -> json.int(-32_800)
    ErrorCodeVariantAuthenticationRequired -> json.int(-32_000)
    ErrorCodeVariantResourceNotFound -> json.int(-32_002)
    ErrorCodeVariantUnknown(inner) -> json.int(inner)
  }
}

pub type ExtNotification =
  json_value.JsonValue

pub fn ext_notification_decoder() -> Decoder(ExtNotification) {
  json_value.decoder()
}

pub fn ext_notification_to_json(value: ExtNotification) -> Json {
  json_value.to_json(value)
}

pub type ExtRequest =
  json_value.JsonValue

pub fn ext_request_decoder() -> Decoder(ExtRequest) {
  json_value.decoder()
}

pub fn ext_request_to_json(value: ExtRequest) -> Json {
  json_value.to_json(value)
}

pub type ExtResponse =
  json_value.JsonValue

pub fn ext_response_decoder() -> Decoder(ExtResponse) {
  json_value.decoder()
}

pub fn ext_response_to_json(value: ExtResponse) -> Json {
  json_value.to_json(value)
}

pub type HttpHeader {
  HttpHeader(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    name: String,
    value: String,
  )
}

pub fn http_header_decoder() -> Decoder(HttpHeader) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  use value <- decode.field("value", decode.string)
  decode.success(HttpHeader(meta:, name:, value:))
}

pub fn http_header_to_json(value: HttpHeader) -> Json {
  let fields = [
    #("name", json.string(value.name)),
    #("value", json.string(value.value)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Icon {
  Icon(
    mime_type: option.Option(option.Option(MediaType)),
    sizes: option.Option(option.Option(List(String))),
    src: String,
    theme: option.Option(option.Option(IconTheme)),
  )
}

pub fn icon_decoder() -> Decoder(Icon) {
  use mime_type <- decode.optional_field(
    "mimeType",
    option.None,
    decode.optional(media_type_decoder()) |> decode.map(option.Some),
  )
  use sizes <- decode.optional_field(
    "sizes",
    option.None,
    decode.optional(decode.list(of: decode.string)) |> decode.map(option.Some),
  )
  use src <- decode.field("src", decode.string)
  use theme <- decode.optional_field(
    "theme",
    option.None,
    decode.optional(icon_theme_decoder()) |> decode.map(option.Some),
  )
  decode.success(Icon(mime_type:, sizes:, src:, theme:))
}

pub fn icon_to_json(value: Icon) -> Json {
  let fields = [
    #("src", json.string(value.src)),
  ]
  let fields = case value.mime_type {
    option.Some(inner) -> [
      #(
        "mimeType",
        json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.sizes {
    option.Some(inner) -> [
      #(
        "sizes",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { json.string(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.theme {
    option.Some(inner) -> [
      #(
        "theme",
        json.nullable(inner, of: fn(inner) { icon_theme_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type IconTheme {
  IconThemeVariantLight
  IconThemeVariantDark
  IconThemeVariantUnknown(String)
}

pub fn icon_theme_decoder() -> Decoder(IconTheme) {
  decode.one_of(
    string_literal_decoder("light")
      |> decode.map(fn(_) { IconThemeVariantLight }),
    or: [
      string_literal_decoder("dark")
        |> decode.map(fn(_) { IconThemeVariantDark }),
      decode.string |> decode.map(IconThemeVariantUnknown),
    ],
  )
}

pub fn icon_theme_to_json(value: IconTheme) -> Json {
  case value {
    IconThemeVariantLight -> json.string("light")
    IconThemeVariantDark -> json.string("dark")
    IconThemeVariantUnknown(inner) -> json.string(inner)
  }
}

pub type IdleStateUpdate {
  IdleStateUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    stop_reason: option.Option(option.Option(StopReason)),
  )
}

pub fn idle_state_update_decoder() -> Decoder(IdleStateUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use stop_reason <- decode.optional_field(
    "stopReason",
    option.None,
    decode.optional(stop_reason_decoder()) |> decode.map(option.Some),
  )
  decode.success(IdleStateUpdate(meta:, stop_reason:))
}

pub fn idle_state_update_to_json(value: IdleStateUpdate) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.stop_reason {
    option.Some(inner) -> [
      #(
        "stopReason",
        json.nullable(inner, of: fn(inner) { stop_reason_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ImageContent {
  ImageContent(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    data: String,
    mime_type: MediaType,
    uri: option.Option(option.Option(String)),
  )
}

pub fn image_content_decoder() -> Decoder(ImageContent) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use annotations <- decode.optional_field(
    "annotations",
    option.None,
    decode.optional(annotations_decoder()) |> decode.map(option.Some),
  )
  use data <- decode.field("data", decode.string)
  use mime_type <- decode.field("mimeType", media_type_decoder())
  use uri <- decode.optional_field(
    "uri",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(ImageContent(meta:, annotations:, data:, mime_type:, uri:))
}

pub fn image_content_to_json(value: ImageContent) -> Json {
  let fields = [
    #("data", json.string(value.data)),
    #("mimeType", media_type_to_json(value.mime_type)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.annotations {
    option.Some(inner) -> [
      #(
        "annotations",
        json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.uri {
    option.Some(inner) -> [
      #("uri", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Implementation {
  Implementation(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    name: String,
    title: option.Option(option.Option(String)),
    version: String,
  )
}

pub fn implementation_decoder() -> Decoder(Implementation) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use version <- decode.field("version", decode.string)
  decode.success(Implementation(meta:, name:, title:, version:))
}

pub fn implementation_to_json(value: Implementation) -> Json {
  let fields = [
    #("name", json.string(value.name)),
    #("version", json.string(value.version)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type InitializeRequest {
  InitializeRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    capabilities: option.Option(ClientCapabilities),
    info: Implementation,
    protocol_version: ProtocolVersion,
  )
}

pub fn initialize_request_decoder() -> Decoder(InitializeRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use capabilities <- decode.optional_field(
    "capabilities",
    option.None,
    client_capabilities_decoder() |> decode.map(option.Some),
  )
  use info <- decode.field("info", implementation_decoder())
  use protocol_version <- decode.field(
    "protocolVersion",
    protocol_version_decoder(),
  )
  decode.success(InitializeRequest(
    meta:,
    capabilities:,
    info:,
    protocol_version:,
  ))
}

pub fn initialize_request_to_json(value: InitializeRequest) -> Json {
  let fields = [
    #("info", implementation_to_json(value.info)),
    #("protocolVersion", protocol_version_to_json(value.protocol_version)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.capabilities {
    option.Some(inner) -> [
      #("capabilities", client_capabilities_to_json(inner)),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type InitializeResponse {
  InitializeResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    auth_methods: option.Option(List(AuthMethod)),
    capabilities: option.Option(AgentCapabilities),
    info: Implementation,
    protocol_version: ProtocolVersion,
  )
}

pub fn initialize_response_decoder() -> Decoder(InitializeResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use auth_methods <- decode.optional_field(
    "authMethods",
    option.None,
    decode.list(of: auth_method_decoder()) |> decode.map(option.Some),
  )
  use capabilities <- decode.optional_field(
    "capabilities",
    option.None,
    agent_capabilities_decoder() |> decode.map(option.Some),
  )
  use info <- decode.field("info", implementation_decoder())
  use protocol_version <- decode.field(
    "protocolVersion",
    protocol_version_decoder(),
  )
  decode.success(InitializeResponse(
    meta:,
    auth_methods:,
    capabilities:,
    info:,
    protocol_version:,
  ))
}

pub fn initialize_response_to_json(value: InitializeResponse) -> Json {
  let fields = [
    #("info", implementation_to_json(value.info)),
    #("protocolVersion", protocol_version_to_json(value.protocol_version)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.auth_methods {
    option.Some(inner) -> [
      #(
        "authMethods",
        json.array(inner, of: fn(inner) { auth_method_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.capabilities {
    option.Some(inner) -> [
      #("capabilities", agent_capabilities_to_json(inner)),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type IntegerPropertySchema {
  IntegerPropertySchema(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(Int)),
    description: option.Option(option.Option(String)),
    maximum: option.Option(option.Option(Int)),
    minimum: option.Option(option.Option(Int)),
    title: option.Option(option.Option(String)),
  )
}

pub fn integer_property_schema_decoder() -> Decoder(IntegerPropertySchema) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use default <- decode.optional_field(
    "default",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use maximum <- decode.optional_field(
    "maximum",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use minimum <- decode.optional_field(
    "minimum",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(IntegerPropertySchema(
    meta:,
    default:,
    description:,
    maximum:,
    minimum:,
    title:,
  ))
}

pub fn integer_property_schema_to_json(value: IntegerPropertySchema) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.default {
    option.Some(inner) -> [
      #("default", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.maximum {
    option.Some(inner) -> [
      #("maximum", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.minimum {
    option.Some(inner) -> [
      #("minimum", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ListSessionsRequest {
  ListSessionsRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    cursor: option.Option(option.Option(SessionListCursor)),
    cwd: option.Option(option.Option(AbsolutePath)),
  )
}

pub fn list_sessions_request_decoder() -> Decoder(ListSessionsRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use cursor <- decode.optional_field(
    "cursor",
    option.None,
    decode.optional(session_list_cursor_decoder()) |> decode.map(option.Some),
  )
  use cwd <- decode.optional_field(
    "cwd",
    option.None,
    decode.optional(absolute_path_decoder()) |> decode.map(option.Some),
  )
  decode.success(ListSessionsRequest(meta:, cursor:, cwd:))
}

pub fn list_sessions_request_to_json(value: ListSessionsRequest) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.cursor {
    option.Some(inner) -> [
      #(
        "cursor",
        json.nullable(inner, of: fn(inner) {
          session_list_cursor_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.cwd {
    option.Some(inner) -> [
      #(
        "cwd",
        json.nullable(inner, of: fn(inner) { absolute_path_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ListSessionsResponse {
  ListSessionsResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    next_cursor: option.Option(option.Option(SessionListCursor)),
    sessions: List(SessionInfo),
  )
}

pub fn list_sessions_response_decoder() -> Decoder(ListSessionsResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use next_cursor <- decode.optional_field(
    "nextCursor",
    option.None,
    decode.optional(session_list_cursor_decoder()) |> decode.map(option.Some),
  )
  use sessions <- decode.field(
    "sessions",
    decode.list(of: session_info_decoder()),
  )
  decode.success(ListSessionsResponse(meta:, next_cursor:, sessions:))
}

pub fn list_sessions_response_to_json(value: ListSessionsResponse) -> Json {
  let fields = [
    #(
      "sessions",
      json.array(value.sessions, of: fn(inner) { session_info_to_json(inner) }),
    ),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.next_cursor {
    option.Some(inner) -> [
      #(
        "nextCursor",
        json.nullable(inner, of: fn(inner) {
          session_list_cursor_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type LoginAuthRequest {
  LoginAuthRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    method_id: AuthMethodId,
  )
}

pub fn login_auth_request_decoder() -> Decoder(LoginAuthRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use method_id <- decode.field("methodId", auth_method_id_decoder())
  decode.success(LoginAuthRequest(meta:, method_id:))
}

pub fn login_auth_request_to_json(value: LoginAuthRequest) -> Json {
  let fields = [
    #("methodId", auth_method_id_to_json(value.method_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type LoginAuthResponse {
  LoginAuthResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn login_auth_response_decoder() -> Decoder(LoginAuthResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(LoginAuthResponse(meta:))
}

pub fn login_auth_response_to_json(value: LoginAuthResponse) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type LogoutAuthRequest {
  LogoutAuthRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn logout_auth_request_decoder() -> Decoder(LogoutAuthRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(LogoutAuthRequest(meta:))
}

pub fn logout_auth_request_to_json(value: LogoutAuthRequest) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type LogoutAuthResponse {
  LogoutAuthResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn logout_auth_response_decoder() -> Decoder(LogoutAuthResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(LogoutAuthResponse(meta:))
}

pub fn logout_auth_response_to_json(value: LogoutAuthResponse) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type McpCapabilities {
  McpCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    http: option.Option(option.Option(McpHttpCapabilities)),
    stdio: option.Option(option.Option(McpStdioCapabilities)),
  )
}

pub fn mcp_capabilities_decoder() -> Decoder(McpCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use http <- decode.optional_field(
    "http",
    option.None,
    decode.optional(mcp_http_capabilities_decoder()) |> decode.map(option.Some),
  )
  use stdio <- decode.optional_field(
    "stdio",
    option.None,
    decode.optional(mcp_stdio_capabilities_decoder()) |> decode.map(option.Some),
  )
  decode.success(McpCapabilities(meta:, http:, stdio:))
}

pub fn mcp_capabilities_to_json(value: McpCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.http {
    option.Some(inner) -> [
      #(
        "http",
        json.nullable(inner, of: fn(inner) {
          mcp_http_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.stdio {
    option.Some(inner) -> [
      #(
        "stdio",
        json.nullable(inner, of: fn(inner) {
          mcp_stdio_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type McpHttpCapabilities {
  McpHttpCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn mcp_http_capabilities_decoder() -> Decoder(McpHttpCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(McpHttpCapabilities(meta:))
}

pub fn mcp_http_capabilities_to_json(value: McpHttpCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type McpServer {
  McpServerVariantHttp(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    headers: option.Option(List(HttpHeader)),
    name: String,
    url: String,
  )
  McpServerVariantStdio(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    args: option.Option(List(String)),
    command: AbsolutePath,
    env: option.Option(List(EnvVariable)),
    name: String,
  )
  McpServerVariantOther(json_value.JsonValue)
}

pub fn mcp_server_decoder() -> Decoder(McpServer) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "http" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use headers <- decode.optional_field(
        "headers",
        option.None,
        decode.list(of: http_header_decoder()) |> decode.map(option.Some),
      )
      use name <- decode.field("name", decode.string)
      use url <- decode.field("url", decode.string)
      decode.success(McpServerVariantHttp(meta:, headers:, name:, url:))
    }
    "stdio" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use args <- decode.optional_field(
        "args",
        option.None,
        decode.list(of: decode.string) |> decode.map(option.Some),
      )
      use command <- decode.field("command", absolute_path_decoder())
      use env <- decode.optional_field(
        "env",
        option.None,
        decode.list(of: env_variable_decoder()) |> decode.map(option.Some),
      )
      use name <- decode.field("name", decode.string)
      decode.success(McpServerVariantStdio(meta:, args:, command:, env:, name:))
    }
    _ -> json_value.decoder() |> decode.map(McpServerVariantOther)
  }
}

pub fn mcp_server_to_json(value: McpServer) -> Json {
  case value {
    McpServerVariantHttp(meta:, headers:, name:, url:) -> {
      let fields = [
        #("type", json.string("http")),
        #("name", json.string(name)),
        #("url", json.string(url)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case headers {
        option.Some(inner) -> [
          #(
            "headers",
            json.array(inner, of: fn(inner) { http_header_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    McpServerVariantStdio(meta:, args:, command:, env:, name:) -> {
      let fields = [
        #("type", json.string("stdio")),
        #("command", absolute_path_to_json(command)),
        #("name", json.string(name)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case args {
        option.Some(inner) -> [
          #("args", json.array(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case env {
        option.Some(inner) -> [
          #(
            "env",
            json.array(inner, of: fn(inner) { env_variable_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    McpServerVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type McpServerHttp {
  McpServerHttp(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    headers: option.Option(List(HttpHeader)),
    name: String,
    url: String,
  )
}

pub fn mcp_server_http_decoder() -> Decoder(McpServerHttp) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use headers <- decode.optional_field(
    "headers",
    option.None,
    decode.list(of: http_header_decoder()) |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  use url <- decode.field("url", decode.string)
  decode.success(McpServerHttp(meta:, headers:, name:, url:))
}

pub fn mcp_server_http_to_json(value: McpServerHttp) -> Json {
  let fields = [
    #("name", json.string(value.name)),
    #("url", json.string(value.url)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.headers {
    option.Some(inner) -> [
      #(
        "headers",
        json.array(inner, of: fn(inner) { http_header_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type McpServerStdio {
  McpServerStdio(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    args: option.Option(List(String)),
    command: AbsolutePath,
    env: option.Option(List(EnvVariable)),
    name: String,
  )
}

pub fn mcp_server_stdio_decoder() -> Decoder(McpServerStdio) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use args <- decode.optional_field(
    "args",
    option.None,
    decode.list(of: decode.string) |> decode.map(option.Some),
  )
  use command <- decode.field("command", absolute_path_decoder())
  use env <- decode.optional_field(
    "env",
    option.None,
    decode.list(of: env_variable_decoder()) |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  decode.success(McpServerStdio(meta:, args:, command:, env:, name:))
}

pub fn mcp_server_stdio_to_json(value: McpServerStdio) -> Json {
  let fields = [
    #("command", absolute_path_to_json(value.command)),
    #("name", json.string(value.name)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.args {
    option.Some(inner) -> [
      #("args", json.array(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.env {
    option.Some(inner) -> [
      #("env", json.array(inner, of: fn(inner) { env_variable_to_json(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type McpStdioCapabilities {
  McpStdioCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn mcp_stdio_capabilities_decoder() -> Decoder(McpStdioCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(McpStdioCapabilities(meta:))
}

pub fn mcp_stdio_capabilities_to_json(value: McpStdioCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type MediaType =
  String

pub fn media_type_decoder() -> Decoder(MediaType) {
  decode.string
}

pub fn media_type_to_json(value: MediaType) -> Json {
  json.string(value)
}

pub type MessageId =
  String

pub fn message_id_decoder() -> Decoder(MessageId) {
  decode.string
}

pub fn message_id_to_json(value: MessageId) -> Json {
  json.string(value)
}

pub type MultiSelectItems {
  MultiSelectItemsVariantStringMultiSelectItems(StringMultiSelectItems)
  MultiSelectItemsVariantTitled(TitledMultiSelectItems)
  MultiSelectItemsVariantOther(json_value.JsonValue)
}

pub fn multi_select_items_decoder() -> Decoder(MultiSelectItems) {
  decode.one_of(
    string_multi_select_items_decoder()
      |> decode.map(MultiSelectItemsVariantStringMultiSelectItems),
    or: [
      titled_multi_select_items_decoder()
        |> decode.map(MultiSelectItemsVariantTitled),
      json_value.decoder() |> decode.map(MultiSelectItemsVariantOther),
    ],
  )
}

pub fn multi_select_items_to_json(value: MultiSelectItems) -> Json {
  case value {
    MultiSelectItemsVariantStringMultiSelectItems(inner) ->
      string_multi_select_items_to_json(inner)
    MultiSelectItemsVariantTitled(inner) ->
      titled_multi_select_items_to_json(inner)
    MultiSelectItemsVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type MultiSelectPropertySchema {
  MultiSelectPropertySchema(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(List(String))),
    description: option.Option(option.Option(String)),
    items: MultiSelectItems,
    max_items: option.Option(option.Option(Int)),
    min_items: option.Option(option.Option(Int)),
    title: option.Option(option.Option(String)),
  )
}

pub fn multi_select_property_schema_decoder() -> Decoder(
  MultiSelectPropertySchema,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use default <- decode.optional_field(
    "default",
    option.None,
    decode.optional(decode.list(of: decode.string)) |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use items <- decode.field("items", multi_select_items_decoder())
  use max_items <- decode.optional_field(
    "maxItems",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use min_items <- decode.optional_field(
    "minItems",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(MultiSelectPropertySchema(
    meta:,
    default:,
    description:,
    items:,
    max_items:,
    min_items:,
    title:,
  ))
}

pub fn multi_select_property_schema_to_json(
  value: MultiSelectPropertySchema,
) -> Json {
  let fields = [
    #("items", multi_select_items_to_json(value.items)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.default {
    option.Some(inner) -> [
      #(
        "default",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { json.string(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.max_items {
    option.Some(inner) -> [
      #("maxItems", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.min_items {
    option.Some(inner) -> [
      #("minItems", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type NewSessionRequest {
  NewSessionRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    additional_directories: option.Option(List(AbsolutePath)),
    cwd: AbsolutePath,
    mcp_servers: option.Option(List(McpServer)),
  )
}

pub fn new_session_request_decoder() -> Decoder(NewSessionRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use additional_directories <- decode.optional_field(
    "additionalDirectories",
    option.None,
    decode.list(of: absolute_path_decoder()) |> decode.map(option.Some),
  )
  use cwd <- decode.field("cwd", absolute_path_decoder())
  use mcp_servers <- decode.optional_field(
    "mcpServers",
    option.None,
    decode.list(of: mcp_server_decoder()) |> decode.map(option.Some),
  )
  decode.success(NewSessionRequest(
    meta:,
    additional_directories:,
    cwd:,
    mcp_servers:,
  ))
}

pub fn new_session_request_to_json(value: NewSessionRequest) -> Json {
  let fields = [
    #("cwd", absolute_path_to_json(value.cwd)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.additional_directories {
    option.Some(inner) -> [
      #(
        "additionalDirectories",
        json.array(inner, of: fn(inner) { absolute_path_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.mcp_servers {
    option.Some(inner) -> [
      #(
        "mcpServers",
        json.array(inner, of: fn(inner) { mcp_server_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type NewSessionResponse {
  NewSessionResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_options: option.Option(List(SessionConfigOption)),
    session_id: SessionId,
  )
}

pub fn new_session_response_decoder() -> Decoder(NewSessionResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use config_options <- decode.optional_field(
    "configOptions",
    option.None,
    decode.list(of: session_config_option_decoder()) |> decode.map(option.Some),
  )
  use session_id <- decode.field("sessionId", session_id_decoder())
  decode.success(NewSessionResponse(meta:, config_options:, session_id:))
}

pub fn new_session_response_to_json(value: NewSessionResponse) -> Json {
  let fields = [
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.config_options {
    option.Some(inner) -> [
      #(
        "configOptions",
        json.array(inner, of: fn(inner) { session_config_option_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type NumberPropertySchema {
  NumberPropertySchema(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(Float)),
    description: option.Option(option.Option(String)),
    maximum: option.Option(option.Option(Float)),
    minimum: option.Option(option.Option(Float)),
    title: option.Option(option.Option(String)),
  )
}

pub fn number_property_schema_decoder() -> Decoder(NumberPropertySchema) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use default <- decode.optional_field(
    "default",
    option.None,
    decode.optional(json_value.number_decoder()) |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use maximum <- decode.optional_field(
    "maximum",
    option.None,
    decode.optional(json_value.number_decoder()) |> decode.map(option.Some),
  )
  use minimum <- decode.optional_field(
    "minimum",
    option.None,
    decode.optional(json_value.number_decoder()) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(NumberPropertySchema(
    meta:,
    default:,
    description:,
    maximum:,
    minimum:,
    title:,
  ))
}

pub fn number_property_schema_to_json(value: NumberPropertySchema) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.default {
    option.Some(inner) -> [
      #("default", json.nullable(inner, of: fn(inner) { json.float(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.maximum {
    option.Some(inner) -> [
      #("maximum", json.nullable(inner, of: fn(inner) { json.float(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.minimum {
    option.Some(inner) -> [
      #("minimum", json.nullable(inner, of: fn(inner) { json.float(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PermissionOption {
  PermissionOption(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    kind: PermissionOptionKind,
    name: String,
    option_id: PermissionOptionId,
  )
}

pub fn permission_option_decoder() -> Decoder(PermissionOption) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use kind <- decode.field("kind", permission_option_kind_decoder())
  use name <- decode.field("name", decode.string)
  use option_id <- decode.field("optionId", permission_option_id_decoder())
  decode.success(PermissionOption(meta:, kind:, name:, option_id:))
}

pub fn permission_option_to_json(value: PermissionOption) -> Json {
  let fields = [
    #("kind", permission_option_kind_to_json(value.kind)),
    #("name", json.string(value.name)),
    #("optionId", permission_option_id_to_json(value.option_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PermissionOptionId =
  String

pub fn permission_option_id_decoder() -> Decoder(PermissionOptionId) {
  decode.string
}

pub fn permission_option_id_to_json(value: PermissionOptionId) -> Json {
  json.string(value)
}

pub type PermissionOptionKind {
  PermissionOptionKindVariantAllowOnce
  PermissionOptionKindVariantAllowAlways
  PermissionOptionKindVariantRejectOnce
  PermissionOptionKindVariantRejectAlways
  PermissionOptionKindVariantUnknown(String)
}

pub fn permission_option_kind_decoder() -> Decoder(PermissionOptionKind) {
  decode.one_of(
    string_literal_decoder("allow_once")
      |> decode.map(fn(_) { PermissionOptionKindVariantAllowOnce }),
    or: [
      string_literal_decoder("allow_always")
        |> decode.map(fn(_) { PermissionOptionKindVariantAllowAlways }),
      string_literal_decoder("reject_once")
        |> decode.map(fn(_) { PermissionOptionKindVariantRejectOnce }),
      string_literal_decoder("reject_always")
        |> decode.map(fn(_) { PermissionOptionKindVariantRejectAlways }),
      decode.string |> decode.map(PermissionOptionKindVariantUnknown),
    ],
  )
}

pub fn permission_option_kind_to_json(value: PermissionOptionKind) -> Json {
  case value {
    PermissionOptionKindVariantAllowOnce -> json.string("allow_once")
    PermissionOptionKindVariantAllowAlways -> json.string("allow_always")
    PermissionOptionKindVariantRejectOnce -> json.string("reject_once")
    PermissionOptionKindVariantRejectAlways -> json.string("reject_always")
    PermissionOptionKindVariantUnknown(inner) -> json.string(inner)
  }
}

pub type PlanEntry {
  PlanEntry(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: String,
    priority: PlanEntryPriority,
    status: PlanEntryStatus,
  )
}

pub fn plan_entry_decoder() -> Decoder(PlanEntry) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.field("content", decode.string)
  use priority <- decode.field("priority", plan_entry_priority_decoder())
  use status <- decode.field("status", plan_entry_status_decoder())
  decode.success(PlanEntry(meta:, content:, priority:, status:))
}

pub fn plan_entry_to_json(value: PlanEntry) -> Json {
  let fields = [
    #("content", json.string(value.content)),
    #("priority", plan_entry_priority_to_json(value.priority)),
    #("status", plan_entry_status_to_json(value.status)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PlanEntryPriority {
  PlanEntryPriorityVariantHigh
  PlanEntryPriorityVariantMedium
  PlanEntryPriorityVariantLow
  PlanEntryPriorityVariantUnknown(String)
}

pub fn plan_entry_priority_decoder() -> Decoder(PlanEntryPriority) {
  decode.one_of(
    string_literal_decoder("high")
      |> decode.map(fn(_) { PlanEntryPriorityVariantHigh }),
    or: [
      string_literal_decoder("medium")
        |> decode.map(fn(_) { PlanEntryPriorityVariantMedium }),
      string_literal_decoder("low")
        |> decode.map(fn(_) { PlanEntryPriorityVariantLow }),
      decode.string |> decode.map(PlanEntryPriorityVariantUnknown),
    ],
  )
}

pub fn plan_entry_priority_to_json(value: PlanEntryPriority) -> Json {
  case value {
    PlanEntryPriorityVariantHigh -> json.string("high")
    PlanEntryPriorityVariantMedium -> json.string("medium")
    PlanEntryPriorityVariantLow -> json.string("low")
    PlanEntryPriorityVariantUnknown(inner) -> json.string(inner)
  }
}

pub type PlanEntryStatus {
  PlanEntryStatusVariantPending
  PlanEntryStatusVariantInProgress
  PlanEntryStatusVariantCompleted
  PlanEntryStatusVariantCancelled
  PlanEntryStatusVariantUnknown(String)
}

pub fn plan_entry_status_decoder() -> Decoder(PlanEntryStatus) {
  decode.one_of(
    string_literal_decoder("pending")
      |> decode.map(fn(_) { PlanEntryStatusVariantPending }),
    or: [
      string_literal_decoder("in_progress")
        |> decode.map(fn(_) { PlanEntryStatusVariantInProgress }),
      string_literal_decoder("completed")
        |> decode.map(fn(_) { PlanEntryStatusVariantCompleted }),
      string_literal_decoder("cancelled")
        |> decode.map(fn(_) { PlanEntryStatusVariantCancelled }),
      decode.string |> decode.map(PlanEntryStatusVariantUnknown),
    ],
  )
}

pub fn plan_entry_status_to_json(value: PlanEntryStatus) -> Json {
  case value {
    PlanEntryStatusVariantPending -> json.string("pending")
    PlanEntryStatusVariantInProgress -> json.string("in_progress")
    PlanEntryStatusVariantCompleted -> json.string("completed")
    PlanEntryStatusVariantCancelled -> json.string("cancelled")
    PlanEntryStatusVariantUnknown(inner) -> json.string(inner)
  }
}

pub type PlanId =
  String

pub fn plan_id_decoder() -> Decoder(PlanId) {
  decode.string
}

pub fn plan_id_to_json(value: PlanId) -> Json {
  json.string(value)
}

pub type PlanItems {
  PlanItems(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    entries: List(PlanEntry),
    plan_id: PlanId,
  )
}

pub fn plan_items_decoder() -> Decoder(PlanItems) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use entries <- decode.field("entries", decode.list(of: plan_entry_decoder()))
  use plan_id <- decode.field("planId", plan_id_decoder())
  decode.success(PlanItems(meta:, entries:, plan_id:))
}

pub fn plan_items_to_json(value: PlanItems) -> Json {
  let fields = [
    #(
      "entries",
      json.array(value.entries, of: fn(inner) { plan_entry_to_json(inner) }),
    ),
    #("planId", plan_id_to_json(value.plan_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PlanUpdate {
  PlanUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    plan: PlanUpdateContent,
  )
}

pub fn plan_update_decoder() -> Decoder(PlanUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use plan <- decode.field("plan", plan_update_content_decoder())
  decode.success(PlanUpdate(meta:, plan:))
}

pub fn plan_update_to_json(value: PlanUpdate) -> Json {
  let fields = [
    #("plan", plan_update_content_to_json(value.plan)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PlanUpdateContent {
  PlanUpdateContentVariantPlanItems(PlanItems)
  PlanUpdateContentVariantOther(json_value.JsonValue)
}

pub fn plan_update_content_decoder() -> Decoder(PlanUpdateContent) {
  decode.one_of(
    plan_items_decoder() |> decode.map(PlanUpdateContentVariantPlanItems),
    or: [
      json_value.decoder() |> decode.map(PlanUpdateContentVariantOther),
    ],
  )
}

pub fn plan_update_content_to_json(value: PlanUpdateContent) -> Json {
  case value {
    PlanUpdateContentVariantPlanItems(inner) -> plan_items_to_json(inner)
    PlanUpdateContentVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type PromptAudioCapabilities {
  PromptAudioCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn prompt_audio_capabilities_decoder() -> Decoder(PromptAudioCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(PromptAudioCapabilities(meta:))
}

pub fn prompt_audio_capabilities_to_json(
  value: PromptAudioCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PromptCapabilities {
  PromptCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    audio: option.Option(option.Option(PromptAudioCapabilities)),
    embedded_context: option.Option(
      option.Option(PromptEmbeddedContextCapabilities),
    ),
    image: option.Option(option.Option(PromptImageCapabilities)),
  )
}

pub fn prompt_capabilities_decoder() -> Decoder(PromptCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use audio <- decode.optional_field(
    "audio",
    option.None,
    decode.optional(prompt_audio_capabilities_decoder())
      |> decode.map(option.Some),
  )
  use embedded_context <- decode.optional_field(
    "embeddedContext",
    option.None,
    decode.optional(prompt_embedded_context_capabilities_decoder())
      |> decode.map(option.Some),
  )
  use image <- decode.optional_field(
    "image",
    option.None,
    decode.optional(prompt_image_capabilities_decoder())
      |> decode.map(option.Some),
  )
  decode.success(PromptCapabilities(meta:, audio:, embedded_context:, image:))
}

pub fn prompt_capabilities_to_json(value: PromptCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.audio {
    option.Some(inner) -> [
      #(
        "audio",
        json.nullable(inner, of: fn(inner) {
          prompt_audio_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.embedded_context {
    option.Some(inner) -> [
      #(
        "embeddedContext",
        json.nullable(inner, of: fn(inner) {
          prompt_embedded_context_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.image {
    option.Some(inner) -> [
      #(
        "image",
        json.nullable(inner, of: fn(inner) {
          prompt_image_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PromptEmbeddedContextCapabilities {
  PromptEmbeddedContextCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn prompt_embedded_context_capabilities_decoder() -> Decoder(
  PromptEmbeddedContextCapabilities,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(PromptEmbeddedContextCapabilities(meta:))
}

pub fn prompt_embedded_context_capabilities_to_json(
  value: PromptEmbeddedContextCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PromptImageCapabilities {
  PromptImageCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn prompt_image_capabilities_decoder() -> Decoder(PromptImageCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(PromptImageCapabilities(meta:))
}

pub fn prompt_image_capabilities_to_json(
  value: PromptImageCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PromptRequest {
  PromptRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    prompt: List(ContentBlock),
    session_id: SessionId,
  )
}

pub fn prompt_request_decoder() -> Decoder(PromptRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use prompt <- decode.field("prompt", decode.list(of: content_block_decoder()))
  use session_id <- decode.field("sessionId", session_id_decoder())
  decode.success(PromptRequest(meta:, prompt:, session_id:))
}

pub fn prompt_request_to_json(value: PromptRequest) -> Json {
  let fields = [
    #(
      "prompt",
      json.array(value.prompt, of: fn(inner) { content_block_to_json(inner) }),
    ),
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type PromptResponse {
  PromptResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn prompt_response_decoder() -> Decoder(PromptResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(PromptResponse(meta:))
}

pub fn prompt_response_to_json(value: PromptResponse) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ProtocolLevelNotification {
  ProtocolLevelNotification(
    method: String,
    params: option.Option(option.Option(ProtocolLevelNotificationParams)),
  )
}

pub fn protocol_level_notification_decoder() -> Decoder(
  ProtocolLevelNotification,
) {
  use method <- decode.field("method", decode.string)
  use params <- decode.optional_field(
    "params",
    option.None,
    decode.optional(protocol_level_notification_params_decoder())
      |> decode.map(option.Some),
  )
  decode.success(ProtocolLevelNotification(method:, params:))
}

pub fn protocol_level_notification_to_json(
  value: ProtocolLevelNotification,
) -> Json {
  let fields = [
    #("method", json.string(value.method)),
  ]
  let fields = case value.params {
    option.Some(inner) -> [
      #(
        "params",
        json.nullable(inner, of: fn(inner) {
          protocol_level_notification_params_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ProtocolLevelNotificationParams {
  ProtocolLevelNotificationParamsVariantCancelRequestNotification(
    CancelRequestNotification,
  )
}

pub fn protocol_level_notification_params_decoder() -> Decoder(
  ProtocolLevelNotificationParams,
) {
  decode.one_of(
    cancel_request_notification_decoder()
      |> decode.map(
        ProtocolLevelNotificationParamsVariantCancelRequestNotification,
      ),
    or: [],
  )
}

pub fn protocol_level_notification_params_to_json(
  value: ProtocolLevelNotificationParams,
) -> Json {
  case value {
    ProtocolLevelNotificationParamsVariantCancelRequestNotification(inner) ->
      cancel_request_notification_to_json(inner)
  }
}

pub type ProtocolVersion =
  Int

pub fn protocol_version_decoder() -> Decoder(ProtocolVersion) {
  decode.int
}

pub fn protocol_version_to_json(value: ProtocolVersion) -> Json {
  json.int(value)
}

pub type ReplayFrom {
  ReplayFromVariantReplayFromStart(ReplayFromStart)
  ReplayFromVariantOther(json_value.JsonValue)
}

pub fn replay_from_decoder() -> Decoder(ReplayFrom) {
  decode.one_of(
    replay_from_start_decoder() |> decode.map(ReplayFromVariantReplayFromStart),
    or: [
      json_value.decoder() |> decode.map(ReplayFromVariantOther),
    ],
  )
}

pub fn replay_from_to_json(value: ReplayFrom) -> Json {
  case value {
    ReplayFromVariantReplayFromStart(inner) -> replay_from_start_to_json(inner)
    ReplayFromVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type ReplayFromStart {
  ReplayFromStart(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn replay_from_start_decoder() -> Decoder(ReplayFromStart) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(ReplayFromStart(meta:))
}

pub fn replay_from_start_to_json(value: ReplayFromStart) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type RequestId {
  RequestIdVariantNull(Nil)
  RequestIdVariantNumber(Int)
  RequestIdVariantStr(String)
}

pub fn request_id_decoder() -> Decoder(RequestId) {
  decode.one_of(
    json_value.null_decoder() |> decode.map(RequestIdVariantNull),
    or: [
      decode.int |> decode.map(RequestIdVariantNumber),
      decode.string |> decode.map(RequestIdVariantStr),
    ],
  )
}

pub fn request_id_to_json(value: RequestId) -> Json {
  case value {
    RequestIdVariantNull(_inner) -> json.null()
    RequestIdVariantNumber(inner) -> json.int(inner)
    RequestIdVariantStr(inner) -> json.string(inner)
  }
}

pub type RequestPermissionOutcome {
  RequestPermissionOutcomeVariantCancelled
  RequestPermissionOutcomeVariantSelected(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    option_id: PermissionOptionId,
  )
  RequestPermissionOutcomeVariantOther(json_value.JsonValue)
}

pub fn request_permission_outcome_decoder() -> Decoder(RequestPermissionOutcome) {
  use discriminator <- decode.field("outcome", decode.string)
  case discriminator {
    "cancelled" -> {
      decode.success(RequestPermissionOutcomeVariantCancelled)
    }
    "selected" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use option_id <- decode.field("optionId", permission_option_id_decoder())
      decode.success(RequestPermissionOutcomeVariantSelected(meta:, option_id:))
    }
    _ ->
      json_value.decoder() |> decode.map(RequestPermissionOutcomeVariantOther)
  }
}

pub fn request_permission_outcome_to_json(
  value: RequestPermissionOutcome,
) -> Json {
  case value {
    RequestPermissionOutcomeVariantCancelled ->
      json.object([#("outcome", json.string("cancelled"))])
    RequestPermissionOutcomeVariantSelected(meta:, option_id:) -> {
      let fields = [
        #("outcome", json.string("selected")),
        #("optionId", permission_option_id_to_json(option_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    RequestPermissionOutcomeVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type RequestPermissionRequest {
  RequestPermissionRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    description: option.Option(option.Option(String)),
    options: List(PermissionOption),
    session_id: SessionId,
    subject: option.Option(option.Option(RequestPermissionSubject)),
    title: String,
  )
}

pub fn request_permission_request_decoder() -> Decoder(RequestPermissionRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use options <- decode.field(
    "options",
    decode.list(of: permission_option_decoder())
      |> decode.then(fn(items) {
        case items {
          [] -> decode.failure([], expected: "non-empty list")
          [_, ..] -> decode.success(items)
        }
      }),
  )
  use session_id <- decode.field("sessionId", session_id_decoder())
  use subject <- decode.optional_field(
    "subject",
    option.None,
    decode.optional(request_permission_subject_decoder())
      |> decode.map(option.Some),
  )
  use title <- decode.field("title", decode.string)
  decode.success(RequestPermissionRequest(
    meta:,
    description:,
    options:,
    session_id:,
    subject:,
    title:,
  ))
}

pub fn request_permission_request_to_json(
  value: RequestPermissionRequest,
) -> Json {
  let fields = [
    #(
      "options",
      json.array(value.options, of: fn(inner) {
        permission_option_to_json(inner)
      }),
    ),
    #("sessionId", session_id_to_json(value.session_id)),
    #("title", json.string(value.title)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.subject {
    option.Some(inner) -> [
      #(
        "subject",
        json.nullable(inner, of: fn(inner) {
          request_permission_subject_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type RequestPermissionResponse {
  RequestPermissionResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    outcome: RequestPermissionOutcome,
  )
}

pub fn request_permission_response_decoder() -> Decoder(
  RequestPermissionResponse,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use outcome <- decode.field("outcome", request_permission_outcome_decoder())
  decode.success(RequestPermissionResponse(meta:, outcome:))
}

pub fn request_permission_response_to_json(
  value: RequestPermissionResponse,
) -> Json {
  let fields = [
    #("outcome", request_permission_outcome_to_json(value.outcome)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type RequestPermissionSubject {
  RequestPermissionSubjectVariantToolCall(tool_call: ToolCallUpdate)
  RequestPermissionSubjectVariantCommand(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    command: String,
    cwd: AbsolutePath,
    terminal_id: option.Option(option.Option(TerminalId)),
    tool_call_id: option.Option(option.Option(ToolCallId)),
  )
  RequestPermissionSubjectVariantOther(json_value.JsonValue)
}

pub fn request_permission_subject_decoder() -> Decoder(RequestPermissionSubject) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "command" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use command <- decode.field("command", decode.string)
      use cwd <- decode.field("cwd", absolute_path_decoder())
      use terminal_id <- decode.optional_field(
        "terminalId",
        option.None,
        decode.optional(terminal_id_decoder()) |> decode.map(option.Some),
      )
      use tool_call_id <- decode.optional_field(
        "toolCallId",
        option.None,
        decode.optional(tool_call_id_decoder()) |> decode.map(option.Some),
      )
      decode.success(RequestPermissionSubjectVariantCommand(
        meta:,
        command:,
        cwd:,
        terminal_id:,
        tool_call_id:,
      ))
    }
    "tool_call" -> {
      use tool_call <- decode.field("toolCall", tool_call_update_decoder())
      decode.success(RequestPermissionSubjectVariantToolCall(tool_call:))
    }
    _ ->
      json_value.decoder() |> decode.map(RequestPermissionSubjectVariantOther)
  }
}

pub fn request_permission_subject_to_json(
  value: RequestPermissionSubject,
) -> Json {
  case value {
    RequestPermissionSubjectVariantToolCall(tool_call:) -> {
      let fields = [
        #("type", json.string("tool_call")),
        #("toolCall", tool_call_update_to_json(tool_call)),
      ]
      json.object(fields)
    }
    RequestPermissionSubjectVariantCommand(
      meta:,
      command:,
      cwd:,
      terminal_id:,
      tool_call_id:,
    ) -> {
      let fields = [
        #("type", json.string("command")),
        #("command", json.string(command)),
        #("cwd", absolute_path_to_json(cwd)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case terminal_id {
        option.Some(inner) -> [
          #(
            "terminalId",
            json.nullable(inner, of: fn(inner) { terminal_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case tool_call_id {
        option.Some(inner) -> [
          #(
            "toolCallId",
            json.nullable(inner, of: fn(inner) { tool_call_id_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    RequestPermissionSubjectVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type RequiresActionStateUpdate {
  RequiresActionStateUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn requires_action_state_update_decoder() -> Decoder(
  RequiresActionStateUpdate,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(RequiresActionStateUpdate(meta:))
}

pub fn requires_action_state_update_to_json(
  value: RequiresActionStateUpdate,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ResourceLink {
  ResourceLink(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    description: option.Option(option.Option(String)),
    icons: option.Option(option.Option(List(Icon))),
    mime_type: option.Option(option.Option(MediaType)),
    name: String,
    size: option.Option(option.Option(Int)),
    title: option.Option(option.Option(String)),
    uri: String,
  )
}

pub fn resource_link_decoder() -> Decoder(ResourceLink) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use annotations <- decode.optional_field(
    "annotations",
    option.None,
    decode.optional(annotations_decoder()) |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use icons <- decode.optional_field(
    "icons",
    option.None,
    decode.optional(decode.list(of: icon_decoder())) |> decode.map(option.Some),
  )
  use mime_type <- decode.optional_field(
    "mimeType",
    option.None,
    decode.optional(media_type_decoder()) |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  use size <- decode.optional_field(
    "size",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use uri <- decode.field("uri", decode.string)
  decode.success(ResourceLink(
    meta:,
    annotations:,
    description:,
    icons:,
    mime_type:,
    name:,
    size:,
    title:,
    uri:,
  ))
}

pub fn resource_link_to_json(value: ResourceLink) -> Json {
  let fields = [
    #("name", json.string(value.name)),
    #("uri", json.string(value.uri)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.annotations {
    option.Some(inner) -> [
      #(
        "annotations",
        json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.icons {
    option.Some(inner) -> [
      #(
        "icons",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { icon_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.mime_type {
    option.Some(inner) -> [
      #(
        "mimeType",
        json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.size {
    option.Some(inner) -> [
      #("size", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ResumeSessionRequest {
  ResumeSessionRequest(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    additional_directories: option.Option(List(AbsolutePath)),
    cwd: AbsolutePath,
    mcp_servers: option.Option(List(McpServer)),
    replay_from: option.Option(option.Option(ReplayFrom)),
    session_id: SessionId,
  )
}

pub fn resume_session_request_decoder() -> Decoder(ResumeSessionRequest) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use additional_directories <- decode.optional_field(
    "additionalDirectories",
    option.None,
    decode.list(of: absolute_path_decoder()) |> decode.map(option.Some),
  )
  use cwd <- decode.field("cwd", absolute_path_decoder())
  use mcp_servers <- decode.optional_field(
    "mcpServers",
    option.None,
    decode.list(of: mcp_server_decoder()) |> decode.map(option.Some),
  )
  use replay_from <- decode.optional_field(
    "replayFrom",
    option.None,
    decode.optional(replay_from_decoder()) |> decode.map(option.Some),
  )
  use session_id <- decode.field("sessionId", session_id_decoder())
  decode.success(ResumeSessionRequest(
    meta:,
    additional_directories:,
    cwd:,
    mcp_servers:,
    replay_from:,
    session_id:,
  ))
}

pub fn resume_session_request_to_json(value: ResumeSessionRequest) -> Json {
  let fields = [
    #("cwd", absolute_path_to_json(value.cwd)),
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.additional_directories {
    option.Some(inner) -> [
      #(
        "additionalDirectories",
        json.array(inner, of: fn(inner) { absolute_path_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.mcp_servers {
    option.Some(inner) -> [
      #(
        "mcpServers",
        json.array(inner, of: fn(inner) { mcp_server_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.replay_from {
    option.Some(inner) -> [
      #(
        "replayFrom",
        json.nullable(inner, of: fn(inner) { replay_from_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ResumeSessionResponse {
  ResumeSessionResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_options: option.Option(List(SessionConfigOption)),
  )
}

pub fn resume_session_response_decoder() -> Decoder(ResumeSessionResponse) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use config_options <- decode.optional_field(
    "configOptions",
    option.None,
    decode.list(of: session_config_option_decoder()) |> decode.map(option.Some),
  )
  decode.success(ResumeSessionResponse(meta:, config_options:))
}

pub fn resume_session_response_to_json(value: ResumeSessionResponse) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.config_options {
    option.Some(inner) -> [
      #(
        "configOptions",
        json.array(inner, of: fn(inner) { session_config_option_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Role {
  RoleVariantAssistant
  RoleVariantUser
  RoleVariantUnknown(String)
}

pub fn role_decoder() -> Decoder(Role) {
  decode.one_of(
    string_literal_decoder("assistant")
      |> decode.map(fn(_) { RoleVariantAssistant }),
    or: [
      string_literal_decoder("user") |> decode.map(fn(_) { RoleVariantUser }),
      decode.string |> decode.map(RoleVariantUnknown),
    ],
  )
}

pub fn role_to_json(value: Role) -> Json {
  case value {
    RoleVariantAssistant -> json.string("assistant")
    RoleVariantUser -> json.string("user")
    RoleVariantUnknown(inner) -> json.string(inner)
  }
}

pub type RunningStateUpdate {
  RunningStateUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn running_state_update_decoder() -> Decoder(RunningStateUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(RunningStateUpdate(meta:))
}

pub fn running_state_update_to_json(value: RunningStateUpdate) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SelectedPermissionOutcome {
  SelectedPermissionOutcome(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    option_id: PermissionOptionId,
  )
}

pub fn selected_permission_outcome_decoder() -> Decoder(
  SelectedPermissionOutcome,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use option_id <- decode.field("optionId", permission_option_id_decoder())
  decode.success(SelectedPermissionOutcome(meta:, option_id:))
}

pub fn selected_permission_outcome_to_json(
  value: SelectedPermissionOutcome,
) -> Json {
  let fields = [
    #("optionId", permission_option_id_to_json(value.option_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionAdditionalDirectoriesCapabilities {
  SessionAdditionalDirectoriesCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn session_additional_directories_capabilities_decoder() -> Decoder(
  SessionAdditionalDirectoriesCapabilities,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(SessionAdditionalDirectoriesCapabilities(meta:))
}

pub fn session_additional_directories_capabilities_to_json(
  value: SessionAdditionalDirectoriesCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionCapabilities {
  SessionCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    additional_directories: option.Option(
      option.Option(SessionAdditionalDirectoriesCapabilities),
    ),
    delete: option.Option(option.Option(SessionDeleteCapabilities)),
    mcp: option.Option(option.Option(McpCapabilities)),
    prompt: option.Option(option.Option(PromptCapabilities)),
  )
}

pub fn session_capabilities_decoder() -> Decoder(SessionCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use additional_directories <- decode.optional_field(
    "additionalDirectories",
    option.None,
    decode.optional(session_additional_directories_capabilities_decoder())
      |> decode.map(option.Some),
  )
  use delete <- decode.optional_field(
    "delete",
    option.None,
    decode.optional(session_delete_capabilities_decoder())
      |> decode.map(option.Some),
  )
  use mcp <- decode.optional_field(
    "mcp",
    option.None,
    decode.optional(mcp_capabilities_decoder()) |> decode.map(option.Some),
  )
  use prompt <- decode.optional_field(
    "prompt",
    option.None,
    decode.optional(prompt_capabilities_decoder()) |> decode.map(option.Some),
  )
  decode.success(SessionCapabilities(
    meta:,
    additional_directories:,
    delete:,
    mcp:,
    prompt:,
  ))
}

pub fn session_capabilities_to_json(value: SessionCapabilities) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.additional_directories {
    option.Some(inner) -> [
      #(
        "additionalDirectories",
        json.nullable(inner, of: fn(inner) {
          session_additional_directories_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.delete {
    option.Some(inner) -> [
      #(
        "delete",
        json.nullable(inner, of: fn(inner) {
          session_delete_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.mcp {
    option.Some(inner) -> [
      #(
        "mcp",
        json.nullable(inner, of: fn(inner) { mcp_capabilities_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.prompt {
    option.Some(inner) -> [
      #(
        "prompt",
        json.nullable(inner, of: fn(inner) {
          prompt_capabilities_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionConfigBoolean {
  SessionConfigBoolean(current_value: Bool)
}

pub fn session_config_boolean_decoder() -> Decoder(SessionConfigBoolean) {
  use current_value <- decode.field("currentValue", decode.bool)
  decode.success(SessionConfigBoolean(current_value:))
}

pub fn session_config_boolean_to_json(value: SessionConfigBoolean) -> Json {
  let fields = [
    #("currentValue", json.bool(value.current_value)),
  ]
  json.object(fields)
}

pub type SessionConfigGroupId =
  String

pub fn session_config_group_id_decoder() -> Decoder(SessionConfigGroupId) {
  decode.string
}

pub fn session_config_group_id_to_json(value: SessionConfigGroupId) -> Json {
  json.string(value)
}

pub type SessionConfigId =
  String

pub fn session_config_id_decoder() -> Decoder(SessionConfigId) {
  decode.string
}

pub fn session_config_id_to_json(value: SessionConfigId) -> Json {
  json.string(value)
}

pub type SessionConfigOption {
  SessionConfigOptionVariantSelect(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    category: option.Option(option.Option(SessionConfigOptionCategory)),
    config_id: SessionConfigId,
    current_value: SessionConfigValueId,
    description: option.Option(option.Option(String)),
    name: String,
    options: SessionConfigSelectOptions,
  )
  SessionConfigOptionVariantBoolean(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    category: option.Option(option.Option(SessionConfigOptionCategory)),
    config_id: SessionConfigId,
    current_value: Bool,
    description: option.Option(option.Option(String)),
    name: String,
  )
  SessionConfigOptionVariantOther(json_value.JsonValue)
}

pub fn session_config_option_decoder() -> Decoder(SessionConfigOption) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "boolean" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use category <- decode.optional_field(
        "category",
        option.None,
        decode.optional(session_config_option_category_decoder())
          |> decode.map(option.Some),
      )
      use config_id <- decode.field("configId", session_config_id_decoder())
      use current_value <- decode.field("currentValue", decode.bool)
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use name <- decode.field("name", decode.string)
      decode.success(SessionConfigOptionVariantBoolean(
        meta:,
        category:,
        config_id:,
        current_value:,
        description:,
        name:,
      ))
    }
    "select" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use category <- decode.optional_field(
        "category",
        option.None,
        decode.optional(session_config_option_category_decoder())
          |> decode.map(option.Some),
      )
      use config_id <- decode.field("configId", session_config_id_decoder())
      use current_value <- decode.field(
        "currentValue",
        session_config_value_id_decoder(),
      )
      use description <- decode.optional_field(
        "description",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use name <- decode.field("name", decode.string)
      use options <- decode.field(
        "options",
        session_config_select_options_decoder(),
      )
      decode.success(SessionConfigOptionVariantSelect(
        meta:,
        category:,
        config_id:,
        current_value:,
        description:,
        name:,
        options:,
      ))
    }
    _ -> json_value.decoder() |> decode.map(SessionConfigOptionVariantOther)
  }
}

pub fn session_config_option_to_json(value: SessionConfigOption) -> Json {
  case value {
    SessionConfigOptionVariantSelect(
      meta:,
      category:,
      config_id:,
      current_value:,
      description:,
      name:,
      options:,
    ) -> {
      let fields = [
        #("type", json.string("select")),
        #("configId", session_config_id_to_json(config_id)),
        #("currentValue", session_config_value_id_to_json(current_value)),
        #("name", json.string(name)),
        #("options", session_config_select_options_to_json(options)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case category {
        option.Some(inner) -> [
          #(
            "category",
            json.nullable(inner, of: fn(inner) {
              session_config_option_category_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionConfigOptionVariantBoolean(
      meta:,
      category:,
      config_id:,
      current_value:,
      description:,
      name:,
    ) -> {
      let fields = [
        #("type", json.string("boolean")),
        #("configId", session_config_id_to_json(config_id)),
        #("currentValue", json.bool(current_value)),
        #("name", json.string(name)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case category {
        option.Some(inner) -> [
          #(
            "category",
            json.nullable(inner, of: fn(inner) {
              session_config_option_category_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case description {
        option.Some(inner) -> [
          #(
            "description",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionConfigOptionVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type SessionConfigOptionCategory {
  SessionConfigOptionCategoryVariantMode
  SessionConfigOptionCategoryVariantModel
  SessionConfigOptionCategoryVariantModelConfig
  SessionConfigOptionCategoryVariantThoughtLevel
  SessionConfigOptionCategoryVariantUnknown(String)
}

pub fn session_config_option_category_decoder() -> Decoder(
  SessionConfigOptionCategory,
) {
  decode.one_of(
    string_literal_decoder("mode")
      |> decode.map(fn(_) { SessionConfigOptionCategoryVariantMode }),
    or: [
      string_literal_decoder("model")
        |> decode.map(fn(_) { SessionConfigOptionCategoryVariantModel }),
      string_literal_decoder("model_config")
        |> decode.map(fn(_) { SessionConfigOptionCategoryVariantModelConfig }),
      string_literal_decoder("thought_level")
        |> decode.map(fn(_) { SessionConfigOptionCategoryVariantThoughtLevel }),
      decode.string |> decode.map(SessionConfigOptionCategoryVariantUnknown),
    ],
  )
}

pub fn session_config_option_category_to_json(
  value: SessionConfigOptionCategory,
) -> Json {
  case value {
    SessionConfigOptionCategoryVariantMode -> json.string("mode")
    SessionConfigOptionCategoryVariantModel -> json.string("model")
    SessionConfigOptionCategoryVariantModelConfig -> json.string("model_config")
    SessionConfigOptionCategoryVariantThoughtLevel ->
      json.string("thought_level")
    SessionConfigOptionCategoryVariantUnknown(inner) -> json.string(inner)
  }
}

pub type SessionConfigSelect {
  SessionConfigSelect(
    current_value: SessionConfigValueId,
    options: SessionConfigSelectOptions,
  )
}

pub fn session_config_select_decoder() -> Decoder(SessionConfigSelect) {
  use current_value <- decode.field(
    "currentValue",
    session_config_value_id_decoder(),
  )
  use options <- decode.field(
    "options",
    session_config_select_options_decoder(),
  )
  decode.success(SessionConfigSelect(current_value:, options:))
}

pub fn session_config_select_to_json(value: SessionConfigSelect) -> Json {
  let fields = [
    #("currentValue", session_config_value_id_to_json(value.current_value)),
    #("options", session_config_select_options_to_json(value.options)),
  ]
  json.object(fields)
}

pub type SessionConfigSelectGroup {
  SessionConfigSelectGroup(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    group_id: SessionConfigGroupId,
    name: String,
    options: List(SessionConfigSelectOption),
  )
}

pub fn session_config_select_group_decoder() -> Decoder(
  SessionConfigSelectGroup,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use group_id <- decode.field("groupId", session_config_group_id_decoder())
  use name <- decode.field("name", decode.string)
  use options <- decode.field(
    "options",
    decode.list(of: session_config_select_option_decoder()),
  )
  decode.success(SessionConfigSelectGroup(meta:, group_id:, name:, options:))
}

pub fn session_config_select_group_to_json(
  value: SessionConfigSelectGroup,
) -> Json {
  let fields = [
    #("groupId", session_config_group_id_to_json(value.group_id)),
    #("name", json.string(value.name)),
    #(
      "options",
      json.array(value.options, of: fn(inner) {
        session_config_select_option_to_json(inner)
      }),
    ),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionConfigSelectOption {
  SessionConfigSelectOption(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    description: option.Option(option.Option(String)),
    name: String,
    value: SessionConfigValueId,
  )
}

pub fn session_config_select_option_decoder() -> Decoder(
  SessionConfigSelectOption,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use name <- decode.field("name", decode.string)
  use value <- decode.field("value", session_config_value_id_decoder())
  decode.success(SessionConfigSelectOption(meta:, description:, name:, value:))
}

pub fn session_config_select_option_to_json(
  value: SessionConfigSelectOption,
) -> Json {
  let fields = [
    #("name", json.string(value.name)),
    #("value", session_config_value_id_to_json(value.value)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionConfigSelectOptions {
  SessionConfigSelectOptionsVariantUngrouped(List(SessionConfigSelectOption))
  SessionConfigSelectOptionsVariantGrouped(List(SessionConfigSelectGroup))
}

pub fn session_config_select_options_decoder() -> Decoder(
  SessionConfigSelectOptions,
) {
  decode.one_of(
    decode.list(of: session_config_select_option_decoder())
      |> decode.map(SessionConfigSelectOptionsVariantUngrouped),
    or: [
      decode.list(of: session_config_select_group_decoder())
      |> decode.map(SessionConfigSelectOptionsVariantGrouped),
    ],
  )
}

pub fn session_config_select_options_to_json(
  value: SessionConfigSelectOptions,
) -> Json {
  case value {
    SessionConfigSelectOptionsVariantUngrouped(inner) ->
      json.array(inner, of: fn(inner) {
        session_config_select_option_to_json(inner)
      })
    SessionConfigSelectOptionsVariantGrouped(inner) ->
      json.array(inner, of: fn(inner) {
        session_config_select_group_to_json(inner)
      })
  }
}

pub type SessionConfigValueId =
  String

pub fn session_config_value_id_decoder() -> Decoder(SessionConfigValueId) {
  decode.string
}

pub fn session_config_value_id_to_json(value: SessionConfigValueId) -> Json {
  json.string(value)
}

pub type SessionDeleteCapabilities {
  SessionDeleteCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn session_delete_capabilities_decoder() -> Decoder(
  SessionDeleteCapabilities,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(SessionDeleteCapabilities(meta:))
}

pub fn session_delete_capabilities_to_json(
  value: SessionDeleteCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionId =
  String

pub fn session_id_decoder() -> Decoder(SessionId) {
  decode.string
}

pub fn session_id_to_json(value: SessionId) -> Json {
  json.string(value)
}

pub type SessionInfo {
  SessionInfo(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    additional_directories: option.Option(List(AbsolutePath)),
    cwd: AbsolutePath,
    session_id: SessionId,
    title: option.Option(option.Option(String)),
    updated_at: option.Option(option.Option(String)),
  )
}

pub fn session_info_decoder() -> Decoder(SessionInfo) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use additional_directories <- decode.optional_field(
    "additionalDirectories",
    option.None,
    decode.list(of: absolute_path_decoder()) |> decode.map(option.Some),
  )
  use cwd <- decode.field("cwd", absolute_path_decoder())
  use session_id <- decode.field("sessionId", session_id_decoder())
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use updated_at <- decode.optional_field(
    "updatedAt",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(SessionInfo(
    meta:,
    additional_directories:,
    cwd:,
    session_id:,
    title:,
    updated_at:,
  ))
}

pub fn session_info_to_json(value: SessionInfo) -> Json {
  let fields = [
    #("cwd", absolute_path_to_json(value.cwd)),
    #("sessionId", session_id_to_json(value.session_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.additional_directories {
    option.Some(inner) -> [
      #(
        "additionalDirectories",
        json.array(inner, of: fn(inner) { absolute_path_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.updated_at {
    option.Some(inner) -> [
      #("updatedAt", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionInfoUpdate {
  SessionInfoUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    title: option.Option(option.Option(String)),
    updated_at: option.Option(option.Option(String)),
  )
}

pub fn session_info_update_decoder() -> Decoder(SessionInfoUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use updated_at <- decode.optional_field(
    "updatedAt",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(SessionInfoUpdate(meta:, title:, updated_at:))
}

pub fn session_info_update_to_json(value: SessionInfoUpdate) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.updated_at {
    option.Some(inner) -> [
      #("updatedAt", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type SessionListCursor =
  String

pub fn session_list_cursor_decoder() -> Decoder(SessionListCursor) {
  decode.string
}

pub fn session_list_cursor_to_json(value: SessionListCursor) -> Json {
  json.string(value)
}

pub type SessionUpdate {
  SessionUpdateVariantUserMessageChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ContentBlock,
    message_id: MessageId,
  )
  SessionUpdateVariantUserMessage(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ContentBlock))),
    message_id: MessageId,
  )
  SessionUpdateVariantAgentMessageChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ContentBlock,
    message_id: MessageId,
  )
  SessionUpdateVariantAgentMessage(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ContentBlock))),
    message_id: MessageId,
  )
  SessionUpdateVariantAgentThoughtChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ContentBlock,
    message_id: MessageId,
  )
  SessionUpdateVariantAgentThought(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ContentBlock))),
    message_id: MessageId,
  )
  SessionUpdateVariantStateUpdateRunningStateUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  SessionUpdateVariantStateUpdateIdleStateUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    stop_reason: option.Option(option.Option(StopReason)),
  )
  SessionUpdateVariantStateUpdateRequiresActionStateUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  SessionUpdateVariantToolCallContentChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ToolCallContent,
    tool_call_id: ToolCallId,
  )
  SessionUpdateVariantToolCallUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ToolCallContent))),
    kind: option.Option(option.Option(ToolKind)),
    locations: option.Option(option.Option(List(ToolCallLocation))),
    raw_input: option.Option(json_value.JsonValue),
    raw_output: option.Option(json_value.JsonValue),
    status: option.Option(option.Option(ToolCallStatus)),
    title: option.Option(option.Option(String)),
    tool_call_id: ToolCallId,
  )
  SessionUpdateVariantTerminalUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    command: option.Option(option.Option(String)),
    cwd: option.Option(option.Option(AbsolutePath)),
    exit_status: option.Option(option.Option(TerminalExitStatus)),
    output: option.Option(option.Option(TerminalOutput)),
    terminal_id: TerminalId,
  )
  SessionUpdateVariantTerminalOutputChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    data: String,
    terminal_id: TerminalId,
  )
  SessionUpdateVariantPlanUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    plan: PlanUpdateContent,
  )
  SessionUpdateVariantAvailableCommandsUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    available_commands: List(AvailableCommand),
  )
  SessionUpdateVariantConfigOptionUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_options: List(SessionConfigOption),
  )
  SessionUpdateVariantSessionInfoUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    title: option.Option(option.Option(String)),
    updated_at: option.Option(option.Option(String)),
  )
  SessionUpdateVariantUsageUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    cost: option.Option(option.Option(Cost)),
    size: Int,
    used: Int,
  )
  SessionUpdateVariantStateUpdateOther(json_value.JsonValue)
  SessionUpdateVariantOther(json_value.JsonValue)
}

pub fn session_update_decoder() -> Decoder(SessionUpdate) {
  use discriminator <- decode.field("sessionUpdate", decode.string)
  case discriminator {
    "agent_message" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.optional_field(
        "content",
        option.None,
        decode.optional(decode.list(of: content_block_decoder()))
          |> decode.map(option.Some),
      )
      use message_id <- decode.field("messageId", message_id_decoder())
      decode.success(SessionUpdateVariantAgentMessage(
        meta:,
        content:,
        message_id:,
      ))
    }
    "agent_message_chunk" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.field("content", content_block_decoder())
      use message_id <- decode.field("messageId", message_id_decoder())
      decode.success(SessionUpdateVariantAgentMessageChunk(
        meta:,
        content:,
        message_id:,
      ))
    }
    "agent_thought" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.optional_field(
        "content",
        option.None,
        decode.optional(decode.list(of: content_block_decoder()))
          |> decode.map(option.Some),
      )
      use message_id <- decode.field("messageId", message_id_decoder())
      decode.success(SessionUpdateVariantAgentThought(
        meta:,
        content:,
        message_id:,
      ))
    }
    "agent_thought_chunk" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.field("content", content_block_decoder())
      use message_id <- decode.field("messageId", message_id_decoder())
      decode.success(SessionUpdateVariantAgentThoughtChunk(
        meta:,
        content:,
        message_id:,
      ))
    }
    "available_commands_update" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use available_commands <- decode.field(
        "availableCommands",
        decode.list(of: available_command_decoder()),
      )
      decode.success(SessionUpdateVariantAvailableCommandsUpdate(
        meta:,
        available_commands:,
      ))
    }
    "config_option_update" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use config_options <- decode.field(
        "configOptions",
        decode.list(of: session_config_option_decoder()),
      )
      decode.success(SessionUpdateVariantConfigOptionUpdate(
        meta:,
        config_options:,
      ))
    }
    "plan_update" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use plan <- decode.field("plan", plan_update_content_decoder())
      decode.success(SessionUpdateVariantPlanUpdate(meta:, plan:))
    }
    "session_info_update" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use updated_at <- decode.optional_field(
        "updatedAt",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      decode.success(SessionUpdateVariantSessionInfoUpdate(
        meta:,
        title:,
        updated_at:,
      ))
    }
    "state_update" -> {
      decode.one_of(
        {
          use meta <- decode.optional_field(
            "_meta",
            option.None,
            decode.optional(decode.dict(decode.string, json_value.decoder()))
              |> decode.map(option.Some),
          )
          use _ <- decode.field("state", string_literal_decoder("running"))
          decode.success(SessionUpdateVariantStateUpdateRunningStateUpdate(
            meta:,
          ))
        },
        or: [
          {
            use meta <- decode.optional_field(
              "_meta",
              option.None,
              decode.optional(decode.dict(decode.string, json_value.decoder()))
                |> decode.map(option.Some),
            )
            use _ <- decode.field("state", string_literal_decoder("idle"))
            use stop_reason <- decode.optional_field(
              "stopReason",
              option.None,
              decode.optional(stop_reason_decoder()) |> decode.map(option.Some),
            )
            decode.success(SessionUpdateVariantStateUpdateIdleStateUpdate(
              meta:,
              stop_reason:,
            ))
          },
          {
            use meta <- decode.optional_field(
              "_meta",
              option.None,
              decode.optional(decode.dict(decode.string, json_value.decoder()))
                |> decode.map(option.Some),
            )
            use _ <- decode.field(
              "state",
              string_literal_decoder("requires_action"),
            )
            decode.success(
              SessionUpdateVariantStateUpdateRequiresActionStateUpdate(meta:),
            )
          },
          json_value.decoder()
            |> decode.map(SessionUpdateVariantStateUpdateOther),
        ],
      )
    }
    "terminal_output_chunk" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use data <- decode.field("data", decode.string)
      use terminal_id <- decode.field("terminalId", terminal_id_decoder())
      decode.success(SessionUpdateVariantTerminalOutputChunk(
        meta:,
        data:,
        terminal_id:,
      ))
    }
    "terminal_update" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use command <- decode.optional_field(
        "command",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use cwd <- decode.optional_field(
        "cwd",
        option.None,
        decode.optional(absolute_path_decoder()) |> decode.map(option.Some),
      )
      use exit_status <- decode.optional_field(
        "exitStatus",
        option.None,
        decode.optional(terminal_exit_status_decoder())
          |> decode.map(option.Some),
      )
      use output <- decode.optional_field(
        "output",
        option.None,
        decode.optional(terminal_output_decoder()) |> decode.map(option.Some),
      )
      use terminal_id <- decode.field("terminalId", terminal_id_decoder())
      decode.success(SessionUpdateVariantTerminalUpdate(
        meta:,
        command:,
        cwd:,
        exit_status:,
        output:,
        terminal_id:,
      ))
    }
    "tool_call_content_chunk" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.field("content", tool_call_content_decoder())
      use tool_call_id <- decode.field("toolCallId", tool_call_id_decoder())
      decode.success(SessionUpdateVariantToolCallContentChunk(
        meta:,
        content:,
        tool_call_id:,
      ))
    }
    "tool_call_update" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.optional_field(
        "content",
        option.None,
        decode.optional(decode.list(of: tool_call_content_decoder()))
          |> decode.map(option.Some),
      )
      use kind <- decode.optional_field(
        "kind",
        option.None,
        decode.optional(tool_kind_decoder()) |> decode.map(option.Some),
      )
      use locations <- decode.optional_field(
        "locations",
        option.None,
        decode.optional(decode.list(of: tool_call_location_decoder()))
          |> decode.map(option.Some),
      )
      use raw_input <- decode.optional_field(
        "rawInput",
        option.None,
        json_value.decoder() |> decode.map(option.Some),
      )
      use raw_output <- decode.optional_field(
        "rawOutput",
        option.None,
        json_value.decoder() |> decode.map(option.Some),
      )
      use status <- decode.optional_field(
        "status",
        option.None,
        decode.optional(tool_call_status_decoder()) |> decode.map(option.Some),
      )
      use title <- decode.optional_field(
        "title",
        option.None,
        decode.optional(decode.string) |> decode.map(option.Some),
      )
      use tool_call_id <- decode.field("toolCallId", tool_call_id_decoder())
      decode.success(SessionUpdateVariantToolCallUpdate(
        meta:,
        content:,
        kind:,
        locations:,
        raw_input:,
        raw_output:,
        status:,
        title:,
        tool_call_id:,
      ))
    }
    "usage_update" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use cost <- decode.optional_field(
        "cost",
        option.None,
        decode.optional(cost_decoder()) |> decode.map(option.Some),
      )
      use size <- decode.field("size", decode.int)
      use used <- decode.field("used", decode.int)
      decode.success(SessionUpdateVariantUsageUpdate(meta:, cost:, size:, used:))
    }
    "user_message" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.optional_field(
        "content",
        option.None,
        decode.optional(decode.list(of: content_block_decoder()))
          |> decode.map(option.Some),
      )
      use message_id <- decode.field("messageId", message_id_decoder())
      decode.success(SessionUpdateVariantUserMessage(
        meta:,
        content:,
        message_id:,
      ))
    }
    "user_message_chunk" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.field("content", content_block_decoder())
      use message_id <- decode.field("messageId", message_id_decoder())
      decode.success(SessionUpdateVariantUserMessageChunk(
        meta:,
        content:,
        message_id:,
      ))
    }
    _ -> json_value.decoder() |> decode.map(SessionUpdateVariantOther)
  }
}

pub fn session_update_to_json(value: SessionUpdate) -> Json {
  case value {
    SessionUpdateVariantUserMessageChunk(meta:, content:, message_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("user_message_chunk")),
        #("content", content_block_to_json(content)),
        #("messageId", message_id_to_json(message_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantUserMessage(meta:, content:, message_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("user_message")),
        #("messageId", message_id_to_json(message_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) { content_block_to_json(inner) })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantAgentMessageChunk(meta:, content:, message_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("agent_message_chunk")),
        #("content", content_block_to_json(content)),
        #("messageId", message_id_to_json(message_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantAgentMessage(meta:, content:, message_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("agent_message")),
        #("messageId", message_id_to_json(message_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) { content_block_to_json(inner) })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantAgentThoughtChunk(meta:, content:, message_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("agent_thought_chunk")),
        #("content", content_block_to_json(content)),
        #("messageId", message_id_to_json(message_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantAgentThought(meta:, content:, message_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("agent_thought")),
        #("messageId", message_id_to_json(message_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) { content_block_to_json(inner) })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantStateUpdateRunningStateUpdate(meta:) -> {
      let fields = [
        #("sessionUpdate", json.string("state_update")),
        #("state", json.string("running")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantStateUpdateIdleStateUpdate(meta:, stop_reason:) -> {
      let fields = [
        #("sessionUpdate", json.string("state_update")),
        #("state", json.string("idle")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case stop_reason {
        option.Some(inner) -> [
          #(
            "stopReason",
            json.nullable(inner, of: fn(inner) { stop_reason_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantStateUpdateRequiresActionStateUpdate(meta:) -> {
      let fields = [
        #("sessionUpdate", json.string("state_update")),
        #("state", json.string("requires_action")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantToolCallContentChunk(meta:, content:, tool_call_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("tool_call_content_chunk")),
        #("content", tool_call_content_to_json(content)),
        #("toolCallId", tool_call_id_to_json(tool_call_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantToolCallUpdate(
      meta:,
      content:,
      kind:,
      locations:,
      raw_input:,
      raw_output:,
      status:,
      title:,
      tool_call_id:,
    ) -> {
      let fields = [
        #("sessionUpdate", json.string("tool_call_update")),
        #("toolCallId", tool_call_id_to_json(tool_call_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case content {
        option.Some(inner) -> [
          #(
            "content",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) {
                tool_call_content_to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case kind {
        option.Some(inner) -> [
          #(
            "kind",
            json.nullable(inner, of: fn(inner) { tool_kind_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case locations {
        option.Some(inner) -> [
          #(
            "locations",
            json.nullable(inner, of: fn(inner) {
              json.array(inner, of: fn(inner) {
                tool_call_location_to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case raw_input {
        option.Some(inner) -> [
          #("rawInput", json_value.to_json(inner)),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case raw_output {
        option.Some(inner) -> [
          #("rawOutput", json_value.to_json(inner)),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case status {
        option.Some(inner) -> [
          #(
            "status",
            json.nullable(inner, of: fn(inner) {
              tool_call_status_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantTerminalUpdate(
      meta:,
      command:,
      cwd:,
      exit_status:,
      output:,
      terminal_id:,
    ) -> {
      let fields = [
        #("sessionUpdate", json.string("terminal_update")),
        #("terminalId", terminal_id_to_json(terminal_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case command {
        option.Some(inner) -> [
          #(
            "command",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case cwd {
        option.Some(inner) -> [
          #(
            "cwd",
            json.nullable(inner, of: fn(inner) { absolute_path_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case exit_status {
        option.Some(inner) -> [
          #(
            "exitStatus",
            json.nullable(inner, of: fn(inner) {
              terminal_exit_status_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case output {
        option.Some(inner) -> [
          #(
            "output",
            json.nullable(inner, of: fn(inner) {
              terminal_output_to_json(inner)
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantTerminalOutputChunk(meta:, data:, terminal_id:) -> {
      let fields = [
        #("sessionUpdate", json.string("terminal_output_chunk")),
        #("data", json.string(data)),
        #("terminalId", terminal_id_to_json(terminal_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantPlanUpdate(meta:, plan:) -> {
      let fields = [
        #("sessionUpdate", json.string("plan_update")),
        #("plan", plan_update_content_to_json(plan)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantAvailableCommandsUpdate(meta:, available_commands:) -> {
      let fields = [
        #("sessionUpdate", json.string("available_commands_update")),
        #(
          "availableCommands",
          json.array(available_commands, of: fn(inner) {
            available_command_to_json(inner)
          }),
        ),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantConfigOptionUpdate(meta:, config_options:) -> {
      let fields = [
        #("sessionUpdate", json.string("config_option_update")),
        #(
          "configOptions",
          json.array(config_options, of: fn(inner) {
            session_config_option_to_json(inner)
          }),
        ),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantSessionInfoUpdate(meta:, title:, updated_at:) -> {
      let fields = [
        #("sessionUpdate", json.string("session_info_update")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case title {
        option.Some(inner) -> [
          #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case updated_at {
        option.Some(inner) -> [
          #(
            "updatedAt",
            json.nullable(inner, of: fn(inner) { json.string(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantUsageUpdate(meta:, cost:, size:, used:) -> {
      let fields = [
        #("sessionUpdate", json.string("usage_update")),
        #("size", json.int(size)),
        #("used", json.int(used)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case cost {
        option.Some(inner) -> [
          #("cost", json.nullable(inner, of: fn(inner) { cost_to_json(inner) })),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SessionUpdateVariantStateUpdateOther(raw) -> json_value.to_json(raw)
    SessionUpdateVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type SetSessionConfigOptionRequest {
  SetSessionConfigOptionRequestVariantId(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: SessionConfigValueId,
  )
  SetSessionConfigOptionRequestVariantBoolean(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_id: SessionConfigId,
    session_id: SessionId,
    value: Bool,
  )
  SetSessionConfigOptionRequestVariantOther(json_value.JsonValue)
}

pub fn set_session_config_option_request_decoder() -> Decoder(
  SetSessionConfigOptionRequest,
) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "boolean" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use config_id <- decode.field("configId", session_config_id_decoder())
      use session_id <- decode.field("sessionId", session_id_decoder())
      use value <- decode.field("value", decode.bool)
      decode.success(SetSessionConfigOptionRequestVariantBoolean(
        meta:,
        config_id:,
        session_id:,
        value:,
      ))
    }
    "id" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use config_id <- decode.field("configId", session_config_id_decoder())
      use session_id <- decode.field("sessionId", session_id_decoder())
      use value <- decode.field("value", session_config_value_id_decoder())
      decode.success(SetSessionConfigOptionRequestVariantId(
        meta:,
        config_id:,
        session_id:,
        value:,
      ))
    }
    _ ->
      json_value.decoder()
      |> decode.map(SetSessionConfigOptionRequestVariantOther)
  }
}

pub fn set_session_config_option_request_to_json(
  value: SetSessionConfigOptionRequest,
) -> Json {
  case value {
    SetSessionConfigOptionRequestVariantId(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("type", json.string("id")),
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("value", session_config_value_id_to_json(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SetSessionConfigOptionRequestVariantBoolean(
      meta:,
      config_id:,
      session_id:,
      value:,
    ) -> {
      let fields = [
        #("type", json.string("boolean")),
        #("configId", session_config_id_to_json(config_id)),
        #("sessionId", session_id_to_json(session_id)),
        #("value", json.bool(value)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    SetSessionConfigOptionRequestVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type SetSessionConfigOptionResponse {
  SetSessionConfigOptionResponse(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    config_options: List(SessionConfigOption),
  )
}

pub fn set_session_config_option_response_decoder() -> Decoder(
  SetSessionConfigOptionResponse,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use config_options <- decode.field(
    "configOptions",
    decode.list(of: session_config_option_decoder()),
  )
  decode.success(SetSessionConfigOptionResponse(meta:, config_options:))
}

pub fn set_session_config_option_response_to_json(
  value: SetSessionConfigOptionResponse,
) -> Json {
  let fields = [
    #(
      "configOptions",
      json.array(value.config_options, of: fn(inner) {
        session_config_option_to_json(inner)
      }),
    ),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type StateUpdate {
  StateUpdateVariantRunning(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  StateUpdateVariantIdle(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    stop_reason: option.Option(option.Option(StopReason)),
  )
  StateUpdateVariantRequiresAction(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
  StateUpdateVariantOther(json_value.JsonValue)
}

pub fn state_update_decoder() -> Decoder(StateUpdate) {
  use discriminator <- decode.field("state", decode.string)
  case discriminator {
    "idle" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use stop_reason <- decode.optional_field(
        "stopReason",
        option.None,
        decode.optional(stop_reason_decoder()) |> decode.map(option.Some),
      )
      decode.success(StateUpdateVariantIdle(meta:, stop_reason:))
    }
    "requires_action" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      decode.success(StateUpdateVariantRequiresAction(meta:))
    }
    "running" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      decode.success(StateUpdateVariantRunning(meta:))
    }
    _ -> json_value.decoder() |> decode.map(StateUpdateVariantOther)
  }
}

pub fn state_update_to_json(value: StateUpdate) -> Json {
  case value {
    StateUpdateVariantRunning(meta:) -> {
      let fields = [
        #("state", json.string("running")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    StateUpdateVariantIdle(meta:, stop_reason:) -> {
      let fields = [
        #("state", json.string("idle")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case stop_reason {
        option.Some(inner) -> [
          #(
            "stopReason",
            json.nullable(inner, of: fn(inner) { stop_reason_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    StateUpdateVariantRequiresAction(meta:) -> {
      let fields = [
        #("state", json.string("requires_action")),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    StateUpdateVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type StopReason {
  StopReasonVariantEndTurn
  StopReasonVariantMaxTokens
  StopReasonVariantMaxTurnRequests
  StopReasonVariantRefusal
  StopReasonVariantCancelled
  StopReasonVariantUnknown(String)
}

pub fn stop_reason_decoder() -> Decoder(StopReason) {
  decode.one_of(
    string_literal_decoder("end_turn")
      |> decode.map(fn(_) { StopReasonVariantEndTurn }),
    or: [
      string_literal_decoder("max_tokens")
        |> decode.map(fn(_) { StopReasonVariantMaxTokens }),
      string_literal_decoder("max_turn_requests")
        |> decode.map(fn(_) { StopReasonVariantMaxTurnRequests }),
      string_literal_decoder("refusal")
        |> decode.map(fn(_) { StopReasonVariantRefusal }),
      string_literal_decoder("cancelled")
        |> decode.map(fn(_) { StopReasonVariantCancelled }),
      decode.string |> decode.map(StopReasonVariantUnknown),
    ],
  )
}

pub fn stop_reason_to_json(value: StopReason) -> Json {
  case value {
    StopReasonVariantEndTurn -> json.string("end_turn")
    StopReasonVariantMaxTokens -> json.string("max_tokens")
    StopReasonVariantMaxTurnRequests -> json.string("max_turn_requests")
    StopReasonVariantRefusal -> json.string("refusal")
    StopReasonVariantCancelled -> json.string("cancelled")
    StopReasonVariantUnknown(inner) -> json.string(inner)
  }
}

pub type StringFormat {
  StringFormatVariantEmail
  StringFormatVariantUri
  StringFormatVariantDate
  StringFormatVariantDateTime
  StringFormatVariantUnknown(String)
}

pub fn string_format_decoder() -> Decoder(StringFormat) {
  decode.one_of(
    string_literal_decoder("email")
      |> decode.map(fn(_) { StringFormatVariantEmail }),
    or: [
      string_literal_decoder("uri")
        |> decode.map(fn(_) { StringFormatVariantUri }),
      string_literal_decoder("date")
        |> decode.map(fn(_) { StringFormatVariantDate }),
      string_literal_decoder("date-time")
        |> decode.map(fn(_) { StringFormatVariantDateTime }),
      decode.string |> decode.map(StringFormatVariantUnknown),
    ],
  )
}

pub fn string_format_to_json(value: StringFormat) -> Json {
  case value {
    StringFormatVariantEmail -> json.string("email")
    StringFormatVariantUri -> json.string("uri")
    StringFormatVariantDate -> json.string("date")
    StringFormatVariantDateTime -> json.string("date-time")
    StringFormatVariantUnknown(inner) -> json.string(inner)
  }
}

pub type StringMultiSelectItems {
  StringMultiSelectItems(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    enum: List(String),
  )
}

pub fn string_multi_select_items_decoder() -> Decoder(StringMultiSelectItems) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use enum <- decode.field(
    "enum",
    decode.list(of: decode.string)
      |> decode.then(fn(items) {
        case items {
          [] -> decode.failure([], expected: "non-empty list")
          [_, ..] -> decode.success(items)
        }
      }),
  )
  decode.success(StringMultiSelectItems(meta:, enum:))
}

pub fn string_multi_select_items_to_json(
  value: StringMultiSelectItems,
) -> Json {
  let fields = [
    #("enum", json.array(value.enum, of: fn(inner) { json.string(inner) })),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type StringPropertySchema {
  StringPropertySchema(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    default: option.Option(option.Option(String)),
    description: option.Option(option.Option(String)),
    enum: option.Option(option.Option(List(String))),
    format: option.Option(option.Option(StringFormat)),
    max_length: option.Option(option.Option(Int)),
    min_length: option.Option(option.Option(Int)),
    one_of: option.Option(option.Option(List(EnumOption))),
    pattern: option.Option(option.Option(String)),
    title: option.Option(option.Option(String)),
  )
}

pub fn string_property_schema_decoder() -> Decoder(StringPropertySchema) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use default <- decode.optional_field(
    "default",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use description <- decode.optional_field(
    "description",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use enum <- decode.optional_field(
    "enum",
    option.None,
    decode.optional(
      decode.list(of: decode.string)
      |> decode.then(fn(items) {
        case items {
          [] -> decode.failure([], expected: "non-empty list")
          [_, ..] -> decode.success(items)
        }
      }),
    )
      |> decode.map(option.Some),
  )
  use format <- decode.optional_field(
    "format",
    option.None,
    decode.optional(string_format_decoder()) |> decode.map(option.Some),
  )
  use max_length <- decode.optional_field(
    "maxLength",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use min_length <- decode.optional_field(
    "minLength",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use one_of <- decode.optional_field(
    "oneOf",
    option.None,
    decode.optional(
      decode.list(of: enum_option_decoder())
      |> decode.then(fn(items) {
        case items {
          [] -> decode.failure([], expected: "non-empty list")
          [_, ..] -> decode.success(items)
        }
      }),
    )
      |> decode.map(option.Some),
  )
  use pattern <- decode.optional_field(
    "pattern",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(StringPropertySchema(
    meta:,
    default:,
    description:,
    enum:,
    format:,
    max_length:,
    min_length:,
    one_of:,
    pattern:,
    title:,
  ))
}

pub fn string_property_schema_to_json(value: StringPropertySchema) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.default {
    option.Some(inner) -> [
      #("default", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.description {
    option.Some(inner) -> [
      #(
        "description",
        json.nullable(inner, of: fn(inner) { json.string(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.enum {
    option.Some(inner) -> [
      #(
        "enum",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { json.string(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.format {
    option.Some(inner) -> [
      #(
        "format",
        json.nullable(inner, of: fn(inner) { string_format_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.max_length {
    option.Some(inner) -> [
      #("maxLength", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.min_length {
    option.Some(inner) -> [
      #("minLength", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.one_of {
    option.Some(inner) -> [
      #(
        "oneOf",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { enum_option_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.pattern {
    option.Some(inner) -> [
      #("pattern", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type Terminal {
  Terminal(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    terminal_id: TerminalId,
  )
}

pub fn terminal_decoder() -> Decoder(Terminal) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use terminal_id <- decode.field("terminalId", terminal_id_decoder())
  decode.success(Terminal(meta:, terminal_id:))
}

pub fn terminal_to_json(value: Terminal) -> Json {
  let fields = [
    #("terminalId", terminal_id_to_json(value.terminal_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TerminalAuthCapabilities {
  TerminalAuthCapabilities(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
  )
}

pub fn terminal_auth_capabilities_decoder() -> Decoder(TerminalAuthCapabilities) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  decode.success(TerminalAuthCapabilities(meta:))
}

pub fn terminal_auth_capabilities_to_json(
  value: TerminalAuthCapabilities,
) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TerminalExitStatus {
  TerminalExitStatus(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    exit_code: option.Option(option.Option(Int)),
    signal: option.Option(option.Option(String)),
  )
}

pub fn terminal_exit_status_decoder() -> Decoder(TerminalExitStatus) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use exit_code <- decode.optional_field(
    "exitCode",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use signal <- decode.optional_field(
    "signal",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  decode.success(TerminalExitStatus(meta:, exit_code:, signal:))
}

pub fn terminal_exit_status_to_json(value: TerminalExitStatus) -> Json {
  let fields = []
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.exit_code {
    option.Some(inner) -> [
      #("exitCode", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.signal {
    option.Some(inner) -> [
      #("signal", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TerminalId =
  String

pub fn terminal_id_decoder() -> Decoder(TerminalId) {
  decode.string
}

pub fn terminal_id_to_json(value: TerminalId) -> Json {
  json.string(value)
}

pub type TerminalOutput {
  TerminalOutput(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    data: String,
  )
}

pub fn terminal_output_decoder() -> Decoder(TerminalOutput) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use data <- decode.field("data", decode.string)
  decode.success(TerminalOutput(meta:, data:))
}

pub fn terminal_output_to_json(value: TerminalOutput) -> Json {
  let fields = [
    #("data", json.string(value.data)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TerminalOutputChunk {
  TerminalOutputChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    data: String,
    terminal_id: TerminalId,
  )
}

pub fn terminal_output_chunk_decoder() -> Decoder(TerminalOutputChunk) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use data <- decode.field("data", decode.string)
  use terminal_id <- decode.field("terminalId", terminal_id_decoder())
  decode.success(TerminalOutputChunk(meta:, data:, terminal_id:))
}

pub fn terminal_output_chunk_to_json(value: TerminalOutputChunk) -> Json {
  let fields = [
    #("data", json.string(value.data)),
    #("terminalId", terminal_id_to_json(value.terminal_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TerminalUpdate {
  TerminalUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    command: option.Option(option.Option(String)),
    cwd: option.Option(option.Option(AbsolutePath)),
    exit_status: option.Option(option.Option(TerminalExitStatus)),
    output: option.Option(option.Option(TerminalOutput)),
    terminal_id: TerminalId,
  )
}

pub fn terminal_update_decoder() -> Decoder(TerminalUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use command <- decode.optional_field(
    "command",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use cwd <- decode.optional_field(
    "cwd",
    option.None,
    decode.optional(absolute_path_decoder()) |> decode.map(option.Some),
  )
  use exit_status <- decode.optional_field(
    "exitStatus",
    option.None,
    decode.optional(terminal_exit_status_decoder()) |> decode.map(option.Some),
  )
  use output <- decode.optional_field(
    "output",
    option.None,
    decode.optional(terminal_output_decoder()) |> decode.map(option.Some),
  )
  use terminal_id <- decode.field("terminalId", terminal_id_decoder())
  decode.success(TerminalUpdate(
    meta:,
    command:,
    cwd:,
    exit_status:,
    output:,
    terminal_id:,
  ))
}

pub fn terminal_update_to_json(value: TerminalUpdate) -> Json {
  let fields = [
    #("terminalId", terminal_id_to_json(value.terminal_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.command {
    option.Some(inner) -> [
      #("command", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.cwd {
    option.Some(inner) -> [
      #(
        "cwd",
        json.nullable(inner, of: fn(inner) { absolute_path_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.exit_status {
    option.Some(inner) -> [
      #(
        "exitStatus",
        json.nullable(inner, of: fn(inner) {
          terminal_exit_status_to_json(inner)
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.output {
    option.Some(inner) -> [
      #(
        "output",
        json.nullable(inner, of: fn(inner) { terminal_output_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TextCommandInput {
  TextCommandInput(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    hint: String,
  )
}

pub fn text_command_input_decoder() -> Decoder(TextCommandInput) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use hint <- decode.field("hint", decode.string)
  decode.success(TextCommandInput(meta:, hint:))
}

pub fn text_command_input_to_json(value: TextCommandInput) -> Json {
  let fields = [
    #("hint", json.string(value.hint)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TextContent {
  TextContent(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    annotations: option.Option(option.Option(Annotations)),
    text: String,
  )
}

pub fn text_content_decoder() -> Decoder(TextContent) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use annotations <- decode.optional_field(
    "annotations",
    option.None,
    decode.optional(annotations_decoder()) |> decode.map(option.Some),
  )
  use text <- decode.field("text", decode.string)
  decode.success(TextContent(meta:, annotations:, text:))
}

pub fn text_content_to_json(value: TextContent) -> Json {
  let fields = [
    #("text", json.string(value.text)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.annotations {
    option.Some(inner) -> [
      #(
        "annotations",
        json.nullable(inner, of: fn(inner) { annotations_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TextResourceContents {
  TextResourceContents(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    mime_type: option.Option(option.Option(MediaType)),
    text: String,
    uri: String,
  )
}

pub fn text_resource_contents_decoder() -> Decoder(TextResourceContents) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use mime_type <- decode.optional_field(
    "mimeType",
    option.None,
    decode.optional(media_type_decoder()) |> decode.map(option.Some),
  )
  use text <- decode.field("text", decode.string)
  use uri <- decode.field("uri", decode.string)
  decode.success(TextResourceContents(meta:, mime_type:, text:, uri:))
}

pub fn text_resource_contents_to_json(value: TextResourceContents) -> Json {
  let fields = [
    #("text", json.string(value.text)),
    #("uri", json.string(value.uri)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.mime_type {
    option.Some(inner) -> [
      #(
        "mimeType",
        json.nullable(inner, of: fn(inner) { media_type_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type TitledMultiSelectItems {
  TitledMultiSelectItems(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    any_of: List(EnumOption),
  )
}

pub fn titled_multi_select_items_decoder() -> Decoder(TitledMultiSelectItems) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use any_of <- decode.field(
    "anyOf",
    decode.list(of: enum_option_decoder())
      |> decode.then(fn(items) {
        case items {
          [] -> decode.failure([], expected: "non-empty list")
          [_, ..] -> decode.success(items)
        }
      }),
  )
  decode.success(TitledMultiSelectItems(meta:, any_of:))
}

pub fn titled_multi_select_items_to_json(
  value: TitledMultiSelectItems,
) -> Json {
  let fields = [
    #(
      "anyOf",
      json.array(value.any_of, of: fn(inner) { enum_option_to_json(inner) }),
    ),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ToolCallContent {
  ToolCallContentVariantContent(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ContentBlock,
  )
  ToolCallContentVariantDiff(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    changes: List(DiffChange),
    patch: option.Option(option.Option(DiffPatch)),
  )
  ToolCallContentVariantTerminal(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    terminal_id: TerminalId,
  )
  ToolCallContentVariantOther(json_value.JsonValue)
}

pub fn tool_call_content_decoder() -> Decoder(ToolCallContent) {
  use discriminator <- decode.field("type", decode.string)
  case discriminator {
    "content" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use content <- decode.field("content", content_block_decoder())
      decode.success(ToolCallContentVariantContent(meta:, content:))
    }
    "diff" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use changes <- decode.field(
        "changes",
        decode.list(of: diff_change_decoder()),
      )
      use patch <- decode.optional_field(
        "patch",
        option.None,
        decode.optional(diff_patch_decoder()) |> decode.map(option.Some),
      )
      decode.success(ToolCallContentVariantDiff(meta:, changes:, patch:))
    }
    "terminal" -> {
      use meta <- decode.optional_field(
        "_meta",
        option.None,
        decode.optional(decode.dict(decode.string, json_value.decoder()))
          |> decode.map(option.Some),
      )
      use terminal_id <- decode.field("terminalId", terminal_id_decoder())
      decode.success(ToolCallContentVariantTerminal(meta:, terminal_id:))
    }
    _ -> json_value.decoder() |> decode.map(ToolCallContentVariantOther)
  }
}

pub fn tool_call_content_to_json(value: ToolCallContent) -> Json {
  case value {
    ToolCallContentVariantContent(meta:, content:) -> {
      let fields = [
        #("type", json.string("content")),
        #("content", content_block_to_json(content)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ToolCallContentVariantDiff(meta:, changes:, patch:) -> {
      let fields = [
        #("type", json.string("diff")),
        #(
          "changes",
          json.array(changes, of: fn(inner) { diff_change_to_json(inner) }),
        ),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      let fields = case patch {
        option.Some(inner) -> [
          #(
            "patch",
            json.nullable(inner, of: fn(inner) { diff_patch_to_json(inner) }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ToolCallContentVariantTerminal(meta:, terminal_id:) -> {
      let fields = [
        #("type", json.string("terminal")),
        #("terminalId", terminal_id_to_json(terminal_id)),
      ]
      let fields = case meta {
        option.Some(inner) -> [
          #(
            "_meta",
            json.nullable(inner, of: fn(inner) {
              json.dict(inner, fn(key) { key }, fn(inner) {
                json_value.to_json(inner)
              })
            }),
          ),
          ..fields
        ]
        option.None -> fields
      }
      json.object(fields)
    }
    ToolCallContentVariantOther(raw) -> json_value.to_json(raw)
  }
}

pub type ToolCallContentChunk {
  ToolCallContentChunk(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: ToolCallContent,
    tool_call_id: ToolCallId,
  )
}

pub fn tool_call_content_chunk_decoder() -> Decoder(ToolCallContentChunk) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.field("content", tool_call_content_decoder())
  use tool_call_id <- decode.field("toolCallId", tool_call_id_decoder())
  decode.success(ToolCallContentChunk(meta:, content:, tool_call_id:))
}

pub fn tool_call_content_chunk_to_json(value: ToolCallContentChunk) -> Json {
  let fields = [
    #("content", tool_call_content_to_json(value.content)),
    #("toolCallId", tool_call_id_to_json(value.tool_call_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ToolCallId =
  String

pub fn tool_call_id_decoder() -> Decoder(ToolCallId) {
  decode.string
}

pub fn tool_call_id_to_json(value: ToolCallId) -> Json {
  json.string(value)
}

pub type ToolCallLocation {
  ToolCallLocation(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    line: option.Option(option.Option(Int)),
    path: AbsolutePath,
  )
}

pub fn tool_call_location_decoder() -> Decoder(ToolCallLocation) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use line <- decode.optional_field(
    "line",
    option.None,
    decode.optional(decode.int) |> decode.map(option.Some),
  )
  use path <- decode.field("path", absolute_path_decoder())
  decode.success(ToolCallLocation(meta:, line:, path:))
}

pub fn tool_call_location_to_json(value: ToolCallLocation) -> Json {
  let fields = [
    #("path", absolute_path_to_json(value.path)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.line {
    option.Some(inner) -> [
      #("line", json.nullable(inner, of: fn(inner) { json.int(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ToolCallPermissionSubject {
  ToolCallPermissionSubject(tool_call: ToolCallUpdate)
}

pub fn tool_call_permission_subject_decoder() -> Decoder(
  ToolCallPermissionSubject,
) {
  use tool_call <- decode.field("toolCall", tool_call_update_decoder())
  decode.success(ToolCallPermissionSubject(tool_call:))
}

pub fn tool_call_permission_subject_to_json(
  value: ToolCallPermissionSubject,
) -> Json {
  let fields = [
    #("toolCall", tool_call_update_to_json(value.tool_call)),
  ]
  json.object(fields)
}

pub type ToolCallStatus {
  ToolCallStatusVariantPending
  ToolCallStatusVariantInProgress
  ToolCallStatusVariantCompleted
  ToolCallStatusVariantFailed
  ToolCallStatusVariantCancelled
  ToolCallStatusVariantUnknown(String)
}

pub fn tool_call_status_decoder() -> Decoder(ToolCallStatus) {
  decode.one_of(
    string_literal_decoder("pending")
      |> decode.map(fn(_) { ToolCallStatusVariantPending }),
    or: [
      string_literal_decoder("in_progress")
        |> decode.map(fn(_) { ToolCallStatusVariantInProgress }),
      string_literal_decoder("completed")
        |> decode.map(fn(_) { ToolCallStatusVariantCompleted }),
      string_literal_decoder("failed")
        |> decode.map(fn(_) { ToolCallStatusVariantFailed }),
      string_literal_decoder("cancelled")
        |> decode.map(fn(_) { ToolCallStatusVariantCancelled }),
      decode.string |> decode.map(ToolCallStatusVariantUnknown),
    ],
  )
}

pub fn tool_call_status_to_json(value: ToolCallStatus) -> Json {
  case value {
    ToolCallStatusVariantPending -> json.string("pending")
    ToolCallStatusVariantInProgress -> json.string("in_progress")
    ToolCallStatusVariantCompleted -> json.string("completed")
    ToolCallStatusVariantFailed -> json.string("failed")
    ToolCallStatusVariantCancelled -> json.string("cancelled")
    ToolCallStatusVariantUnknown(inner) -> json.string(inner)
  }
}

pub type ToolCallUpdate {
  ToolCallUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ToolCallContent))),
    kind: option.Option(option.Option(ToolKind)),
    locations: option.Option(option.Option(List(ToolCallLocation))),
    raw_input: option.Option(json_value.JsonValue),
    raw_output: option.Option(json_value.JsonValue),
    status: option.Option(option.Option(ToolCallStatus)),
    title: option.Option(option.Option(String)),
    tool_call_id: ToolCallId,
  )
}

pub fn tool_call_update_decoder() -> Decoder(ToolCallUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.optional_field(
    "content",
    option.None,
    decode.optional(decode.list(of: tool_call_content_decoder()))
      |> decode.map(option.Some),
  )
  use kind <- decode.optional_field(
    "kind",
    option.None,
    decode.optional(tool_kind_decoder()) |> decode.map(option.Some),
  )
  use locations <- decode.optional_field(
    "locations",
    option.None,
    decode.optional(decode.list(of: tool_call_location_decoder()))
      |> decode.map(option.Some),
  )
  use raw_input <- decode.optional_field(
    "rawInput",
    option.None,
    json_value.decoder() |> decode.map(option.Some),
  )
  use raw_output <- decode.optional_field(
    "rawOutput",
    option.None,
    json_value.decoder() |> decode.map(option.Some),
  )
  use status <- decode.optional_field(
    "status",
    option.None,
    decode.optional(tool_call_status_decoder()) |> decode.map(option.Some),
  )
  use title <- decode.optional_field(
    "title",
    option.None,
    decode.optional(decode.string) |> decode.map(option.Some),
  )
  use tool_call_id <- decode.field("toolCallId", tool_call_id_decoder())
  decode.success(ToolCallUpdate(
    meta:,
    content:,
    kind:,
    locations:,
    raw_input:,
    raw_output:,
    status:,
    title:,
    tool_call_id:,
  ))
}

pub fn tool_call_update_to_json(value: ToolCallUpdate) -> Json {
  let fields = [
    #("toolCallId", tool_call_id_to_json(value.tool_call_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.content {
    option.Some(inner) -> [
      #(
        "content",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { tool_call_content_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.kind {
    option.Some(inner) -> [
      #(
        "kind",
        json.nullable(inner, of: fn(inner) { tool_kind_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.locations {
    option.Some(inner) -> [
      #(
        "locations",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { tool_call_location_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.raw_input {
    option.Some(inner) -> [#("rawInput", json_value.to_json(inner)), ..fields]
    option.None -> fields
  }
  let fields = case value.raw_output {
    option.Some(inner) -> [#("rawOutput", json_value.to_json(inner)), ..fields]
    option.None -> fields
  }
  let fields = case value.status {
    option.Some(inner) -> [
      #(
        "status",
        json.nullable(inner, of: fn(inner) { tool_call_status_to_json(inner) }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.title {
    option.Some(inner) -> [
      #("title", json.nullable(inner, of: fn(inner) { json.string(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type ToolKind {
  ToolKindVariantRead
  ToolKindVariantEdit
  ToolKindVariantDelete
  ToolKindVariantMove
  ToolKindVariantSearch
  ToolKindVariantExecute
  ToolKindVariantThink
  ToolKindVariantFetch
  ToolKindVariantSwitchMode
  ToolKindVariantOther
  ToolKindVariantUnknown(String)
}

pub fn tool_kind_decoder() -> Decoder(ToolKind) {
  decode.one_of(
    string_literal_decoder("read") |> decode.map(fn(_) { ToolKindVariantRead }),
    or: [
      string_literal_decoder("edit")
        |> decode.map(fn(_) { ToolKindVariantEdit }),
      string_literal_decoder("delete")
        |> decode.map(fn(_) { ToolKindVariantDelete }),
      string_literal_decoder("move")
        |> decode.map(fn(_) { ToolKindVariantMove }),
      string_literal_decoder("search")
        |> decode.map(fn(_) { ToolKindVariantSearch }),
      string_literal_decoder("execute")
        |> decode.map(fn(_) { ToolKindVariantExecute }),
      string_literal_decoder("think")
        |> decode.map(fn(_) { ToolKindVariantThink }),
      string_literal_decoder("fetch")
        |> decode.map(fn(_) { ToolKindVariantFetch }),
      string_literal_decoder("switch_mode")
        |> decode.map(fn(_) { ToolKindVariantSwitchMode }),
      string_literal_decoder("other")
        |> decode.map(fn(_) { ToolKindVariantOther }),
      decode.string |> decode.map(ToolKindVariantUnknown),
    ],
  )
}

pub fn tool_kind_to_json(value: ToolKind) -> Json {
  case value {
    ToolKindVariantRead -> json.string("read")
    ToolKindVariantEdit -> json.string("edit")
    ToolKindVariantDelete -> json.string("delete")
    ToolKindVariantMove -> json.string("move")
    ToolKindVariantSearch -> json.string("search")
    ToolKindVariantExecute -> json.string("execute")
    ToolKindVariantThink -> json.string("think")
    ToolKindVariantFetch -> json.string("fetch")
    ToolKindVariantSwitchMode -> json.string("switch_mode")
    ToolKindVariantOther -> json.string("other")
    ToolKindVariantUnknown(inner) -> json.string(inner)
  }
}

pub type UpdateSessionNotification {
  UpdateSessionNotification(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    session_id: SessionId,
    update: SessionUpdate,
  )
}

pub fn update_session_notification_decoder() -> Decoder(
  UpdateSessionNotification,
) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use session_id <- decode.field("sessionId", session_id_decoder())
  use update <- decode.field("update", session_update_decoder())
  decode.success(UpdateSessionNotification(meta:, session_id:, update:))
}

pub fn update_session_notification_to_json(
  value: UpdateSessionNotification,
) -> Json {
  let fields = [
    #("sessionId", session_id_to_json(value.session_id)),
    #("update", session_update_to_json(value.update)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type UsageUpdate {
  UsageUpdate(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    cost: option.Option(option.Option(Cost)),
    size: Int,
    used: Int,
  )
}

pub fn usage_update_decoder() -> Decoder(UsageUpdate) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use cost <- decode.optional_field(
    "cost",
    option.None,
    decode.optional(cost_decoder()) |> decode.map(option.Some),
  )
  use size <- decode.field("size", decode.int)
  use used <- decode.field("used", decode.int)
  decode.success(UsageUpdate(meta:, cost:, size:, used:))
}

pub fn usage_update_to_json(value: UsageUpdate) -> Json {
  let fields = [
    #("size", json.int(value.size)),
    #("used", json.int(value.used)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.cost {
    option.Some(inner) -> [
      #("cost", json.nullable(inner, of: fn(inner) { cost_to_json(inner) })),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}

pub type UserMessage {
  UserMessage(
    meta: option.Option(option.Option(dict.Dict(String, json_value.JsonValue))),
    content: option.Option(option.Option(List(ContentBlock))),
    message_id: MessageId,
  )
}

pub fn user_message_decoder() -> Decoder(UserMessage) {
  use meta <- decode.optional_field(
    "_meta",
    option.None,
    decode.optional(decode.dict(decode.string, json_value.decoder()))
      |> decode.map(option.Some),
  )
  use content <- decode.optional_field(
    "content",
    option.None,
    decode.optional(decode.list(of: content_block_decoder()))
      |> decode.map(option.Some),
  )
  use message_id <- decode.field("messageId", message_id_decoder())
  decode.success(UserMessage(meta:, content:, message_id:))
}

pub fn user_message_to_json(value: UserMessage) -> Json {
  let fields = [
    #("messageId", message_id_to_json(value.message_id)),
  ]
  let fields = case value.meta {
    option.Some(inner) -> [
      #(
        "_meta",
        json.nullable(inner, of: fn(inner) {
          json.dict(inner, fn(key) { key }, fn(inner) {
            json_value.to_json(inner)
          })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  let fields = case value.content {
    option.Some(inner) -> [
      #(
        "content",
        json.nullable(inner, of: fn(inner) {
          json.array(inner, of: fn(inner) { content_block_to_json(inner) })
        }),
      ),
      ..fields
    ]
    option.None -> fields
  }
  json.object(fields)
}
