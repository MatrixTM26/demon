const
  Reset*   = "\e[0m"
  Bold*    = "\e[1m"
  Dim*     = "\e[2m"
  Red*     = "\e[31m"
  Green*   = "\e[32m"
  Yellow*  = "\e[33m"
  Blue*    = "\e[34m"
  Magenta* = "\e[35m"
  Cyan*    = "\e[36m"
  White*   = "\e[37m"
  BgRed*   = "\e[41m"
  BgGreen* = "\e[42m"

proc C*(Text: string; Color: string): string =
  Color & Text & Reset

proc B*(Text: string): string =
  Bold & Text & Reset

proc Err*(Text: string): string =
  Red & "[!] " & Text & Reset

proc Ok*(Text: string): string =
  Green & "[+] " & Text & Reset

proc Info*(Text: string): string =
  Cyan & "[*] " & Text & Reset

proc Warn*(Text: string): string =
  Yellow & "[~] " & Text & Reset
