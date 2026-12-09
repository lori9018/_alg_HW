/-!
# 核心資料結構:de Bruijn 索引的 λ 項

不用變數名稱,而用「往外數幾層 λ」的數字表示變數。
例如 `λx. λy. x` 寫成 `lam (lam (var 1))`。
好處:α-等價(改名字)自動變成「結構相等」,不必處理變數捕獲 (capture)。
-/

namespace Lambda

inductive Term where
  | var (idx : Nat)
  | lam (body : Term)
  | app (fn arg : Term)
  deriving Repr, DecidableEq, Inhabited

namespace Term

/-- `shift d c t`:把 `t` 中 **自由**變數(索引 ≥ c)的索引加上 `d`。 -/
def shift (d : Int) (c : Nat) : Term → Term
  | var k   => if k < c then var k else var ((k : Int) + d).toNat
  | lam b   => lam (shift d (c + 1) b)
  | app f a => app (shift d c f) (shift d c a)

/-- `subst j s t`:把 `t` 中的變數 `j` 換成 `s`。進入 λ 時,`j` 與 `s` 的索引都要 +1。 -/
def subst (j : Nat) (s : Term) : Term → Term
  | var k   => if k = j then s else var k
  | lam b   => lam (subst (j + 1) (shift 1 0 s) b)
  | app f a => app (subst j s f) (subst j s a)

/-- β-規約:`(λ. body) arg ⟶ body[0 := arg]`。 -/
def beta (body arg : Term) : Term :=
  shift (-1) 0 (subst 0 (shift 1 0 arg) body)

/-- 項的大小(節點數)。 -/
def size : Term → Nat
  | var _   => 1
  | lam b   => size b + 1
  | app f a => size f + size a + 1

/-- 在 `c` 層 λ 底下,是否所有變數都被綁定? -/
def closedAt (c : Nat) : Term → Bool
  | var k   => decide (k < c)
  | lam b   => closedAt (c + 1) b
  | app f a => closedAt c f && closedAt c a

def isClosed (t : Term) : Bool := closedAt 0 t

end Term
end Lambda
