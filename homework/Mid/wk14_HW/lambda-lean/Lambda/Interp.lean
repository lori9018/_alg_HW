import Lambda.Prelude
import Lambda.Reduce

/-! # 把字串直接當程式執行(REPL 與測試共用) -/

namespace Lambda
namespace Interp

/-- 解析一個「表達式」字串成 de Bruijn 項。 -/
def parseExpr (env : Env) (src : String) : Except String Term := do
  match ← parseStmt src with
  | .expr t     => t.toTerm env []
  | .define _ _ => throw "expected an expression, not a definition"

/-- 求值並回傳 normal form(fuel 用完回傳 error)。 -/
def evalExpr (env : Env) (fuel : Nat) (src : String) : Except String Term := do
  let t ← parseExpr env src
  match Term.eval fuel t with
  | some r => pure r
  | none   => throw "out of fuel"

def evalNat? (env : Env) (fuel : Nat) (src : String) : Option Nat :=
  match evalExpr env fuel src with
  | .ok t    => Church.decodeNat? t
  | .error _ => none

end Interp
end Lambda
