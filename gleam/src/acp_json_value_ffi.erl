-module(acp_json_value_ffi).
-export([decoder_placeholder/0]).

%% Decoders discard this value whenever errors are present.
decoder_placeholder() -> nil.
