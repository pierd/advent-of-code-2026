namespace Currying

def f (a : Nat) (b : Nat) (c: Nat) : Nat := a + b + c
def g (a : Nat) (b : Nat) : Nat -> Nat := (a + b + ·)
def h (a : Nat) : Nat -> Nat -> Nat := (a + · + ·)
def i : Nat -> Nat -> Nat -> Nat := (· + · + ·)

theorem f_g_equivalence : f = g := by rfl
theorem g_h_equivalence : g = h := by rfl
theorem h_i_equivalence : h = i := by rfl

end Currying

-- -- --

namespace Matching


end Matching

-- -- --

structure Pos where
  succ ::
  pred : Nat

def Pos.one: Pos := { pred := 0 }

instance : One Pos where
  one := Pos.one

def Pos.plus : Pos -> Pos -> Pos
  | { pred := n }, { pred := k } => { pred := n + k}

instance : Add Pos where
  add := Pos.plus

-- -- --

inductive Even where
  | zero
  | succ ( n : Even )
deriving BEq

def Even.toNat : Even -> Nat
  | zero => 0
  | succ ( n ) => 2 + n.toNat

instance : ToString Even where
  toString := fun e => s!"{e.toNat}"

#guard ToString.toString Even.zero == "0"
#guard ToString.toString (Even.succ Even.zero) == "2"

instance : OfNat Even 0 where
  ofNat := Even.zero

instance [OfNat Even n] : OfNat Even (n + 2) where
  ofNat := Even.succ (OfNat.ofNat n)

#guard (0 : Even) == Even.zero
#guard (2 : Even) == Even.succ Even.zero

-- max recursion limit
#guard (254 : Even) != 0

-- -- --

#guard [some 1, some 2, some 3].mapM id == some [1, 2, 3]
#guard [some 1, none, some 3].mapM id == none

#guard (some 1).mapM (fun _ => none) == (none : Option (Option Nat))

-- -- --

inductive Maybe (α : Type u) where
  | none
  | some (val : α)
deriving BEq

def Maybe.map (f : α -> β) : Maybe α -> Maybe β
  | .none => .none
  | .some val => .some (f val)

#guard Maybe.none.map (· + 2) == Maybe.none
#guard (Maybe.some 2).map (· + 2) == Maybe.some 4
