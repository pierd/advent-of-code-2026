namespace Nat

def dist (n : Nat) (m : Nat) := (n - m) + (m - n)

#guard dist 1 5 == 4
#guard dist 5 1 == 4

theorem dist_comm : dist a b = dist b a := by
  simp only [dist, Nat.add_comm]

end Nat
