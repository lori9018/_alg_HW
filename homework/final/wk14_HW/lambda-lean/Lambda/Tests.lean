import Lambda.Interp

/-!
# 測試:`#guard` 在編譯 (lake build) 時就會執行,失敗則 build 失敗。
-/

namespace Lambda.Tests
open Lambda

private def env : Env :=
  match loadPrelude with
  | .ok e    => e
  | .error _ => []

private def nat (s : String) : Option Nat := Interp.evalNat? env 200000 s
private def same (a b : String) : Bool :=
  match Interp.evalExpr env 200000 a, Interp.evalExpr env 200000 b with
  | .ok x, .ok y => x == y
  | _, _         => false

-- Prelude 載入成功
#guard (match loadPrelude with | .ok _ => true | .error _ => false)

-- Parser / printer
#guard (match Interp.parseExpr env r"\x y. x" with
        | .ok t => t.pp == "λx. λy. x"
        | .error _ => false)
#guard (match Interp.parseExpr env r"(\x. x x) (\x. x x)" with
        | .ok t => t.pp == "(λx. x x) (λx. x x)"
        | .error _ => false)

-- α-等價:改名字不影響結果
#guard same r"\a. a" r"\b. b"

-- Church 算術
#guard nat "plus 2 3"          == some 5
#guard nat "mult 3 4"          == some 12
#guard nat "pow 2 5"           == some 32
#guard nat "pred 5"            == some 4
#guard nat "sub 7 3"           == some 4
#guard nat "succ (succ 0)"     == some 2

-- 布林與條件
#guard same "and true false" "false"
#guard same "or true false" "true"
#guard same "not false" "true"
#guard same "isZero 0" "true"
#guard same "isZero 3" "false"
#guard same "leq 2 3" "true"
#guard same "eq 4 4" "true"

-- Pair
#guard nat "fst (pair 3 4)" == some 3
#guard nat "snd (pair 3 4)" == some 4

-- 遞迴(Y combinator)
#guard nat "fact 4" == some 24
#guard nat "fib 6"  == some 8

-- SKI:S K K = I
#guard same "S K K" "I"

-- omega 不會終止
#guard (match Interp.evalExpr env 100 "omega" with | .ok _ => false | .error _ => true)

end Lambda.Tests
