import
  ../core/Types,
  ../core/Config,
  ../utils/Ansi,
  std/[strutils, strformat]

proc PrintUsage*() =
  echo &"""
{B("USAGE")}
    demon [options] <url>

{B("OPTIONS")}
    -m  --method    GET POST PUT DELETE HEAD   [GET]
    -n  --requests  total requests             [100]
    -c  --threads   concurrent threads         [10]
    -t  --timeout   timeout per request ms     [5000]
    -b  --body      request body
    -H  --header    Key:Value (repeatable)
    -v  --verbose   per-request log
        --no-ka     disable keep-alive
    -h  --help      show this help

{B("EXAMPLES")}
    demon -n 500 -c 50 https://example.com
    demon -m POST -b '{{\"k\":\"v\"}}' -H "Content-Type:application/json" https://api.example.com
    demon -n 1000 -c 100 -t 3000 http://localhost:9926/health
"""

proc ParseArgs*(Args: seq[string]): (DemonConfig, bool) =
  var
    Cfg = DefaultConfig()
    I   = 0
    Ok  = true

  if Args.len == 0:
    PrintUsage()
    return (Cfg, false)

  while I < Args.len:
    let Arg = Args[I]

    case Arg
    of "-h", "--help":
      PrintUsage()
      return (Cfg, false)

    of "-m", "--method":
      inc I
      if I >= Args.len: echo Err("--method requires a value"); Ok = false; break
      case Args[I].toUpperAscii()
      of "GET"    : Cfg.Method = GET
      of "POST"   : Cfg.Method = POST
      of "PUT"    : Cfg.Method = PUT
      of "DELETE" : Cfg.Method = DELETE
      of "HEAD"   : Cfg.Method = HEAD
      else        : echo Err(&"unknown method: {Args[I]}"); Ok = false; break

    of "-n", "--requests":
      inc I
      if I >= Args.len: echo Err("--requests requires a value"); Ok = false; break
      try    : Cfg.Requests = Args[I].parseInt()
      except : echo Err("--requests must be an integer"); Ok = false; break

    of "-c", "--threads":
      inc I
      if I >= Args.len: echo Err("--threads requires a value"); Ok = false; break
      try    : Cfg.Threads = Args[I].parseInt()
      except : echo Err("--threads must be an integer"); Ok = false; break

    of "-t", "--timeout":
      inc I
      if I >= Args.len: echo Err("--timeout requires a value"); Ok = false; break
      try    : Cfg.Timeout = Args[I].parseInt()
      except : echo Err("--timeout must be an integer"); Ok = false; break

    of "-b", "--body":
      inc I
      if I >= Args.len: echo Err("--body requires a value"); Ok = false; break
      Cfg.Body = Args[I]

    of "-H", "--header":
      inc I
      if I >= Args.len: echo Err("--header requires a value"); Ok = false; break
      let Parts = Args[I].split(':', 1)
      if Parts.len != 2:
        echo Err("header format must be Key:Value"); Ok = false; break
      Cfg.AddHeader(Parts[0].strip(), Parts[1].strip())

    of "-v", "--verbose" : Cfg.Verbose   = true
    of "--no-ka"         : Cfg.KeepAlive = false

    else:
      if Arg.startsWith("-"):
        echo Err(&"unknown option: {Arg}"); Ok = false; break
      else:
        Cfg.Target = Arg

    inc I

  (Cfg, Ok)
