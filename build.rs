//! Generates `$OUT_DIR/inputs.rs`: one module per downloaded day, e.g.
//!
//! ```ignore
//! pub mod day03 {
//!     pub const INPUT: &str = include_str!(".../inputs/day03/input.txt");
//!     pub const EXAMPLE1: &str = include_str!(".../inputs/day03/example1.txt");
//!     pub const EXAMPLES: &[&str] = &[EXAMPLE1];
//! }
//! ```

use std::{env, fs, path::Path};

fn main() {
    let root = Path::new(&env::var("CARGO_MANIFEST_DIR").unwrap()).join("inputs");
    // A directory here makes cargo rerun this script when anything inside changes.
    println!("cargo::rerun-if-changed={}", root.display());

    let mut days: Vec<_> = fs::read_dir(&root)
        .into_iter()
        .flatten()
        .flatten()
        .map(|e| e.path())
        .filter(|p| p.is_dir())
        .filter(|p| p.file_name().unwrap().to_string_lossy().starts_with("day"))
        .collect();
    days.sort();

    let mut out = String::new();
    for dir in days {
        let name = dir.file_name().unwrap().to_string_lossy().into_owned();
        out += &format!("pub mod {name} {{\n");

        let input = dir.join("input.txt");
        if input.exists() {
            out += &format!("    pub const INPUT: &str = include_str!({:?});\n", input);
        }

        let mut examples: Vec<(u32, _)> = fs::read_dir(&dir)
            .unwrap()
            .flatten()
            .filter_map(|e| {
                let file = e.file_name().to_string_lossy().into_owned();
                let n = file
                    .strip_prefix("example")?
                    .strip_suffix(".txt")?
                    .parse()
                    .ok()?;
                Some((n, e.path()))
            })
            .collect();
        examples.sort();

        for (n, path) in &examples {
            out += &format!("    pub const EXAMPLE{n}: &str = include_str!({path:?});\n");
        }
        let all: Vec<_> = examples
            .iter()
            .map(|(n, _)| format!("EXAMPLE{n}"))
            .collect();
        out += &format!(
            "    pub const EXAMPLES: &[&str] = &[{}];\n}}\n",
            all.join(", ")
        );
    }

    fs::write(
        Path::new(&env::var("OUT_DIR").unwrap()).join("inputs.rs"),
        out,
    )
    .unwrap();
}
