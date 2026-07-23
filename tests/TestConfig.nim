import unittest, ../src/core/Types, ../src/core/Config

suite "Config":
  test "DefaultConfig":
    let Cfg = DefaultConfig()
    check Cfg.Method    == GET
    check Cfg.Threads   == 10
    check Cfg.Requests  == 100
    check Cfg.Timeout   == 5000
    check Cfg.KeepAlive == true

  test "IsValid passes":
    var Cfg = DefaultConfig()
    Cfg.Target = "http://localhost:9926"
    let (Ok, _) = IsValid(Cfg)
    check Ok

  test "IsValid rejects empty target":
    let (Ok, _) = IsValid(DefaultConfig())
    check not Ok

  test "IsValid rejects bad scheme":
    var Cfg = DefaultConfig()
    Cfg.Target = "ftp://example.com"
    let (Ok, _) = IsValid(Cfg)
    check not Ok

  test "IsValid rejects zero threads":
    var Cfg = DefaultConfig()
    Cfg.Target  = "http://localhost"
    Cfg.Threads = 0
    let (Ok, _) = IsValid(Cfg)
    check not Ok

  test "AddHeader appends":
    var Cfg = DefaultConfig()
    Cfg.AddHeader("X-Token", "abc123")
    check ("X-Token", "abc123") in Cfg.Headers
