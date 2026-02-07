%% Cowboy handler for GET /api/call/:userid.
-module(sip_http_handler).

-export([init/2]).

init(Req0, State) ->
    Method = cowboy_req:method(Req0),
    Req =
        case Method of
            <<"GET">> ->
                handle_get_call(Req0);
            _ ->
                cowboy_req:reply(405, #{<<"content-type">> => <<"text/plain">>}, <<"Method Not Allowed\n">>, Req0)
        end,
    {ok, Req, State}.

handle_get_call(Req0) ->
    UserId = cowboy_req:binding(userid, Req0),
    case sip_target_store:get_target(UserId) of
        {ok, TargetUri} ->
            ok = sip_client:call(TargetUri),
            cowboy_req:reply(
                200,
                #{<<"content-type">> => <<"text/plain">>},
                <<"Calling SIP target\n">>,
                Req0
            );
        {error, not_found} ->
            cowboy_req:reply(
                404,
                #{<<"content-type">> => <<"text/plain">>},
                <<"No SIP target for userid\n">>,
                Req0
            )
    end.
