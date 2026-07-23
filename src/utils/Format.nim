import std/[strformat, strutils, math]

proc FmtMs*(Ms: float): string =
  if Ms < 1.0        : &"{Ms * 1000.0:.2f}us"
  elif Ms < 1000.0   : &"{Ms:.2f}ms"
  else               : &"{Ms / 1000.0:.2f}s"

proc FmtBytes*(Bytes: int): string =
  let F = float(Bytes)
  if F < 1024.0              : &"{Bytes}B"
  elif F < 1048576.0         : &"{F / 1024.0:.1f}KB"
  elif F < 1073741824.0      : &"{F / 1048576.0:.1f}MB"
  else                       : &"{F / 1073741824.0:.2f}GB"

proc FmtRate*(Rps: float): string =
  if Rps < 1000.0 : &"{Rps:.1f} req/s"
  else            : &"{Rps / 1000.0:.2f}k req/s"

proc ProgressBar*(Done, Total, Width: int): string =
  let Pct    = if Total == 0: 0.0 else: float(Done) / float(Total)
  let Filled = int(Pct * float(Width))
  "█".repeat(Filled) & "░".repeat(Width - Filled)

proc PadRight*(S: string; N: int): string =
  if S.len >= N: S else: S & " ".repeat(N - S.len)
