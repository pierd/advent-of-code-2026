import AdventOfCode2026.Utils

namespace AdventOfCode2026.Day04

inductive Color where
  | red
  | orange
  | yellow
  | green
  | blue
  | violet
deriving Repr, BEq, Inhabited

instance : ToString Color where
  toString
    | .red => "r"
    | .orange => "o"
    | .yellow => "y"
    | .green => "g"
    | .blue => "b"
    | .violet => "v"

def Color.parse! : Char -> Color
  | 'r' => .red
  | 'o' => .orange
  | 'y' => .yellow
  | 'g' => .green
  | 'b' => .blue
  | 'v' => .violet
  | c => panic! s!"Unknown color code '{c}'"

abbrev Barcode := Array (Option Color)

def Barcode.parse! (line : String.Slice) : Barcode :=
  line.chars.filter (!·.isWhitespace)
    |>.toArray.map (
      fun
        | '?' => none
        | c => some (Color.parse! c)
    )

def parse (input : String) : Array Barcode :=
  (input.lines.map Barcode.parse!).toArray

def printableWithNInstructions (b : Barcode) (n : Nat) (hn: 0 < n) : Bool := Id.run do
  let mut instr := Vector.replicate n (none : Option Color)
  for (c, idx) in b.zipIdx do
    let instrIdx := idx % n
    have: instrIdx < n := Nat.mod_lt idx hn
    match c, instr[instrIdx] with
      | none, _ => continue
      | some c, none => instr := instr.set instrIdx (some c)
      | some c, some x => if c != x then return false
  true

def minInstructions (b : Barcode) : Nat :=
  Array.range' 1 (b.size - 1) -- 1 .. b.size-1
    |>.find? (fun n => if hn : 0 < n then printableWithNInstructions b n hn else false)
    |>.getD b.size  -- if not found then just the length of the barcode

#guard Array.range' 1 4 == #[1, 2, 3, 4]

def part1 (input : String) : Nat :=
  (parse input).map minInstructions |>.sum

def part2 (input : String) : Nat :=
  minInstructions <| (parse input).foldl Array.append ∅

def run : IO Unit := do
  let input ← readInput 4
  IO.println s!"Part 1: {part1 input}"
  IO.println s!"Part 2: {part2 input}"

def example1 :=
  "rgbrgbrgbr\n\
   ?rv\n\
   o??v???y\n\
   ??bg?v??\n\
   ??b?????\n\
   ???"

def example1Barcodes := parse example1
#guard example1Barcodes.size == 6

#guard minInstructions (Barcode.parse! "rgbrgbrgbr") == 3
#guard minInstructions (Barcode.parse! "?rv") == 2
#guard minInstructions (Barcode.parse! "o??v???y") == 5
#guard minInstructions (Barcode.parse! "??bg?v??") == 4
#guard minInstructions (Barcode.parse! "??b?????") == 1
#guard minInstructions (Barcode.parse! "???") == 1

#guard (part1 example1) == 16

def example2 :=
  "rro??\n\
   ?g\n\
   ?g???\n\
   ??r?????\n\
   ??g?\n\
   ??\n\
   yy?v?o\n\
   ???v\n\
   b?g??\n\
   ?y??v?or\n\
   ????r?o\n\
   ??\n\
   ?????\n\
   ?r??v?r"

#guard (part2 example2) == 16

-- #eval run

end AdventOfCode2026.Day04
