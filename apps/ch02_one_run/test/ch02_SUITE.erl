-module(ch02_SUITE).

-include_lib("stdlib/include/assert.hrl").

-export([all/0, init_per_suite/1, end_per_suite/1]).
-export([tool_stopped/4]).
-export([
    run_is_a_tree/1,
    crashing_tool_fails_one_step/1,
    killed_run_leaves_others_alone/1,
    restarted_run_forgets/1
]).

all() ->
    [
        run_is_a_tree,
        crashing_tool_fails_one_step,
        killed_run_leaves_others_alone,
        restarted_run_forgets
    ].

init_per_suite(Config) ->
    {ok, _} = application:ensure_all_started(gakudan),
    Config.

end_per_suite(_Config) ->
    ok = application:stop(gakudan).

run_is_a_tree(_Config) ->
    {ok, RunSup, RunId, _Script} = ch02:start([{text, ~"hello"}]),
    Ids = lists:sort([Id || {Id, _, _, _} <- supervisor:which_children(RunSup)]),
    ?assertEqual([blackboard, run_statem, stream], Ids),
    ok = gakudan:stop(RunId),
    ?assertNot(is_process_alive(RunSup)).

crashing_tool_fails_one_step(_Config) ->
    {ok, RunSup, RunId, _Script} = ch02:start([
        {tool_use, ~"lookup", #{~"topic" => ~"erlang"}},
        {text, ~"I could not look that up."}
    ]),
    ok = telemetry:attach(
        tool_stop, [gakudan, tool, run, stop], fun ?MODULE:tool_stopped/4, self()
    ),
    {ok, Entries} = ch02:ask(RunId, ~"When was Erlang born?", 5_000),
    ok = telemetry:detach(tool_stop),
    receive
        {tool_stop, Meta} ->
            ?assertMatch(#{outcome := error, reason := {error, {badkey, ~"erlang"}}}, Meta)
    after 1_000 -> ct:fail(no_tool_stop)
    end,
    ?assertEqual(~"I could not look that up.", last_content(Entries)),
    ?assert(is_process_alive(RunSup)),
    ?assertEqual({ok, idle}, gakudan:status(RunId)),
    ok = gakudan:stop(RunId).

killed_run_leaves_others_alone(_Config) ->
    {ok, SupA, RunA, _} = ch02:start([]),
    {ok, SupB, RunB, _} = ch02:start([{text, ~"b"}]),
    kill_run(SupA),
    {ok, Entries} = ch02:ask(RunB, ~"Still there?", 5_000),
    ?assertEqual(~"b", last_content(Entries)),
    ?assert(is_process_alive(SupB)),
    ok = wait_for_run(RunA, 20),
    ok = gakudan:stop(RunA),
    ok = gakudan:stop(RunB).

restarted_run_forgets(_Config) ->
    {ok, Sup, RunId, _} = ch02:start([{text, ~"first"}, {text, ~"second"}]),
    {ok, Before} = ch02:ask(RunId, ~"One", 5_000),
    ?assertEqual([1, 2], seqs(Before)),
    kill_run(Sup),
    ok = wait_for_run(RunId, 20),
    {ok, After} = ch02:ask(RunId, ~"Two", 5_000),
    ?assertEqual([1, 2], seqs(After)),
    ?assertEqual(~"second", last_content(After)),
    ok = gakudan:stop(RunId).

kill_run(RunSup) ->
    {run_statem, Statem, _, _} = lists:keyfind(run_statem, 1, supervisor:which_children(RunSup)),
    Ref = monitor(process, Statem),
    exit(RunSup, kill),
    receive
        {'DOWN', Ref, process, Statem, _} -> ok
    after 1_000 -> ct:fail(statem_survived)
    end.

tool_stopped(_Event, _Measurements, Meta, Pid) ->
    Pid ! {tool_stop, Meta}.

last_content(Entries) ->
    #{content := Content} = lists:last(Entries),
    Content.

seqs(Entries) ->
    [Seq || #{seq := Seq} <- Entries].

wait_for_run(_RunId, 0) ->
    {error, not_restarted};
wait_for_run(RunId, Tries) ->
    case status(RunId) of
        {ok, idle} ->
            ok;
        _ ->
            timer:sleep(50),
            wait_for_run(RunId, Tries - 1)
    end.

%% Between the old run dying and the registry noticing, status/1 can hit a
%% dead pid and exit with noproc instead of returning {error, not_found}.
status(RunId) ->
    try
        gakudan:status(RunId)
    catch
        exit:{noproc, _} -> {error, not_found}
    end.
