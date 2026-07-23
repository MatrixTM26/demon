import Types, std/[asyncdispatch, asynchttpserver, httpclient, times, strutils, uri]

proc BuildClient*(Cfg: StrikeConfig): AsyncHttpClient =
  let Client = newAsyncHttpClient(
    userAgent = "NimStrike/1.0",
    maxRedirects = 3
  )
  Client.timeout = Cfg.Timeout
  for (K, V) in Cfg.Headers:
    Client.headers[K] = V
  Client

proc ExecuteRequest*(Cfg: StrikeConfig): Future[RequestResult] {.async.} =
  var Res = RequestResult()
  let T0  = epochTime()

  try:
    let Client = BuildClient(Cfg)
    defer: Client.close()

    let Response =
      case Cfg.Method
      of GET:
        await Client.get(Cfg.Target)
      of POST:
        await Client.post(Cfg.Target, body = Cfg.Body)
      of PUT:
        await Client.put(Cfg.Target, body = Cfg.Body)
      of DELETE:
        await Client.delete(Cfg.Target)
      of HEAD:
        await Client.head(Cfg.Target)

    let Body = await Response.body
    Res.StatusCode = Response.status.split(' ')[0].parseInt()
    Res.BytesRecv  = Body.len
    Res.Success    = Res.StatusCode in 200..399
    Res.Latency    = (epochTime() - T0) * 1000.0

  except CatchableError as E:
    Res.Success  = false
    Res.Error    = E.msg
    Res.Latency  = (epochTime() - T0) * 1000.0

  Res

proc RunBatch*(Cfg: StrikeConfig; BatchSize: int): Future[seq[RequestResult]] {.async.} =
  var Futures = newSeq[Future[RequestResult]](BatchSize)
  for I in 0 ..< BatchSize:
    Futures[I] = ExecuteRequest(Cfg)
  await all(Futures)
