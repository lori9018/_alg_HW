import Lambda.Term

/-!
# 歸約:Normal-order(最左最外)策略

Normal-order 是「只要有 normal form 就一定找得到」的策略。
-/

namespace Lambda
namespace Term

/-- 做一步 normal-order β-歸約;若已是 normal form 則回傳 `none`。 -/
def step? : Term → Option Term
  | app (lam b) a => some (beta b a)
  | app f a =>
      match step? f with
      | some f' => some (app f' a)
      | none    => (step? a).map (app f)
  | lam b => (step? b).map lam
  | var _ => none

def isNormal (t : Term) : Bool := (step? t).isNone

structure Outcome where
  term  : Term
  steps : Nat
  /-- `true` 表示已到 normal form;`false` 表示 fuel 用完。 -/
  done  : Bool

/-- 最多做 `fuel` 步。 -/
def run (fuel : Nat) (t : Term) : Outcome :=
  go fuel t 0
where
  go : Nat → Term → Nat → Outcome
    | 0, t, k => { term := t, steps := k, done := isNormal t }
    | n + 1, t, k =>
        match step? t with
        | none    => { term := t, steps := k, done := true }
        | some t' => go n t' (k + 1)

def eval (fuel : Nat) (t : Term) : Option Term :=
  let o := run fuel t
  if o.done then some o.term else none

/-- 列出歸約過程(最多 `fuel` 步)。 -/
def trace : Nat → Term → List Term
  | 0, t => [t]
  | n + 1, t =>
      match step? t with
      | none    => [t]
      | some t' => t :: trace n t'

end Term
end Lambda
