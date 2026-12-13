import AdventOfCode2026.CharExt
import AdventOfCode2026.Utils
import Std.Data.HashSet
import Std.Internal.Parsec
open Std Std.Internal.Parsec String

abbrev Digit := Fin 10

partial def Nat.mapDigits (n : Nat) (f : Digit -> Digit) : Nat :=
  if n < 10 then
    f (Fin.ofNat 10 n)
  else
    let d : Digit := Fin.ofNat 10 n -- does n % 10 internally
    (f d) + 10 * Nat.mapDigits (n / 10) f

partial def Nat.reinterpretOct (n : Nat) : Nat :=
  if n < 8 then
    n
  else
    (n / 8).reinterpretOct * 10 + (n % 8)

namespace AdventOfCode2026.Day05

inductive Button where
  | num (value : Digit)
  | mul (value : Digit)
  | div (value : Digit)
  | replace (pattern : Digit) (replacement : Digit)
  | oct
  | backspace
deriving Repr, BEq, Inhabited

instance : ToString Button where
  toString
    | .num v => s!"[{v}]"
    | .mul v => s!"[*{v}]"
    | .div v => s!"[/{v}]"
    | .replace p r => s!"[{p}->{r}]"
    | .oct => "[oct]"
    | .backspace => "[bksp]"

-- very hacky parsing
def Button.parse? (b : String.Slice) : Option Button := do
  match b.copy with
  | "[oct]" => .some .oct
  | "[bksp]" => .some .backspace
  | b =>
    let chars := b.chars.toArray
    match (<- chars[1]?) with
    | '*' => .some (.mul (<- (<- chars[2]?).toDigit?))
    | '/' => .some (.div (<- (<- chars[2]?).toDigit?))
    | c =>
      let first <- c.toDigit?
      match (<- chars[2]?) with
      | '-' =>
        let second <- (<- chars[4]?).toDigit?
        .some (.replace first second)
      | _ => some (.num first)

def Button.parse! (b : String.Slice) : Button :=
  match (Button.parse? b) with
  | some b => b
  | none => panic! s!"Failed to parse button '{b}'"

#guard Button.parse! "[1]" == .num 1
#guard Button.parse! "[*2]" == .mul 2
#guard Button.parse! "[/3]" == .div 3
#guard Button.parse! "[4->5]" == .replace 4 5

def Button.press : Nat -> Button -> Nat
  | 0, num v => v
  | n, num v => n * 10 + v
  | n, mul v => n * v
  | n, div v => n / v
  | n, replace p r => n.mapDigits (fun d => if d == p then r else d)
  | n, oct => n.reinterpretOct
  | n, backspace => n / 10

#guard Button.press 0 (.num 3) == 3
#guard Button.press 3 (.num 3) == 33
#guard Button.press 123 (.mul 9) == 1107
#guard Button.press 118 (.div 7) == 16
#guard Button.press 16 (.div 7) == 2
#guard Button.press 101 (.replace 1 8) == 808
#guard Button.press 0 (.replace 0 8) == 8
#guard Button.press 123 .oct == 173
#guard Button.press 173 .oct == 255
#guard Button.press 26 .backspace == 2
#guard Button.press 2 .backspace == 0

def parse (input : String) : Array Button :=
  input.lines.first?.get!.split Char.isWhitespace
    |>.toArray
    |>.map Button.parse!

def addReachableWithAPress (nums : HashSet Nat) (buttons : Array Button) : HashSet Nat :=
  buttons.foldl (fun acc b => acc.insertMany ((nums.iter.map (Button.press · b)).filter (· < 10000))) ∅

def startState := (∅ : HashSet Nat).insert 0
def stateToArray (nums : HashSet Nat) : Array Nat :=
  nums.iter.toArray.mergeSort
#guard stateToArray startState == #[0]

def part1 (input : String) : Nat :=
  let buttons := parse input
  let pressAll := (addReachableWithAPress · buttons)
  (pressAll <| pressAll <| pressAll startState).toArray.sum

partial def allReachable (nums : HashSet Nat) (buttons : Array Button) : HashSet Nat :=
  let newNums := addReachableWithAPress nums buttons
  if newNums.size == nums.size then
    nums
  else
    allReachable newNums buttons

def part2 (input : String) : Nat :=
  let buttons := parse input
  (allReachable startState buttons).toArray.sum

def run : IO Unit := do
  let input ← readInput 5
  IO.println s!"Part 1: {part1 input}"
  IO.println s!"Part 2: {part2 input}"

def example1 := "[9] [*9] [/2] [1->9] [oct] [bksp]"
def example1Buttons := parse example1
#guard example1Buttons.size == 6
def example1StateAfterAPress := addReachableWithAPress startState example1Buttons
#guard stateToArray example1StateAfterAPress == #[0, 9]
def example1StateAfter2Presses := addReachableWithAPress example1StateAfterAPress example1Buttons
#guard stateToArray example1StateAfter2Presses == #[0, 4, 9, 11, 81, 99]

#guard (part1 example1) == 4268
#guard (part2 example1) == 35332647

-- #eval run

end AdventOfCode2026.Day05
