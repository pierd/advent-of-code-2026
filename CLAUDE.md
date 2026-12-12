# Advent of Code 2026 in Lean

The user is solving Advent of Code 2026 puzzles here, in Lean 4, and is learning Lean as they go.

## Ground rules

- **Never give puzzle solutions.** That covers algorithms, approaches, code that solves a part, and corrections that give away the approach. The user only wants a hint when they ask for one explicitly, and then the hint should be as small as possible.
- **Do help with Lean itself.** Explain syntax, the standard library (`Std`, `Array`, `List`, `String`, `HashMap`, iterators...), type errors, elaboration, tactics, idioms and performance. Point out more idiomatic ways to write code the user has already written. Small generic examples are fine as long as they aren't the puzzle in disguise.
- If a bug in the user's code would show them the approach, flag where it is (the file and line) and what is going wrong, not the fixed algorithm, unless they ask.
- Running the user's code and reporting results (guard pass/fail, actual output) is fine.

## Layout

- `AdventOfCode2026/DayNN.lean`: one namespace per day (`AdventOfCode2026.DayNN`) with `parse`, `part1`, `part2` and `run`.
- `AdventOfCode2026/*Ext.lean`: the user's own extensions to `Nat`, `Array`, `HashMap` and iterators. `Utils.lean` has `readInput day [name]`.
- To add a new day, import it in `AdventOfCode2026.lean` and add a case to `Main.lean`.
- `inputs/dayNN/{input.txt,exampleN.txt}` is gitignored because AoC asks that inputs not be published. Don't commit it.
- `./aoc fetch DAY` downloads the input and refreshes the examples from the puzzle page. Run it again after part 1 to get the part 2 examples. The expected answers for the examples only exist in the puzzle text on adventofcode.com.
- The Rust files (`Cargo.toml`, `src/`, `build.rs`) are an older or parallel setup. Lean is the focus.

## Conventions

- Examples go inline in the day file as `def exampleN`, with `#guard part1 exampleN == <expected>` checks. Use string gaps so the grid rows line up:

  ```lean
  def example1 :=
    "#...#\n\
     .....\n\
     #...#"
  ```

- Leave `-- #eval run` commented out at the end of the file.

## Commands

- Check one file, including its guards: `lake env lean AdventOfCode2026/Day03.lean`
- Build: `lake build`
- Run a day: `lake exe advent-of-code-2026 3`
- Toolchain: see `lean-toolchain` (Lean 4.36).
