import
  ../core/Types,
  ../core/Stats,
  ../utils/Ansi,
  ../utils/Format,
  std/[strformat, strutils]

const
  BannerText = """
  ███╗   ██╗██╗███╗   ███╗███████╗████████╗██████╗ ██╗██╗  ██╗███████╗
  ████╗  ██║██║████╗ ████║██╔════╝╚══██╔══╝██╔══██╗██║██║ ██╔╝██╔════╝
  ██╔██╗ ██║██║██╔████╔██║███████╗   ██║   ██████╔╝██║█████╔╝ █████╗
  ██║╚██╗██║██║██║╚██╔╝██║╚════██║   ██║   ██╔══██╗██║██╔═██╗ ██╔══╝
  ██║ ╚████║██║██║ ╚═╝ ██║███████║   ██║   ██║  ██║██║██║  ██╗███████╗
  ╚═╝  ╚═══╝╚═╝╚═╝     ╚═╝╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═╝╚═╝  ╚═╝╚══════╝"""

proc PrintBanner*() =
  echo C(BannerText, Cyan)
  echo C("  HTTP Stress Testing Tool  |  v1.0.0  |  by 0xTM7", Dim)
  echo ""

proc PrintConfig*(Cfg: StrikeConfig) =
  echo B(C("  TARGET CONFIG", Blue))
  echo C("  ─────────────────────────────────────────", Dim)
  echo &"  {C(\"URL\", Dim)}      {Cfg.Target}"
  echo &"  {C(\"Method\", Dim)}   {$Cfg.Method}"
  echo &"  {C(\"Threads\", Dim)}  {Cfg.Threads}"
  echo &"  {C(\"Requests\", Dim)} {Cfg.Requests}"
  echo &"  {C(\"Timeout\", Dim)}  {Cfg.Timeout}ms"
  if Cfg.Body.len > 0:
    let Preview = if Cfg.Body.len > 40: Cfg.Body[0..39] & "..." else: Cfg.Body
    echo &"  {C(\"Body\", Dim)}     {Preview}"
  echo ""

proc PrintProgress*(Done, Total: int; Results: seq[RequestResult]) =
  let Bar = ProgressBar(Done, Total)
  let Succ = Results.filterIt(it.Success).len
  let Fail = Done - Succ
  stdout.write &"\r  {C(Bar, Cyan)}  {C($Succ, Green)}/{C($Fail, Red)}"
  stdout.flushFile()

proc PrintReport*(Report: StrikeReport; Results: seq[RequestResult]) =
  echo ""
  echo ""
  echo B(C("  STRIKE REPORT", Magenta))
  echo C("  ─────────────────────────────────────────", Dim)

  let SuccPct = if Report.TotalRequests > 0:
    float(Report.Successful) / float(Report.TotalRequests) * 100.0
    else: 0.0

  echo &"  {PadRight(\"Total\", 16)} {Report.TotalRequests}"
  echo &"  {PadRight(\"Successful\", 16)} {C($Report.Successful, Green)} ({SuccPct:.1f}%)"
  echo &"  {PadRight(\"Failed\", 16)} {C($Report.Failed, if Report.Failed > 0: Red else: Green)}"
  echo ""
  echo &"  {PadRight(\"Throughput\", 16)} {C(FmtRate(Report.ReqPerSec), Yellow)}"
  echo &"  {PadRight(\"Data Recv\", 16)} {FmtBytes(Report.TotalBytes)}"
  echo &"  {PadRight(\"Duration\", 16)} {FmtMs(Report.ElapsedSec * 1000.0)}"
  echo ""
  echo B(C("  LATENCY", Magenta))
  echo C("  ─────────────────────────────────────────", Dim)
  echo &"  {PadRight(\"Min\", 16)} {FmtMs(Report.MinLatency)}"
  echo &"  {PadRight(\"Avg\", 16)} {FmtMs(Report.AvgLatency)}"
  echo &"  {PadRight(\"Max\", 16)} {FmtMs(Report.MaxLatency)}"
  echo &"  {PadRight(\"p50\", 16)} {FmtMs(Percentile(Results, 50))}"
  echo &"  {PadRight(\"p90\", 16)} {FmtMs(Percentile(Results, 90))}"
  echo &"  {PadRight(\"p99\", 16)} {FmtMs(Percentile(Results, 99))}"
  echo ""
  echo B(C("  STATUS CODES", Magenta))
  echo C("  ─────────────────────────────────────────", Dim)
  for (Code, Count) in Report.StatusCodes:
    let CodeStr = if Code == 0: "ERR" else: $Code
    let Color   = if Code in 200..299: Green
                  elif Code in 300..399: Yellow
                  elif Code == 0: Red
                  else: Red
    echo &"  {PadRight(C(CodeStr, Color), 26)} {Count}"
  echo ""
