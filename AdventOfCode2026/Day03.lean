import AdventOfCode2026.Utils

namespace AdventOfCode2026.Day03

inductive Field where
  | empty
  | tree
deriving Repr, BEq, Inhabited

abbrev Map := Array (Array Field)

structure Coords where
  row : Nat
  column : Nat
deriving Repr, BEq, Inhabited

structure CoordsVec where
  dRow : Int
  dColumn : Int
deriving Repr, BEq, Inhabited

def CoordsVec.fromEdge (first : Coords) (second : Coords) : CoordsVec :=
  {
    dRow := (second.row : Int) - (first.row : Int),
    dColumn := (second.column : Int) - (first.column : Int),
  }

def CoordsVec.rotate (v : CoordsVec) (times : Nat := 1) : CoordsVec :=
  match times with
  | 0 => v
  | n + 1 => { dRow := v.dColumn, dColumn := -v.dRow : CoordsVec }.rotate n

#guard { dRow := 1, dColumn := 2 : CoordsVec}.rotate == { dRow := 2, dColumn := -1 : CoordsVec}

theorem CoordsVec.rotate_four (v : CoordsVec) : v.rotate 4 = v := by
  simp [CoordsVec.rotate, Int.neg_neg]

def Coords.addVec (o : Coords) (v : CoordsVec) : Option Coords := do
  let row ← o.row + v.dRow |>.toNat?
  let column ← o.column + v.dColumn |>.toNat?
  return { row, column }

def Coords.square (origin : Coords) (side : Nat) : List Coords :=
  [
    origin,
    { origin with column := origin.column + side },
    { origin with row := origin.row + side },
    { row := origin.row + side, column := origin.column + side },
  ]

def Coords.squareByEdge (first : Coords) (second : Coords) : Option (List Coords) :=
  let v := CoordsVec.fromEdge first second
  [0, 1, 2, 3].foldlM (
    fun coords count =>
      let point := coords.getLast!.addVec (v.rotate count)
      point.map (coords.concat ·)
  ) [first]

def Map.getByCoordsD (m: Map) (coords : Coords) (default : Field) : Field :=
  m[coords.row]?.map (fun row => row.getD coords.column default) |>.getD default

def Map.isTree (map : Map) (coords : Coords) : Bool :=
  map.getByCoordsD coords .empty == .tree

def Map.isTreeSquare (map : Map) (x : Coords) (side : Nat) : Bool :=
  x.square side |>.all (fun coords => map.isTree coords)

def Field.parse! (value : Char) : Field :=
  match value with
  | '.' => empty
  | '#' => tree
  | _ => panic! s!"Unknown field '{value}'"

def parse (input : String) : Map :=
  input.lines.map (
    fun line =>
      line.chars.filter (!·.isWhitespace)
        |>.toArray.map Field.parse!
  )
    |>.toArray

def findTreesInRow (map : Map) (row : Nat) : Array Coords :=
  map[row]?.getD ∅
    |>.zipIdx.filter (·.fst == .tree)
    |>.map ({ row := row, column := ·.snd })

def countSquaresFromRow (map : Map) (row : Nat) : Nat :=
  let treeCoords := findTreesInRow map row
  treeCoords.zipIdx.map (fun (origin, idx) =>
    treeCoords.drop (idx + 1)
      |>.map (fun second => map.isTreeSquare origin (second.column - origin.column) |>.toNat)
      |>.sum
  ) |>.sum

def part1 (input : String) : Nat :=
  let map := parse input
  (Array.range map.size).map (countSquaresFromRow map) |>.sum

def Map.findTrees (map : Map) : Array Coords :=
  map.zipIdx.flatMap (
    fun (row, rowIdx) =>
      row.zipIdx.filter (·.fst == .tree)
      |>.map ({ row := rowIdx, column := ·.snd })
  )

def Map.isTreeSquareByEdge (map : Map) (first : Coords) (second : Coords) : Bool :=
  first.squareByEdge second |>.map (·.all map.isTree) |>.getD false

def part2 (input : String) : Nat :=
  let map := parse input
  let treeCoords := map.findTrees
  treeCoords.zipIdx.map (
    fun (first, idx) =>
      treeCoords.drop (idx + 1)
        |>.map (fun second => map.isTreeSquareByEdge first second |>.toNat)
        |>.sum
  ) |>.sum / 2 -- "/2" because we count squares twice

def run : IO Unit := do
  let input ← readInput 3
  IO.println s!"Part 1: {part1 input}"
  IO.println s!"Part 2: {part2 input}"

def example1 :=
  "#...#\n\
   .....\n\
   .....\n\
   .....\n\
   #...#"

#guard (parse example1).findTrees.size == 4

def example2 :=
  ".#..#\n\
   .....\n\
   .....\n\
   .#..#\n\
   ....."

def example3 :=
  ".....\n\
   .....\n\
   .##..\n\
   .##..\n\
   ....."

def example4 :=
  "#.###\n\
   .##.#\n\
   ##.##\n\
   .#.#.\n\
   .##.#"

def example5 :=
  "#..#\n\
   .##.\n\
   .##.\n\
   #..#"

def example6 :=
  "#...#\n\
   .....\n\
   ..#.#\n\
   .....\n\
   #.#.#"

def example7 :=
  "#...#..\n\
   .......\n\
   ..#...#\n\
   .......\n\
   #...#..\n\
   .......\n\
   ..#...#"

def example8 :=
  ".##..\n\
   .##.#\n\
   .....\n\
   #.##.\n\
   ..##."

def example9 :=
  "#.#.#\n\
   .....\n\
   #.#.#\n\
   .....\n\
   #.#.#"

def example10 :=
  "#####\n\
   #####\n\
   #####\n\
   #####\n\
   #####"

#guard part1 example1 == 1
#guard part1 example2 == 1
#guard part1 example3 == 1
#guard part1 example4 == 1
#guard part1 example5 == 2
#guard part1 example6 == 2
#guard part1 example7 == 2
#guard part1 example8 == 2
#guard part1 example9 == 5
#guard part1 example10 == 30

def example12 :=
  ".#...\n\
   ....#\n\
   .....\n\
   #....\n\
   ...#."

def example13 :=
  "..#..\n\
   .....\n\
   #...#\n\
   .....\n\
   ..#.."

def example14 :=
  "....#..\n\
   .......\n\
   #......\n\
   .......\n\
   ......#\n\
   .......\n\
   ..#...."

def example15 :=
  "#..#..#\n\
   .......\n\
   .......\n\
   #..#..#\n\
   .......\n\
   .......\n\
   #..#..#"

def example16 :=
  "..#....\n\
   ....#..\n\
   .#....#\n\
   ...#...\n\
   #....#.\n\
   ..#....\n\
   ....#.."

def example18 :=
  "#######\n\
   #######\n\
   #######\n\
   #######\n\
   #######\n\
   #######\n\
   #######"

-- example11 and example17 on the puzzle page repeat example1 and example4
#guard part2 example1 == 1
#guard part2 example12 == 1
#guard part2 example13 == 1
#guard part2 example14 == 1
#guard part2 example15 == 6
#guard part2 example16 == 6
#guard part2 example4 == 5
#guard part2 example18 == 196

-- #eval run

end AdventOfCode2026.Day03
