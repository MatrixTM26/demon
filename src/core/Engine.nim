import Types, Stats, HttpClient, std/[asyncdispatch, times]

type
  ProgressCallback* = proc(Done, Total: int; Results: seq[RequestResult]) {.gcsafe.}

proc RunDemon*(Cfg: DemonConfig; OnProg: ProgressCallback = nil): seq[RequestResult] =
  var
    All  = newSeq[RequestResult]()
    Done = 0

  proc RunAsync() {.async.} =
    while Done < Cfg.Requests:
      let ThisBatch = min(Cfg.Threads, Cfg.Requests - Done)
      let Batch     = await RunBatch(Cfg, ThisBatch)
      for R in Batch: All.add(R)
      Done += ThisBatch
      if OnProg != nil: OnProg(Done, Cfg.Requests, All)

  waitFor RunAsync()
  All

proc RunWithReport*(
  Cfg    : DemonConfig;
  OnProg : ProgressCallback = nil
): (seq[RequestResult], DemonReport) =
  let T0      = epochTime()
  let Results = RunDemon(Cfg, OnProg)
  let Elapsed = epochTime() - T0
  (Results, BuildReport(Results, Elapsed))
