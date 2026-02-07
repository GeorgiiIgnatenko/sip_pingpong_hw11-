%% Starts Cowboy listener and routes HTTP requests.
-module(sip_http_server).

-behaviour(gen_server).

-export([start_link/0]).
-export([init/1, handle_call/3, handle_cast/2, handle_info/2, terminate/2, code_change/3]).

-define(SERVER, ?MODULE).
-define(LISTENER, sip_http_listener).
-define(PORT, 8080).

start_link() ->
    gen_server:start_link({local, ?SERVER}, ?MODULE, [], []).

init([]) ->
    Dispatch = cowboy_router:compile([
        {'_', [
            {"/api/call/:userid", sip_http_handler, []}
        ]}
    ]),

    {ok, _} = cowboy:start_clear(
        ?LISTENER,
        [{port, ?PORT}],
        #{env => #{dispatch => Dispatch}}
    ),

    io:format("sip_http_server: listening on http://0.0.0.0:~p/api/call/:userid~n", [?PORT]),
    {ok, #{}}.

handle_call(_Request, _From, State) ->
    {reply, ok, State}.

handle_cast(_Msg, State) ->
    {noreply, State}.

handle_info(_Info, State) ->
    {noreply, State}.

terminate(_Reason, _State) ->
    ok = cowboy:stop_listener(?LISTENER),
    ok.

code_change(_OldVsn, State, _Extra) ->
    {ok, State}.
