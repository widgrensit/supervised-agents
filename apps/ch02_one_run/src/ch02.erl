-module(ch02).
-moduledoc """
Start a run of the researcher agent against a scripted model, so the
examples run offline and give the same result every time.
""".

-export([start/1, ask/3]).

-spec start([term()]) -> {ok, pid(), gakudan:run_id(), pid()}.
start(Script) ->
    {ok, ScriptPid} = gakudan_llm_stub_script:start_link(Script),
    {ok, RunSup, RunId} = gakudan:start_run(#{
        agents => [ch02_researcher],
        router => {gakudan_router_round_robin, #{}},
        llm => {gakudan_llm_stub, #{script_owner => ScriptPid}},
        max_turns => 1
    }),
    {ok, RunSup, RunId, ScriptPid}.

-spec ask(gakudan:run_id(), binary(), timeout()) -> {ok, [map()]} | {error, term()}.
ask(RunId, Question, Timeout) ->
    ok = gakudan:send(RunId, Question),
    gakudan:await(RunId, Timeout).
