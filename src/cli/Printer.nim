import
  ../core/Types,
  ../core/Stats,
  ../utils/Ansi,
  ../utils/Format,
  std/[strformat, sequtils]

const Banner = """

    ██████╗ ███████╗███╗   ███╗ ██████╗ ███╗   ██╗
    ██╔══██╗██╔════╝████╗ ████║██╔═══██╗████╗  ██║
    ██║  ██║█████╗  ██╔████╔██║██║   ██║██╔██╗ ██║
    ██║  ██║██╔══╝  ██║╚██╔╝██║██║   ██║██║╚██╗██║
    ██████╔╝███████╗██║ ╚═╝ ██║╚██████╔╝██║ ╚████║
    ╚═════╝ ╚══════╝╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝

"""

proc PrintBanner*() =
  echo C(Banner, Red)
  echo C("    HTTP Stress Testing Tool   v1.0.0   by 0xTM7", Dim)
  echo ""

proc PrintConfig*(Cfg: DemonConfig) =
  echo B(C("    TARGET", Cyan))
  echo &"    {C(\"url\", Dim)}       {Cfg.Target}"
  echo &"    {C(\"method\", Dim)}    {$Cfg.Method}"
  echo &"    {C(\"requests\", Dim)}  {Cfg.Requests}"
  echo &"    {C(\"threads\", Dim)}   {Cfg.Threads}"
  echo &"    {C(\"timeout\", Dim)}   {Cfg.Timeout}ms"
  if Cfg.Body.len > 0:
    let Preview = if Cfg.Body.len > 48: Cfg.Body[0..47] & "..." else: Cfg.Body
    echo &"    {C(\"body\", Dim)}      {Preview}"
  echo ""

proc PrintProgress*(Done, Total: int; Results: seq[RequestResult]) =
  let Succ = Results.filterIt(it.Success).len
  let Fail = Done - Succ
  let Bar  = ProgressBar(Done, Total, 28)
  let Pct  = if Total == 0: 0 else: int(float(Done) / float(Total) * 100)
  stdout.write &"\r    {C(Bar, Red)}  {Pct}%  {C($Succ, Green)} ok  {C($Fail, Red)} err"
  stdout.flushFile()

proc PrintReport*(Report: DemonReport; Results: seq[RequestResult]) =
  echo ""
  echo ""

  let SuccPct =
    if Report.TotalRequests > 0:
      float(Report.Successful) / float(Report.TotalRequests) * 100.0
    else: 0.0

  echo B(C("    RESULTS", Magenta))
  echo &"    {PadRight(\"total\", 14)} {Report.TotalRequests}"
  echo &"    {PadRight(\"success\", 14)} {C($Report.Successful, Green)}  {SuccPct:.1f}%"
  echo &"    {PadRight(\"failed\", 14)} {C($Report.Failed, if Report.Failed > 0: Red else: Green)}"
  echo &"    {PadRight(\"throughput\", 14)} {C(FmtRate(Report.ReqPerSec), Yellow)}"
  echo &"    {PadRight(\"data recv\", 14)} {FmtBytes(Report.TotalBytes)}"
  echo &"    {PadRight(\"elapsed\", 14)} {FmtMs(Report.ElapsedSec * 1000.0)}"
  echo ""

  echo B(C("    LATENCY", Magenta))
  echo &"    {PadRight(\"min\", 14)} {FmtMs(Report.MinLatency)}"
  echo &"    {PadRight(\"avg\", 14)} {FmtMs(Report.AvgLatency)}"
  echo &"    {PadRight(\"max\", 14)} {FmtMs(Report.MaxLatency)}"
  echo &"    {PadRight(\"p50\", 14)} {FmtMs(Percentile(Results, 50))}"
  echo &"    {PadRight(\"p90\", 14)} {FmtMs(Percentile(Results, 90))}"
  echo &"    {PadRight(\"p99\", 14)} {FmtMs(Percentile(Results, 99))}"
  echo ""

  echo B(C("    STATUS", Magenta))
  for (Code, Count) in Report.StatusCodes:
    let CodeStr = if Code == 0: "ERR" else: $Code
    let Color   =
      if Code in 200..299 : Green
      elif Code in 300..399: Yellow
      else                : Red
    echo &"    {PadRight(C(CodeStr, Color), 24)} {Count}"
  echo ""

proc PrintVerbose*(Results: seq[RequestResult]) =
  echo B(C("    VERBOSE", Blue))
  for I, R in Results:
    let Status = if R.Success: C($R.StatusCode, Green) else: C("ERR", Red)
    echo &"    [{I+1:04d}]  {Status}  {FmtMs(R.Latency)}  {FmtBytes(R.BytesRecv)}"
    if not R.Success and R.Error.len > 0:
      echo &"           {C(R.Error, Dim)}"
  echo ""
