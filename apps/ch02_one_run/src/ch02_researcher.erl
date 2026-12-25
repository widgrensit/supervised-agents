-module(ch02_researcher).
-moduledoc "An agent that looks things up with one tool.".

-behaviour(gakudan_agent).

-export([id/0, system_prompt/0, tools/0, model/0]).

id() -> ch02_researcher.

system_prompt() ->
    ~"You answer questions. Use the lookup tool when you need a fact.".

tools() -> [ch02_lookup].

model() -> ~"claude-sonnet-5-5".
