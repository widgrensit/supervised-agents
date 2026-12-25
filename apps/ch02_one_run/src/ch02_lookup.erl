-module(ch02_lookup).
-moduledoc "A tool with a bug: it crashes on topics it does not know.".

-behaviour(gakudan_tool).

-export([spec/0, run/1]).

spec() ->
    #{
        name => ~"lookup",
        description => ~"Look up a fact about a topic.",
        input_schema => #{
            type => object,
            properties => #{topic => #{type => string}},
            required => [topic]
        }
    }.

run(#{~"topic" := Topic}) ->
    {ok, maps:get(Topic, facts())}.

facts() ->
    #{~"otp" => ~"OTP was released as open source in 1998."}.
