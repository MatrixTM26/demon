# Demon

Async HTTP stress testing and benchmarking tool written in Nim.

## Build

```bash
nimble build -d:release
```

add `-d:ssl` to enable https requests

```bash
nimble build -d:release -d:ssl
```

## Test

```bash
nimble test
```

## Usage

```
demon [options] <url>

OPTIONS
    -m  --method    GET POST PUT DELETE HEAD   [GET]
    -n  --requests  total requests             [100]
    -c  --threads   concurrent threads         [10]
    -t  --timeout   timeout per request ms     [5000]
    -b  --body      request body
    -H  --header    Key:Value (repeatable)
    -v  --verbose   per-request log
        --no-ka     disable keep-alive
    -h  --help      show this help
```

## Examples

```bash
demon -n 500 -c 50 https://example.com

demon -m POST \
    -b '{"user":"test"}' \
    -H "Content-Type:application/json" \
    http://tomcat7war.duckdns.org:9926/api/login

demon -n 1000 -c 100 -t 3000 -v http://localhost:9926/health
```

## Credit

- **Author:** [MatrixTM26](https://github.com/MatrixTM26)
- **License:** [AGPL-V3](./LICENSE)

## Contact

[COSTACT](mailto:anonymous.matrixtm26.dev@gmail.com)

<p align="center">Copyright &copy;2023-2026 MatrixTM26 &middot; All Rights Reserved</p>