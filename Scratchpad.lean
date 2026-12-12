structure Pos where
  succ ::
  pred : Nat

def Pos.one: Pos := { pred := 0 }

instance : One Pos where
  one := Pos.one

def Pos.plus (n : Pos) (k : Pos) : Pos :=
  match n.pred, k.pred with
  | n, k => { pred := n + k}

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

-- -- --
