import Lambda.Syntax

/-!
# 內建函式庫(Prelude)

每一行都是用我們自己的 parser 解析的 λ-calculus 原始碼。
後面的定義可以使用前面的名字。
-/

namespace Lambda

def preludeSource : List String := [
  r"id     = \x. x",
  r"const  = \x y. x",
  r"flip   = \f x y. f y x",
  r"compose = \f g x. f (g x)",
  -- Church booleans
  r"true   = \t f. t",
  r"false  = \t f. f",
  r"not    = \p. p false true",
  r"and    = \p q. p q p",
  r"or     = \p q. p p q",
  r"if     = \p a b. p a b",
  -- Church numerals
  r"succ   = \n f x. f (n f x)",
  r"plus   = \m n f x. m f (n f x)",
  r"mult   = \m n f. m (n f)",
  r"pow    = \m n. n m",
  r"pred   = \n f x. n (\g h. h (g f)) (\u. x) (\u. u)",
  r"sub    = \m n. n pred m",
  r"isZero = \n. n (\x. false) true",
  r"leq    = \m n. isZero (sub m n)",
  r"eq     = \m n. and (leq m n) (leq n m)",
  -- Pairs
  r"pair   = \a b f. f a b",
  r"fst    = \p. p true",
  r"snd    = \p. p false",
  -- Fixed-point combinators & recursion
  r"Y      = \f. (\x. f (x x)) (\x. f (x x))",
  r"Z      = \f. (\x. f (\v. x x v)) (\x. f (\v. x x v))",
  r"fact   = Y (\self n. if (isZero n) 1 (mult n (self (pred n))))",
  r"fib    = Y (\self n. if (leq n 1) n (plus (self (pred n)) (self (sub n 2))))",
  -- Famous terms
  r"S      = \x y z. x z (y z)",
  r"K      = \x y. x",
  r"I      = \x. x",
  r"omega  = (\x. x x) (\x. x x)"
]

def loadPrelude : Except String Env :=
  preludeSource.foldlM (init := ([] : Env)) fun env line => do
    match ← parseStmt line with
    | .define x t => return (x, ← t.toTerm env []) :: env
    | .expr _     => throw s!"prelude line is not a definition: {line}"

end Lambda
