import Types

proc DefaultConfig*(): StrikeConfig =
  StrikeConfig(
    Target:    "",
    Method:    GET,
    Threads:   10,
    Requests:  100,
    Timeout:   5000,
    Body:      "",
    Headers:   @[("User-Agent", "NimStrike/1.0")],
    KeepAlive: true,
    Verbose:   false
  )

proc AddHeader*(cfg: var StrikeConfig; Key, Value: string) =
  cfg.Headers.add((Key, Value))

proc IsValid*(cfg: StrikeConfig): (bool, string) =
  if cfg.Target.len == 0:
    return (false, "target URL is required")
  if not (cfg.Target.startsWith("http://") or cfg.Target.startsWith("https://")):
    return (false, "target must start with http:// or https://")
  if cfg.Threads < 1 or cfg.Threads > 1000:
    return (false, "threads must be between 1 and 1000")
  if cfg.Requests < 1:
    return (false, "requests must be >= 1")
  if cfg.Timeout < 100:
    return (false, "timeout must be >= 100ms")
  return (true, "")
