%% Stores SIP target URIs by userid in ETS and serves them to HTTP handler.
-module(sip_target_store).

-behaviour(gen_server).

-export([start_link/0, set_target/2, get_target/1]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2, code_change/3]).

-define(SERVER, ?MODULE).
-define(TABLE, sip_targets).

start_link() ->
    gen_server:start_link({local, ?SERVER}, ?MODULE, [], []).

set_target(UserId, TargetUri) ->
    gen_server:cast(?SERVER, {set_target, UserId, TargetUri}).

get_target(UserId) ->
    gen_server:call(?SERVER, {get_target, UserId}).

init([]) ->
    _Table = ets:new(?TABLE, [named_table, protected, set, {read_concurrency, true}]),
    {ok, #{}}.

handle_call({get_target, UserId}, _From, State) ->
    case ets:lookup(?TABLE, UserId) of
        [{_UserId, TargetUri}] ->
            {reply, {ok, TargetUri}, State};
        [] ->
            {reply, {error, not_found}, State}
    end;
handle_call(_Request, _From, State) ->
    {reply, {error, bad_request}, State}.

handle_cast({set_target, UserId, TargetUri}, State) ->
    true = ets:insert(?TABLE, {UserId, TargetUri}),
    io:format("sip_target_store: stored target URI for user ~p: ~p~n", [UserId, TargetUri]),
    {noreply, State};
handle_cast(_Msg, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    ok.

code_change(_OldVsn, State, _Extra) ->
    {ok, State}.
