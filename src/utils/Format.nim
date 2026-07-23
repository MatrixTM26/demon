import std/[strformat, strutils, math]

proc FmtMs*(Ms: float): string =
  if Ms < 1.0:
    &"{Ms * 1000.0:.2f}µs"
  elif Ms < 1000.0:
    &"{Ms:.2f}ms"
  else:
    &"{Ms / 1000.0:.2f}s"

proc FmtBytes*(Bytes: int): string =
  let F = float(Bytes)
  if F < 1024:
    &"{Bytes}B"
  elif F < 1024 * 1024:
    &"{F / 1024.0:.1f}KB"
  elif F < 1024 * 1024 * 1024:
    &"{F / (1024.0 * 1024.0):.1f}MB"
  else:
    &"{F / (1024.0 * 1024.0 * 1024.0):.2f}GB"

proc FmtRate*(Rps: float): string =
  if Rps < 1000:
    &"{Rps:.1f} req/s"
  else:
    &"{Rps / 1000.0:.2f}k req/s"

proc ProgressBar*(Done, Total: int; Width: int = 30): string =
  let Pct   = if Total == 0: 0.0 else: float(Done) / float(Total)
  let Filled = int(Pct * float(Width))
  let Bar    = "█".repeat(Filled) & "░".repeat(Width - Filled)
  &"[{Bar}] {int(Pct * 100)}%"

proc PadRight*(S: string; N: int): string =
  if S.len >= N: S
  else: S & " ".repeat(N - S.len)

proc PadLeft*(S: string; N: int): string =
  if S.len >= N: S
  else: " ".repeat(N - S.len) & S
