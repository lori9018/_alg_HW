import Lambda.Reduce

/-!
# 幾個小定理(Lean 的證明助理功能)

示範:不只「跑得出來」,還能「證明它對」。
-/

namespace Lambda
namespace Term

/-- shift 0 什麼都不做。 -/
theorem shift_zero (c : Nat) (t : Term) : shift 0 c t = t := by
  induction t generalizing c with
  | var k =>
    by_cases h : k < c <;> simp [shift, h]
  | lam b ih => simp [shift, ih]
  | app f a ihf iha => simp [shift, ihf, iha]

/-- 變數已經是 normal form。 -/
theorem step_var (k : Nat) : step? (var k) = none := rfl

/-- 沒有 β-redex 的 `λ` 體,step 等於在體內 step。 -/
theorem step_lam (b : Term) : step? (lam b) = (step? b).map lam := rfl

/-- 一個具體的 β-規約:`(λx. x) y ⟶ y`。 -/
example : step? (app (lam (var 0)) (var 7)) = some (var 7) := by decide

/-- K 組合子:`K a b ⟶ a`(a、b 為自由變數時)。 -/
example :
    eval 10 (app (app (lam (lam (var 1))) (var 5)) (var 6)) = some (var 5) := by decide

/-- 封閉性在 `size` 上是正的。 -/
theorem size_pos (t : Term) : 0 < size t := by
  cases t <;> simp [size] <;> omega

end Term
end Lambda
