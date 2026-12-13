import AdventOfCode2026

open AdventOfCode2026

def main (args : List String) : IO UInt32 := do
  match args with
  | ["1"] => Day01.run; return 0
  | ["2"] => Day02.run; return 0
  | ["3"] => Day03.run; return 0
  | ["4"] => Day04.run; return 0
  | ["5"] => Day05.run; return 0
  | _ =>
    IO.eprintln "usage: lake exe advent-of-code-2026 <day>"
    return 1
