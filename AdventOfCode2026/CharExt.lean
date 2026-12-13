namespace Char

def toDigit? (c : Char): Option (Fin 10) :=
  if c.isDigit then
    some <| Fin.ofNat 10 (c.toNat - '0'.toNat)
  else
    none

def toDigit! : Char -> Fin 10 := (·.toDigit?.get!)
def toDigitD : Char -> Fin 10 -> Fin 10 := (·.toDigit?.getD ·)

end Char
