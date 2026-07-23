import
  core/Types,
  core/Config,
  core/Engine,
  cli/ArgParser,
  cli/Printer,
  utils/Ansi,
  std/[os, strformat]

when isMainModule:
  PrintBanner()

  let (Cfg, ParseOk) = ParseArgs(commandLineParams())
  if not ParseOk: quit(1)

  let (Valid, ErrMsg) = IsValid(Cfg)
  if not Valid:
    echo Err(ErrMsg)
    quit(1)

  PrintConfig(Cfg)
  echo Info(&"launching {Cfg.Requests} requests across {Cfg.Threads} threads")
  echo ""

  proc OnProgress(Done, Total: int; Results: seq[RequestResult]) {.gcsafe.} =
    PrintProgress(Done, Total, Results)

  let (Results, Report) = RunWithReport(Cfg, OnProgress)

  PrintReport(Report, Results)

  if Cfg.Verbose:
    PrintVerbose(Results)

  quit(if Report.Failed == Report.TotalRequests: 1 else: 0)
