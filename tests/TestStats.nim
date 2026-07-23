import unittest, ../src/core/Types, ../src/core/Stats

suite "Stats":
  test "BuildReport empty":
    let Report = BuildReport(@[], 1.0)
    check Report.TotalRequests == 0
    check Report.Successful    == 0
    check Report.Failed        == 0

  test "BuildReport success only":
    let Results = @[
      RequestResult(Success: true,  StatusCode: 200, Latency: 100.0, BytesRecv: 512),
      RequestResult(Success: true,  StatusCode: 200, Latency: 200.0, BytesRecv: 256),
      RequestResult(Success: true,  StatusCode: 201, Latency:  50.0, BytesRecv: 128)
    ]
    let Report = BuildReport(Results, 1.0)
    check Report.TotalRequests == 3
    check Report.Successful    == 3
    check Report.Failed        == 0
    check Report.MinLatency    == 50.0
    check Report.MaxLatency    == 200.0
    check Report.TotalBytes    == 896

  test "BuildReport mixed":
    let Results = @[
      RequestResult(Success: true,  StatusCode: 200, Latency: 80.0, BytesRecv: 100),
      RequestResult(Success: false, StatusCode: 500, Latency: 10.0, BytesRecv: 0),
      RequestResult(Success: false, StatusCode:   0, Latency: 5.0,  BytesRecv: 0)
    ]
    let Report = BuildReport(Results, 2.0)
    check Report.Successful == 1
    check Report.Failed     == 2
    check Report.ReqPerSec  == 1.5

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
