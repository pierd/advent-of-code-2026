import AdventOfCode2026.Utils
import AdventOfCode2026.HashMapExt

open Std

namespace AdventOfCode2026.Day01

def parse (input : String) : List Nat :=
  input.splitToList Char.isWhitespace
    |>.filter (!·.isEmpty)
    |>.map (·.toNat!)

def solve (cmp : Nat -> Nat -> Bool) (input : String) : Nat :=
  HashMap.ofCounts (parse input)
    |>.toArray
    |>.mergeSort (fun a b => cmp a.2 b.2)
    |>.take 3
    |>.foldl (fun acc (n, _) => acc * n) 1

def part1 := solve (· >= ·)
def part2 := solve (· <= ·)

def run : IO Unit := do
  let input ← readInput 1
  IO.println s!"Part 1: {part1 input}"
  IO.println s!"Part 2: {part2 input}"

def example1 := "57 57 55 57 76 78 57 45 43 78 43 76 43 78 57 45 57 76 43 43 76"
#guard part1 example1 == 186276
#guard part2 example1 == 193050

-- #eval run

end AdventOfCode2026.Day01
