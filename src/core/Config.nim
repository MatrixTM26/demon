import Types, std/strutils

proc DefaultConfig*(): DemonConfig =
  DemonConfig(
    Target    : "",
    Method    : GET,
    Threads   : 10,
    Requests  : 100,
    Timeout   : 5000,
    Body      : "",
    Headers   : @[("User-Agent", "Demon/1.0")],
    KeepAlive : true,
    Verbose   : false
  )

proc AddHeader*(Cfg: var DemonConfig; Key, Value: string) =
  Cfg.Headers.add((Key, Value))

proc IsValid*(Cfg: DemonConfig): (bool, string) =
  if Cfg.Target.len == 0:
    return (false, "target URL is required")
  if not (Cfg.Target.startsWith("http://") or Cfg.Target.startsWith("https://")):
    return (false, "target must start with http:// or https://")
  if Cfg.Threads < 1 or Cfg.Threads > 1000:
    return (false, "threads must be between 1 and 1000")
  if Cfg.Requests < 1:
    return (false, "requests must be >= 1")
  if Cfg.Timeout < 100:
    return (false, "timeout must be >= 100ms")
  return (true, "")
