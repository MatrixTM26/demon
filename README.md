# NimStrike

Async HTTP stress testing and benchmarking tool written in Nim.

## Build

```bash
nimble build -d:release
```

## Run Tests

```bash
nimble test
```

## Usage

```
nimstrike [options] <url>

OPTIONS
  -m, --method <method>     HTTP method: GET POST PUT DELETE HEAD  [GET]
  -n, --requests <n>        Total number of requests               [100]
  -c, --threads <n>         Concurrent threads                     [10]
  -t, --timeout <ms>        Timeout per request in ms              [5000]
  -b, --body <data>         Request body (for POST/PUT)
  -H, --header <K:V>        Add custom header (repeatable)
  -v, --verbose             Show per-request details
      --no-keepalive        Disable keep-alive
  -h, --help                Show this help
```

## Examples

```bash
nimstrike -n 500 -c 50 https://example.com

nimstrike -m POST \
  -b '{"user":"test"}' \
  -H "Content-Type:application/json" \
  http://tomcat7war.duckdns.org:9926/api/login

nimstrike -n 1000 -c 100 -t 3000 -v http://localhost:9926/health
```

## Output

```
  STRIKE REPORT
  ─────────────────────────────────────────
  Total            1000
  Successful       998 (99.8%)
  Failed           2

  Throughput       312.4 req/s
  Data Recv        4.2MB
  Duration         3.20s

  LATENCY
  ─────────────────────────────────────────
  Min              12.30ms
  Avg              31.80ms
  Max              420.10ms
  p50              28.40ms
  p90              68.20ms
  p99              198.60ms

  STATUS CODES
  ─────────────────────────────────────────
  200              998
  500              2
```

## Project Structure

```
NimStrike/
├── NimStrike.nimble
├── README.md
├── src/
│   ├── nimstrike.nim        # Entry point
│   ├── core/
│   │   ├── Types.nim        # Domain types
│   │   ├── Config.nim       # Config builder & validation
│   │   ├── HttpClient.nim   # Async request executor
│   │   ├── Engine.nim       # Strike runner
│   │   └── Stats.nim        # Result aggregation
│   ├── cli/
│   │   ├── ArgParser.nim    # CLI argument parsing
│   │   └── Printer.nim      # Terminal output
│   └── utils/
│       ├── Ansi.nim         # Terminal colors
│       └── Format.nim       # Number/unit formatting
└── tests/
    ├── TestConfig.nim
    └── TestStats.nim
```
