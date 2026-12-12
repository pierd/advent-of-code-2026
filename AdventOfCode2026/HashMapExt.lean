import Std.Data.HashMap
import Std.Data.Iterators

namespace Std.HashMap

def ofCounts [BEq α] [Hashable α] [ForIn Id ρ α] (xs : ρ) : HashMap α Nat :=
  Id.run do
    let mut counts : HashMap _ _:= ∅
    for x in xs do
      counts := counts.insert x ((counts.getD x 0) + 1)
    counts

#guard ofCounts ([] : List Nat) == {}
#guard ofCounts [1] == HashMap.ofList [(1, 1)]
#guard ofCounts [1, 1, 2] == HashMap.ofList [(1, 2), (2, 1)]

-- ofCounts is equivalent for a collection and that collection's iterator
theorem ofCounts_iter [BEq α] [Hashable α] (xs : List α) :
    ofCounts xs = ofCounts xs.iter := by
  simp [ofCounts, ← Iter.foldl_toList]
  -- simp only [ofCounts, List.forIn_pure_yield_eq_foldl, pure_bind,
  --            Iter.forIn_pure_yield_eq_fold, ← Iter.foldl_toList,
  --            List.toList_iter]

end Std.HashMap
