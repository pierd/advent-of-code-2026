use aoc_helpers::prelude::*;

#[derive(Debug, PartialEq, Eq, Clone, Copy)]
struct Color(usize);
impl core::convert::TryFrom<char> for Color {
    type Error = String;

    fn try_from(value: char) -> Result<Self, Self::Error> {
        match value {
            'r' => Ok(Self(0)),
            'o' => Ok(Self(1)),
            'y' => Ok(Self(2)),
            'g' => Ok(Self(3)),
            'b' => Ok(Self(4)),
            'v' => Ok(Self(5)),
            c => Err(format!("Wrong color: {:?}", c)),
        }
    }
}

struct Day02;

fn travel_dist(from: usize, to: usize) -> usize {
    if from == to {
        6
    } else if from < to {
        to - from
    } else {
        6 + to - from
    }
}

impl Problem for Day02 {
    type Input = RowsOfChars<Color>;
    type Part1 = usize;
    type Part2 = usize;

    fn solve_part1(input: &<Self::Input as aoc_helpers::parse::Parse>::Parsed) -> Self::Part1 {
        let mut position = Color::try_from('r').unwrap().0;
        let mut distance = 0;
        for instr in &input[0] {
            let instr = instr.0;
            let travel = travel_dist(position, instr);
            distance += travel;
            position = instr;
        }
        distance
    }

    fn solve_part2(input: &<Self::Input as aoc_helpers::parse::Parse>::Parsed) -> Self::Part2 {
        let mut counts = [0; 6];
        for instr in &input[0] {
            counts[instr.0] += 1;
        }
        let mut position = Color::try_from('r').unwrap().0;
        let mut distance = 0;
        while counts.iter().any(|count| *count > 0) {
            let mut best = position;
            while counts[best] == 0 {
                // next best position is (position - 1)
                best = (6 + best - 1) % 6;
            }
            if best != position {
                distance += travel_dist(position, best);
                counts[best] -= 1;
            }
            if counts[best] > 0 {
                distance += counts[best] * 6;
                counts[best] = 0;
            }
            position = best;
        }
        distance
    }
}

fn main() {
    solve::<Day02>(advent_of_code_2026::inputs::day02::INPUT);
}

#[cfg(test)]
mod tests {
    use super::*;
    use aoc_helpers::parse::Parse;

    fn part1(input: &'static str) -> usize {
        Day02::solve_part1(&RowsOfChars::<Color>::parse(input).unwrap())
    }

    fn part2(input: &'static str) -> usize {
        Day02::solve_part2(&RowsOfChars::<Color>::parse(input).unwrap())
    }

    #[test]
    fn part1_trivial() {
        assert_eq!(part1("r"), 6);
        assert_eq!(part1("o"), 1);
        assert_eq!(part1("y"), 2);
    }

    #[test]
    fn part1_examples() {
        assert_eq!(part1("roygbv"), 11);
        assert_eq!(part1("vbgyor"), 30);
        assert_eq!(part1("vvvvvv"), 35);
    }

    #[test]
    fn part2_examples() {
        assert_eq!(part2("rybryb"), 32);
        assert_eq!(part2("vrvbvg"), 33);
        assert_eq!(part2("groovyyoyo"), 55);
        assert_eq!(part2("roygbvroygbvroygbv"), 103);
    }
}
