import Types, std/[algorithm, math, tables]

proc BuildReport*(Results: seq[RequestResult]; ElapsedSec: float): StrikeReport =
  var
    Report      = StrikeReport()
    Latencies   = newSeq[float]()
    CodeCount   = initTable[int, int]()
    TotalBytes  = 0

  Report.TotalRequests = Results.len
  Report.ElapsedSec    = ElapsedSec

  for R in Results:
    if R.Success:
      inc Report.Successful
      Latencies.add(R.Latency)
      TotalBytes += R.BytesRecv
    else:
      inc Report.Failed

    let Code = if R.StatusCode == 0: 0 else: R.StatusCode
    CodeCount[Code] = CodeCount.getOrDefault(Code, 0) + 1

  Report.TotalBytes = TotalBytes

  if Latencies.len > 0:
    Latencies.sort()
    Report.MinLatency = Latencies[0]
    Report.MaxLatency = Latencies[^1]
    var Sum = 0.0
    for L in Latencies:
      Sum += L
    Report.AvgLatency = Sum / float(Latencies.len)

  if ElapsedSec > 0.0:
    Report.ReqPerSec = float(Report.TotalRequests) / ElapsedSec

  for Code, Count in CodeCount.pairs:
    Report.StatusCodes.add((Code, Count))

  Report.StatusCodes.sort(proc(A, B: (int, int)): int = cmp(A[0], B[0]))
  Report

proc Percentile*(Results: seq[RequestResult]; P: float): float =
  var Latencies = newSeq[float]()
  for R in Results:
    if R.Success:
      Latencies.add(R.Latency)
  if Latencies.len == 0:
    return 0.0
  Latencies.sort()
  let Idx = int(ceil(P / 100.0 * float(Latencies.len))) - 1
  Latencies[max(0, min(Idx, Latencies.len - 1))]
