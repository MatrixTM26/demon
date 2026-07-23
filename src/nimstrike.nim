import
  core/Types,
  core/Config,
  core/Engine,
  core/Stats,
  cli/ArgParser,
  cli/Printer,
  utils/Ansi,
  std/[os, strformat]

when isMainModule:
  PrintBanner()

  let (Cfg, ParseOk) = ParseArgs(commandLineParams())
  if not ParseOk:
    quit(1)

  let (Valid, ErrMsg) = IsValid(Cfg)
  if not Valid:
    echo Err(ErrMsg)
    quit(1)

  PrintConfig(Cfg)
  echo Info(&"Starting strike: {Cfg.Requests} requests @ {Cfg.Threads} threads")
  echo ""

  proc OnProgress(Done, Total: int; Results: seq[RequestResult]) {.gcsafe.} =
    PrintProgress(Done, Total, Results)

  let (Results, Report) = RunStrikeWithReport(Cfg, OnProgress)

  PrintReport(Report, Results)

  if Cfg.Verbose:
    echo B(C("  VERBOSE LOG", Blue))
    echo C("  ─────────────────────────────────────────", Dim)
    for I, R in Results:
      let Status = if R.Success: C($R.StatusCode, Green) else: C("ERR", Red)
      echo &"  [{I+1:04d}] {Status}  {FmtMs(R.Latency)}  {FmtBytes(R.BytesRecv)}"
      if not R.Success and R.Error.len > 0:
        echo &"         {C(R.Error, Dim)}"
    echo ""

  let ExitCode = if Report.Failed == Report.TotalRequests: 1 else: 0
  quit(ExitCode)
