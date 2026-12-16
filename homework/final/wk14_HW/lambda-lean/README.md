# Lambda Calculus in Lean 4
**AI 聲明：本專案程式與文件由 AI（claude）協助產生，經人工檢視修改。**


用 Lean 4 從零實作的 **無型別 λ 演算 (untyped λ-calculus)**,附 parser、REPL、Church 編碼函式庫、測試與幾個小證明。
適合拿來學:λ-calculus、de Bruijn 索引、β-規約、Church 編碼、Y combinator,以及 Lean 4 的基本寫法。

```
λ> mult 3 4
λx. λy. x (x (x (x (x (x (x (x (x (x (x (x y)))))))))))    ⟨Church 12⟩
  (… β-steps)
```

---

## 1. 環境安裝

1. 安裝 Lean 的版本管理器 **elan**(官方說明:<https://lean-lang.org/install/>)

   ```bash
   curl https://elan.lean-lang.org/elan-init.sh -sSf | sh
   ```
   Windows 請依官網指示安裝。建議編輯器使用 **VS Code + `lean4` 擴充套件**,可以即時看到型別、錯誤與 `#eval` 結果。

2. 本專案不依賴 Mathlib,首次 build 很快。`lean-toolchain` 已鎖定版本(`v4.22.0`),elan 會自動下載。

## 2. 建置與執行

```bash
lake build              # 編譯,同時執行所有測試 (#guard) 與檢查證明
lake exe lambda         # 開啟互動式 REPL
lake exe lambda examples/demo.lam   # 執行一個 .lam 檔案
```

> `lake build` 成功 = 所有 `#guard` 測試通過、所有定理證明正確。

## 3. REPL 使用方式

| 輸入 | 作用 |
|---|---|
| `<term>` | 以 normal-order 求值,印出 normal form 與 β-規約步數 |
| `let x = <term>` 或 `x = <term>` | 定義名字(之後可直接使用) |
| `:trace <term>` | 顯示前 50 步歸約過程 |
| `:env` | 列出所有已定義的名字 |
| `:fuel <n>` | 設定最大歸約步數(預設 100000),避免無窮迴圈 |
| `:help` / `:quit` | 說明 / 離開 |
| `-- 註解` | 忽略 |

### 語法

| 寫法 | 意義 |
|---|---|
| `\x. x` 或 `λx. x` | λ 抽象 |
| `\x y z. body` | 多參數,等於 `\x. \y. \z. body` |
| `f a b` | 應用,**左結合**:`(f a) b` |
| `\x. f x y` | λ 的 body 盡可能往右延伸 |
| `f \x. x` | 最後一個引數可以是不加括號的 λ |
| `3` | 數字字面值,自動展開成 Church numeral |

### 範例 session

```text
λ> plus 2 3
λx. λy. x (x (x (x (x y))))    ⟨Church 5⟩
  (6 β-steps)

λ> let double = \n. mult n 2
double := λx. (λy. λz. λu. ...) x ...

λ> double 7
...    ⟨Church 14⟩

λ> fact 4
...    ⟨Church 24⟩
  (4068 β-steps)

λ> :trace plus 1 1
  (λx. λy. λz. λu. x z (y z u)) (λx. λy. x y) (λx. λy. x y)
→ (λx. λy. λz. (λu. λv. u v) y (x y z)) (λx. λy. x y)
→ ...
→ λx. λy. x (x y)

λ> omega
⚠ 用完 100000 步仍未到 normal form(可能不會終止)
```

### 內建函式庫(`Lambda/Prelude.lean`)

| 類別 | 名稱 |
|---|---|
| 基本 | `id` `const` `flip` `compose` |
| 布林 | `true` `false` `not` `and` `or` `if` |
| 自然數 | `succ` `plus` `mult` `pow` `pred` `sub` `isZero` `leq` `eq` |
| 序對 | `pair` `fst` `snd` |
| 遞迴 | `Y` `Z` `fact` `fib` |
| 名項 | `S` `K` `I` `omega` |

> 提示:`if` 在 normal-order 下只會算被選中的那個分支,所以搭配 `Y` combinator 的遞迴(`fact`、`fib`)才能終止。

## 4. 專案結構(建議閱讀順序)

```
lambda-lean/
├── lakefile.toml        # Lake 專案設定 (library "Lambda" + executable "lambda")
├── lean-toolchain       # 鎖定 Lean 版本
├── Main.lean            # REPL / 檔案執行器
├── examples/demo.lam    # 範例程式
└── Lambda/
    ├── Term.lean        # ① 資料結構:de Bruijn 項、shift、subst、beta
    ├── Reduce.lean      # ② normal-order 歸約:step?、run、trace
    ├── Church.lean      # ③ Church numeral/boolean 的建構與解碼
    ├── Syntax.lean      # ④ tokenizer、遞迴下降 parser、具名↔de Bruijn、pretty printer
    ├── Prelude.lean     # ⑤ 用 λ 原始碼寫成的標準函式庫
    ├── Interp.lean      # ⑥ 「字串 → 求值」的便利函式
    ├── Proofs.lean      # ⑦ 幾個 Lean 證明
    └── Tests.lean       # ⑧ #guard 測試
```

## 5. 核心概念速讀

### 5.1 de Bruijn 索引

變數不用名字,改用「往外數第幾層 λ」。

| 具名 | de Bruijn |
|---|---|
| `λx. x` | `lam (var 0)` |
| `λx. λy. x` | `lam (lam (var 1))` |
| `λf. λx. f (f x)` | `lam (lam (app (var 1) (app (var 1) (var 0))))` |

**好處**:α-等價(只是改變數名)自動變成結構相等,`\a. a` 與 `\b. b` 是同一個 `Term`,
而且不需要處理「變數捕獲」問題。代價是 `shift` 與 `subst` 的索引運算要寫對。

### 5.2 β-規約怎麼實作(`Term.lean`)

```lean
def beta (body arg : Term) : Term :=
  shift (-1) 0 (subst 0 (shift 1 0 arg) body)
```

`(λ. body) arg` 的規約分三步:
1. `shift 1 0 arg`:`arg` 要被搬進 λ 底下,自由變數索引 +1
2. `subst 0 _ body`:把 body 中的變數 0 換成它
3. `shift (-1) 0`:那個 λ 消失了,自由變數索引 −1

### 5.3 Normal-order 策略(`Reduce.lean`)

永遠規約**最左、最外**的 redex。這是一個完備的策略:只要一個項有 normal form,
這個策略一定找得到。對照之下,先算引數的 call-by-value 會讓 `if` 的兩個分支都被求值,遞迴就停不下來。

### 5.4 Church 編碼

| 概念 | 編碼 |
|---|---|
| `true` / `false` | `λt f. t` / `λt f. f` |
| 自然數 `n` | `λf x. f (f (… x))`(`f` 套用 `n` 次) |
| `succ` | `λn f x. f (n f x)` |
| `plus` | `λm n f x. m f (n f x)` |
| `pair a b` | `λf. f a b` |
| `Y` | `λf. (λx. f (x x)) (λx. f (x x))` |

## 6. 測試與證明

* **測試**:`Lambda/Tests.lean` 使用 `#guard`,在 `lake build` 時就會執行。想新增測試,照樣加一行即可:

  ```lean
  #guard nat "plus 10 10" == some 20
  ```
* **證明**:`Lambda/Proofs.lean` 有 `shift_zero`(`shift 0 c t = t`)等小定理,
  是練習 Lean 的 `induction` / `simp` 的好起點。

在 VS Code 裡也可以隨手用 `#eval` 實驗,例如在任何 `.lean` 檔最後加:

```lean
import Lambda
open Lambda
#eval (Term.app (.lam (.var 0)) (.var 3)).pp
#eval Term.step? (.app (.lam (.var 0)) (.var 3))
```



## 8. 常見問題

* **`out of fuel` 是 bug 嗎?** 不是。λ-calculus 本來就可能無窮迴圈(例如 `omega`),`fuel` 就是安全閥。
* **為什麼輸出的變數名稱是 `x y z …`?** de Bruijn 項沒有名字,printer 依 λ 的深度自動產生,
  所以 `\a. a` 會印成 `λx. x`。
* **`let` 定義會先求值嗎?** 不會,只是儲存項本身(lazy);用到時才規約。
