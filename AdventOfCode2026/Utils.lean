namespace AdventOfCode2026

/-- Path of a puzzle file, e.g. `inputPath 1 "example1"` = `inputs/day01/example1.txt`. -/
def inputPath (day : Nat) (name : String := "input") : System.FilePath :=
  let dd := if day < 10 then s!"0{day}" else toString day
  "inputs" / s!"day{dd}" / s!"{name}.txt"

/-- Read a puzzle file for `day`; defaults to the real input. -/
def readInput (day : Nat) (name : String := "input") : IO String :=
  IO.FS.readFile (inputPath day name)

end AdventOfCode2026
