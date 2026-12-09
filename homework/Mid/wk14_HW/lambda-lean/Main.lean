import Lambda
open Lambda

structure State where
  env  : Env
  fuel : Nat := 100000

def helpText : String :=
"指令:
  <term>            求值 (normal-order),印出 normal form 與 β-步數
  let x = <term>    定義名字(也可寫成  x = <term>)
  :trace <term>     印出前 50 步歸約過程
  :env              列出目前所有定義過的名字
  :fuel <n>         設定最大歸約步數 (目前預設 100000)
  :help             顯示這段說明
  :quit             離開

語法:  \\x. x   或   λx. x     多變數 \\x y. x     應用 f a b     數字 3 = Church 3
註解:  -- 之後的文字會被忽略"

def stripComment (s : String) : String :=
  ((s.splitOn "--").headD "").trim

def handleCommand (st : State) (cmd rest : String) : IO (Option State) := do
  match cmd with
  | ":quit" | ":q" => return none
  | ":help" | ":h" =>
    IO.println helpText
    return some st
  | ":env" =>
    IO.println (" ".intercalate (st.env.reverse.map (·.1)))
    return some st
  | ":fuel" =>
    match rest.toNat? with
    | some n =>
      IO.println s!"fuel = {n}"
      return some { st with fuel := n }
    | none =>
      IO.println "usage: :fuel <n>"
      return some st
  | ":trace" =>
    match Interp.parseExpr st.env rest with
    | .error e => IO.println s!"error: {e}"
    | .ok t =>
      let steps := Term.trace 50 t
      for (s, i) in steps.zip (List.range steps.length) do
        IO.println s!"{if i == 0 then "  " else "→ "}{s.pp}"
      if !(steps.getLast!.isNormal) then IO.println "… (只顯示前 50 步)"
    return some st
  | _ =>
    IO.println s!"unknown command {cmd}(輸入 :help 查看說明)"
    return some st

def handle (st : State) (raw : String) : IO (Option State) := do
  let line := stripComment raw
  if line.isEmpty then return some st
  if line.startsWith ":" then
    let cmd  := line.takeWhile (· != ' ')
    let rest := (line.dropWhile (· != ' ')).trim
    return ← handleCommand st cmd rest
  match parseStmt line with
  | .error e =>
    IO.println s!"parse error: {e}"
    return some st
  | .ok (.define x n) =>
    match n.toTerm st.env [] with
    | .error e =>
      IO.println s!"error: {e}"
      return some st
    | .ok t =>
      IO.println s!"{x} := {t.pp}"
      return some { st with env := (x, t) :: st.env }
  | .ok (.expr n) =>
    match n.toTerm st.env [] with
    | .error e => IO.println s!"error: {e}"
    | .ok t =>
      let o := Term.run st.fuel t
      if o.done then
        IO.println s!"{describe o.term}\n  ({o.steps} β-steps)"
      else
        IO.println s!"⚠ 用完 {st.fuel} 步仍未到 normal form(可能不會終止)\n  目前: {o.term.pp}"
    return some st

partial def repl (st : State) : IO Unit := do
  IO.print "λ> "
  (← IO.getStdout).flush
  let line ← (← IO.getStdin).getLine
  if line.isEmpty then
    IO.println ""
    return
  match ← handle st line with
  | none     => return
  | some st' => repl st'

def runFile (st : State) (path : String) : IO Unit := do
  let src ← IO.FS.readFile path
  let mut st := st
  for line in src.splitOn "\n" do
    match ← handle st line with
    | none     => return
    | some st' => st := st'

def main (args : List String) : IO UInt32 := do
  match loadPrelude with
  | .error e =>
    IO.eprintln s!"failed to load prelude: {e}"
    return 1
  | .ok env =>
    let st : State := { env }
    match args with
    | [] =>
      IO.println "Lambda Calculus in Lean 4 — 輸入 :help 查看說明,:quit 離開"
      repl st
    | [path] => runFile st path
    | _ =>
      IO.eprintln "usage: lake exe lambda [file.lam]"
      return 1
    return 0
