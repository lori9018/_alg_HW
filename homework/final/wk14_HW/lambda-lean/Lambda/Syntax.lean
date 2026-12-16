import Lambda.Church

/-!
# 表面語法:tokenizer、parser、de Bruijn 轉換、pretty printer

支援的語法
* λ 抽象:`\x. body`、`λx. body`,可多變數 `\x y z. body`
* 應用:`f a b`(左結合)
* 自然數字面值:`3` 會自動展開成 Church numeral
* 定義:`let name = term` 或 `name = term`
* 註解:`-- ...`
-/

namespace Lambda

/-- 帶變數名稱的語法樹(parser 的輸出)。 -/
inductive Named where
  | var (x : String)
  | num (n : Nat)
  | lam (x : String) (body : Named)
  | app (fn arg : Named)
  deriving Repr, Inhabited

/-! ## Tokenizer -/

inductive Token where
  | lam | dot | lp | rp | eq
  | ident (s : String)
  | nat (n : Nat)
  deriving Repr, BEq, Inhabited

def Token.toStr : Token → String
  | .lam => "λ" | .dot => "." | .lp => "(" | .rp => ")" | .eq => "="
  | .ident s => s
  | .nat n => toString n

def isIdStart (c : Char) : Bool := c.isAlpha || c == '_'
def isIdChar (c : Char) : Bool := c.isAlphanum || c == '_' || c == '\''

partial def tokenizeAux : List Char → Array Token → Except String (Array Token)
  | [], acc => pure acc
  | c :: cs, acc =>
    if c.isWhitespace then tokenizeAux cs acc
    else if c == '\\' || c == 'λ' then tokenizeAux cs (acc.push .lam)
    else if c == '.' then tokenizeAux cs (acc.push .dot)
    else if c == '(' then tokenizeAux cs (acc.push .lp)
    else if c == ')' then tokenizeAux cs (acc.push .rp)
    else if c == '=' then tokenizeAux cs (acc.push .eq)
    else if c.isDigit then
      let (ds, rest) := cs.span Char.isDigit
      tokenizeAux rest (acc.push (.nat (String.mk (c :: ds)).toNat!))
    else if isIdStart c then
      let (ds, rest) := cs.span isIdChar
      tokenizeAux rest (acc.push (.ident (String.mk (c :: ds))))
    else throw s!"unexpected character '{c}'"

def tokenize (s : String) : Except String (List Token) := do
  return (← tokenizeAux s.toList #[]).toList

/-! ## Parser(遞迴下降) -/

abbrev Parser := StateT (List Token) (Except String)

def peek : Parser (Option Token) := do
  return (← get).head?

def advance : Parser Unit := modify (·.drop 1)

def expect (t : Token) : Parser Unit := do
  match ← peek with
  | some t' =>
    if t == t' then advance
    else throw s!"expected '{t.toStr}' but found '{t'.toStr}'"
  | none => throw s!"expected '{t.toStr}' but reached end of input"

def startsAtom : Token → Bool
  | .ident _ | .nat _ | .lp => true
  | _ => false

mutual
  /-- term ::= λ binders . term | application -/
  partial def parseTerm : Parser Named := do
    match ← peek with
    | some .lam =>
      advance
      let xs ← parseBinders #[]
      expect .dot
      let body ← parseTerm
      return xs.foldr Named.lam body
    | _ => parseApp

  partial def parseBinders (acc : Array String) : Parser (Array String) := do
    match ← peek with
    | some (.ident x) =>
      advance
      parseBinders (acc.push x)
    | _ =>
      if acc.isEmpty then throw "expected a variable name after λ" else pure acc

  /-- application ::= atom atom* (最後一個引數可以是不加括號的 λ) -/
  partial def parseApp : Parser Named := do
    let f ← parseAtom
    parseArgs f

  partial def parseArgs (f : Named) : Parser Named := do
    match ← peek with
    | some .lam =>
      let a ← parseTerm
      return .app f a
    | some t =>
      if startsAtom t then
        let a ← parseAtom
        parseArgs (.app f a)
      else return f
    | none => return f

  partial def parseAtom : Parser Named := do
    match ← peek with
    | some (.ident x) =>
      advance
      return .var x
    | some (.nat n) =>
      advance
      return .num n
    | some .lp =>
      advance
      let t ← parseTerm
      expect .rp
      return t
    | some t => throw s!"unexpected '{t.toStr}'"
    | none => throw "unexpected end of input"
end

inductive Stmt where
  | define (name : String) (t : Named)
  | expr (t : Named)

def runParser (p : Parser α) (ts : List Token) : Except String α := do
  let (a, rest) ← p.run ts
  match rest with
  | []     => pure a
  | t :: _ => throw s!"unexpected '{t.toStr}'"

def parseStmt (src : String) : Except String Stmt := do
  let ts ← tokenize src
  match ts with
  | .ident "let" :: .ident x :: .eq :: rest => return .define x (← runParser parseTerm rest)
  | .ident x :: .eq :: rest                 => return .define x (← runParser parseTerm rest)
  | _                                       => return .expr (← runParser parseTerm ts)

/-! ## 具名語法 → de Bruijn -/

/-- 環境:名稱 ↦ (封閉的) 項。越前面的定義越新,可以遮蔽舊的。 -/
abbrev Env := List (String × Term)

def idxOf? (x : String) : List String → Option Nat
  | []      => none
  | y :: ys => if x == y then some 0 else (idxOf? x ys).map (· + 1)

def Named.toTerm (env : Env) : List String → Named → Except String Term
  | ctx, .var x =>
    match idxOf? x ctx with
    | some i => pure (.var i)
    | none =>
      match List.lookup x env with
      | some t => pure t          -- 環境裡的項都是封閉的,不需 shift
      | none   => throw s!"unbound variable '{x}'"
  | _, .num n => pure (Church.num n)
  | ctx, .lam x b => do
    return .lam (← b.toTerm env (x :: ctx))
  | ctx, .app f a => do
    return .app (← f.toTerm env ctx) (← a.toTerm env ctx)

/-! ## Pretty printer:de Bruijn → 具名 -/

/-- 用「深度」決定名字,巢狀的 binder 一定不會撞名。 -/
def binderName (d : Nat) : String :=
  let base := #["x", "y", "z", "u", "v", "w"]
  let n := base[d % 6]!
  if d / 6 == 0 then n else n ++ toString (d / 6)

namespace Term

/-- `p`:0 = 最外層、1 = 函式位置(λ 要括號)、2 = 引數位置(λ 與應用都要括號)。 -/
def ppAux (ctx : List String) : Nat → Term → String
  | _, .var k =>
    match ctx[k]? with
    | some n => n
    | none   => s!"_{k - ctx.length}"
  | p, .lam b =>
    let n := binderName ctx.length
    let s := s!"λ{n}. {ppAux (n :: ctx) 0 b}"
    if p > 0 then s!"({s})" else s
  | p, .app f a =>
    let s := s!"{ppAux ctx 1 f} {ppAux ctx 2 a}"
    if p > 1 then s!"({s})" else s

def pp (t : Term) : String := ppAux [] 0 t

end Term

/-- 印出項,並在它剛好是 Church numeral / boolean 時加註。 -/
def describe (t : Term) : String :=
  let s := t.pp
  match Church.decodeNat? t with
  | some 0 => s!"{s}    ⟨Church 0 / false⟩"
  | some n => s!"{s}    ⟨Church {n}⟩"
  | none   => if t == Church.tru then s!"{s}    ⟨true⟩" else s

end Lambda
