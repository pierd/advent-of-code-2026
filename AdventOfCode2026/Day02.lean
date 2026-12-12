import AdventOfCode2026.Utils
import AdventOfCode2026.HashMapExt
open Std

namespace AdventOfCode2026.Day02

abbrev Color := Fin 6
abbrev ColorCounts := HashMap Color Nat

def Color.parse! (value : Char) : Color :=
  match value with
  | 'r' => 0
  | 'o' => 1
  | 'y' => 2
  | 'g' => 3
  | 'b' => 4
  | 'v' => 5
  | _ => panic! s!"Unknown color '{value}'"

def parse (input : String) : List Color :=
  input.chars.filter (!·.isWhitespace)
    |>.map Color.parse!
    |>.toList

def travelDist (start : Color) (finish : Color) : Nat :=
  if start == finish then
    6
  else if start < finish then
    finish.val - start.val
  else
    6 + finish.val - start.val

structure Robot where
  position : Color := 0
  distance : Nat := 0

def part1 (input : String) : Nat :=
  parse input
    |>.foldl
      (fun r instr => {
        distance := r.distance + travelDist r.position instr,
        position := instr,
      })
      ({} : Robot)
    |>.distance

structure CombinedInstruction where
  color : Color
  count : Nat
  distance : Nat

def popBestInstruction (counts : ColorCounts) (position : Color) : Option (ColorCounts × CombinedInstruction) :=
  counts.iter.map
    (fun (color, count) =>
      {
        color,
        count,
        distance := travelDist position color,
        : CombinedInstruction
      })
    |>.fold
      (fun best combined =>
        if best.elim 0 (·.distance) < combined.distance then
          some combined
        else
          best)
      none
    |>.map (fun b => ((counts.erase b.color), b))

partial def solvePart2 (counts : ColorCounts) (robot : Robot) : Nat :=
  match (popBestInstruction counts robot.position) with
  | none => robot.distance
  | some (newCounts, best) =>
    solvePart2
      newCounts
      {
        position := best.color,
        distance :=
          robot.distance +
          if robot.position == best.color then
            best.count * 6
          else
            best.distance + (best.count - 1) * 6
      }

def part2 (input : String) : Nat :=
  let counts := HashMap.ofCounts (parse input)
  solvePart2 counts {}

def run : IO Unit := do
  let input ← readInput 2
  IO.println s!"Part 1: {part1 input}"
  IO.println s!"Part 2: {part2 input}"

#guard part1 "r" == 6
#guard part1 "o" == 1
#guard part1 "y" == 2

#guard part1 "roygbv" == 11
#guard part1 "vbgyor" == 30
#guard part1 "vvvvvv" == 35

#guard part2 "rybryb" == 32
#guard part2 "vrvbvg" == 33
#guard part2 "groovyyoyo" == 55
#guard part2 "roygbvroygbvroygbv" == 103

-- #eval run

end AdventOfCode2026.Day02
