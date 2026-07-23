import Types, HttpClient, std/[asyncdispatch, times, math]

type
  ProgressCallback* = proc(Done, Total: int; Results: seq[RequestResult]) {.gcsafe.}

proc RunStrike*(
  Cfg:      StrikeConfig;
  OnProg:   ProgressCallback = nil
): seq[RequestResult] =
  var
    AllResults  = newSeq[RequestResult]()
    Done        = 0
    Total       = Cfg.Requests
    BatchSize   = Cfg.Threads

  proc RunAsync() {.async.} =
    while Done < Total:
      let Remaining  = Total - Done
      let ThisBatch  = min(BatchSize, Remaining)
      let Batch      = await RunBatch(Cfg, ThisBatch)

      for R in Batch:
        AllResults.add(R)

      Done += ThisBatch
      if OnProg != nil:
        OnProg(Done, Total, AllResults)

  waitFor RunAsync()
  AllResults

proc RunStrikeWithReport*(
  Cfg:    StrikeConfig;
  OnProg: ProgressCallback = nil
): (seq[RequestResult], StrikeReport) =
  import Stats
  let T0      = epochTime()
  let Results = RunStrike(Cfg, OnProg)
  let Elapsed = epochTime() - T0
  let Report  = BuildReport(Results, Elapsed)
  (Results, Report)
