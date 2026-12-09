import Lambda.Term

/-!
# Church 編碼(Lean 端的輔助函式)

在 Lean 裡直接建構 / 解碼 Church numeral 與 Church boolean。
-/

namespace Lambda
namespace Church

/-- `f (f (... (f x)))`,`f = var 1`、`x = var 0`。 -/
def body : Nat → Term
  | 0     => .var 0
  | n + 1 => .app (.var 1) (body n)

/-- Church numeral:`n = λf. λx. f^n x` -/
def num (n : Nat) : Term := .lam (.lam (body n))

def tru : Term := .lam (.lam (.var 1))
def fls : Term := .lam (.lam (.var 0))

def decodeBody : Term → Option Nat
  | .var 0           => some 0
  | .app (.var 1) t  => (decodeBody t).map (· + 1)
  | _                => none

/-- 若項恰好是某個 Church numeral,回傳其數值。 -/
def decodeNat? : Term → Option Nat
  | .lam (.lam b) => decodeBody b
  | _             => none

end Church
end Lambda
