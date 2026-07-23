import unittest, ../src/core/Types, ../src/core/Stats

suite "Stats":
  test "BuildReport empty":
    let R = BuildReport(@[], 1.0)
    check R.TotalRequests == 0
    check R.Successful    == 0
    check R.Failed        == 0

  test "BuildReport all success":
    let Results = @[
      RequestResult(Success: true, StatusCode: 200, Latency: 100.0, BytesRecv: 512),
      RequestResult(Success: true, StatusCode: 200, Latency: 200.0, BytesRecv: 256),
      RequestResult(Success: true, StatusCode: 201, Latency:  50.0, BytesRecv: 128)
    ]
    let R = BuildReport(Results, 1.0)
    check R.TotalRequests == 3
    check R.Successful    == 3
    check R.Failed        == 0
    check R.MinLatency    == 50.0
    check R.MaxLatency    == 200.0
    check R.TotalBytes    == 896

  test "BuildReport mixed":
    let Results = @[
      RequestResult(Success: true,  StatusCode: 200, Latency: 80.0, BytesRecv: 100),
      RequestResult(Success: false, StatusCode: 500, Latency: 10.0, BytesRecv: 0),
      RequestResult(Success: false, StatusCode:   0, Latency:  5.0, BytesRecv: 0)
    ]
    let R = BuildReport(Results, 2.0)
    check R.Successful == 1
    check R.Failed     == 2
    check R.ReqPerSec  == 1.5

  test "Percentile p50":
    let Results = @[
      RequestResult(Success: true, Latency: 10.0),
      RequestResult(Success: true, Latency: 20.0),
      RequestResult(Success: true, Latency: 30.0),
      RequestResult(Success: true, Latency: 40.0),
      RequestResult(Success: true, Latency: 50.0)
    ]
    let P50 = Percentile(Results, 50.0)
    check P50 >= 25.0 and P50 <= 35.0
