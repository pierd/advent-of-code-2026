use aoc_helpers::prelude::*;
use std::collections::HashMap;

struct Day01;

impl Problem for Day01 {
    type Input = VecFromLines<usize>;
    type Part1 = usize;
    type Part2 = usize;

    fn solve_part1(input: &<Self::Input as aoc_helpers::parse::Parse>::Parsed) -> Self::Part1 {
        let mut counts = HashMap::new();
        for id in input {
            *counts.entry(*id).or_default() += 1;
        }
        let mut counts: Vec<(usize, usize)> =
            counts.into_iter().map(|(id, count)| (count, id)).collect();
        counts.sort_unstable();
        counts.reverse();
        counts[0].1 * counts[1].1 * counts[2].1
    }

    fn solve_part2(input: &<Self::Input as aoc_helpers::parse::Parse>::Parsed) -> Self::Part2 {
        let mut counts = HashMap::new();
        for id in input {
            *counts.entry(*id).or_default() += 1;
        }
        let mut counts: Vec<(usize, usize)> =
            counts.into_iter().map(|(id, count)| (count, id)).collect();
        counts.sort_unstable();
        counts[0].1 * counts[1].1 * counts[2].1
    }
}

fn main() {
    solve::<Day01>(advent_of_code_2026::inputs::day01::INPUT);
}
