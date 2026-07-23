type
  HttpMethod* = enum
    GET  = "GET"
    POST = "POST"
    PUT  = "PUT"
    DELETE = "DELETE"
    HEAD = "HEAD"

  StrikeConfig* = object
    Target*:      string
    Method*:      HttpMethod
    Threads*:     int
    Requests*:    int
    Timeout*:     int
    Body*:        string
    Headers*:     seq[(string, string)]
    KeepAlive*:   bool
    Verbose*:     bool

  RequestResult* = object
    StatusCode*:  int
    Latency*:     float
    BytesRecv*:   int
    Success*:     bool
    Error*:       string

  StrikeReport* = object
    TotalRequests*:  int
    Successful*:     int
    Failed*:         int
    TotalBytes*:     int
    MinLatency*:     float
    MaxLatency*:     float
    AvgLatency*:     float
    ReqPerSec*:      float
    ElapsedSec*:     float
    StatusCodes*:    seq[(int, int)]
