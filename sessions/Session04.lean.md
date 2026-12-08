
```lean4
import Std
```


Monads
================================================================================

⏱️: ~2h15

`do` blocks, `IO` and `Id` monads
--------------------------------------------------------------------------------

⏱️: ~30 min

  - [X] The `IO` monad, sequencing, `do` blocks, `←` and `return` (example).
  - [X] `for`, `while`, `repeat`, `break`, `continue` and mutable variables.
        Warning: the mutability is *local* to the do block and the *data*
        is still immutable.
  - [X] Fibonacci : the naive FP version and the efficient one.
  - [X] The second version, rewritten in `IO`.
  - [X] The second version, rewritten in `Id`. `Id α = α` and `Id.run`.


```lean4
def hello : IO UInt32 := do
  IO.print "Hello "
  IO.println "world! 👋"
  let ts ← Std.Time.Timestamp.now
  IO.println s!"timestamp: {ts}"
  return 0

#eval hello
-- Hello world! 👋
-- timestamp: 1796760825
-- 0

def forLoop : IO Unit := do
  for i in 0...3 do
    IO.println s!"i : {i}"

#eval forLoop
-- i : 0
-- i : 1
-- i : 2

def whileLoop : IO Unit := do
  let mut i := 0
  while i < 5 do
    IO.sleep 500
    IO.println "*"
    i := i + 1

#eval whileLoop
-- *
-- *
-- *
-- *
-- *

def repeatLoop : IO Unit := do
  let mut i := 0
  repeat
    IO.sleep 500
    IO.println "*"
    i := i + 1
    if i = 5 then
      break  -- see also: continue

#eval repeatLoop
-- *
-- *
-- *
-- *
-- *

def fib (n : Nat) : Nat :=
  match n with
  | 0 => 0
  | 1 => 1
  | k + 2 => fib k + fib (k + 1)

#eval fib 10 -- 55
#guard fib 10 = 55

def fib2 (n : Nat) (f0 : Nat := 0) (f1 : Nat := 1) : Nat :=
    match n with
  | 0 => f0
  | 1 => f1
  | k + 2 =>
    let a := f1
    let b := f0 + f1
    fib2 (k + 1) a b

#guard fib2 10 = 55

def IO.fib (n : Nat) : IO Nat := do
  let mut a := 0
  let mut b := 1
  let mut c := 0 -- junk value
  if n = 0 then
    return a
  if n = 1 then
    return b
  for _ in 0...n-1 do
    c := b
    b := a + b
    a := c
    -- or (a, b) := (b, a + b) and no need for c
  return b

#eval IO.fib 10 -- 55
```

Actually, what we need here is all the convenience provided by the `do` blocks,
but our function is pure, it doesn't need to make some `IO` operations.
For this, any monad will do! The simplest one is `Id`, that we can substitute
for `IO`:

```lean4
def Id.fib (n : Nat) : Id Nat := do
  let mut a := 0
  let mut b := 1
  let mut c := 0 -- junk value
  if n = 0 then
    return a
  if n = 1 then
    return b
  for _ in 0...n-1 do
    c := b
    b := a + b
    a := c
    -- or (a, b) := (b, a + b) and no need for c
  return b

#eval Id.fib 10 -- 55
```

`Id` is actually a function that it the identity for types! In other words,
by definition, for any type `α` in any universe, `Id α` is equal to `α`:

```lean4
#print Id -- Id is the identity for types!
-- @[implicit_reducible] def Id.{u} : Type u → Type u :=
-- fun type ↦ type

theorem about_id.{u} (α : Type u) : Id α = α := by rfl
```

(At this stage, interpret the proof `by rfl` as the argument "equal by definition").

In many cases, `Id α` will be converted silently to `α`.

```lean4
def fib10 : Nat := Id.fib 10
#guard fib10 = 55
```

But if we don't want to take any chance, we can perform explicitly the
conversion with `Id.run` which maps `(x : Id α)` to `(x : α)`:

```lean4
#print Id.run
-- @[implicit_reducible] protected def Id.run.{u_1} : {α : Type u_1} → Id α → α :=
-- fun {α} x ↦ x
```

Using `Id.run`, we may define our `fib` function with the classic functional
signature `Nat → Nat` and still use an imperative style for its implementation:

```lean4
def Id.fib' (n : Nat) : Nat := Id.run do
  let mut (a, b) := (0, 1)
  if n = 0 then
    return a
  if n = 1 then
    return b
  for _ in 0...n-1 do
    (a, b) := (b, a + b)
  return b

#check Id.fib
-- Id.fib (n : Nat) : Id Nat

#check Id.fib'
-- Id.fib' (n : Nat) : Nat

#guard Id.fib' 10 = 55
```


The state monad
--------------------------------------------------------------------------------

⏱️: ~45 min

  - [X] Counting the number of recursive calls in the naive version:
        fib in `Nat → Nat → Nat × Nat` (args: `n` and `count`).
  - [X] The `StateM Nat` monad. `StateM Nat α = (Nat → α × Nat)`; rewrite the
        signature of fib (not the implementation).
        Show the invocation as a fun call, `run` and `run'`.
  - [X] Semantics of sequencing, `←` and `return` in `StateM σ`.
        Rewrite fib in a do block using that (and only that)
        (which means that we have to perform "manually" the +1 on the state).
  - [X] get, set, modify, rewrite.


Our aim: compute the fib value AND the number of recursive calls to fib,
using the naive algorithm.

Our first idea:

```lean4
def Count.fib' (n : Nat) : (Nat × Nat) := -- (val, count)
  match n with
  | 0 => (0, 1)
  | 1 => (1, 1)
  | k + 2 =>
    let (fk, c1) := fib' k
    let (fk1, c2) := fib' (k + 1)
    (fk + fk1, c1 + c2)

#guard Count.fib' 10 = (55, 89)
```

Alternatively, we can also make every call to fib increase the current count.
We need an extra argument to `fib` for that, the initial count:

```lean4
def Count.fib (n : Nat) (count : Nat) : (Nat × Nat) := -- (val, count)
  match n with
  | 0 => (0, count + 1)
  | 1 => (1, count + 1)
  | k + 2 =>
    let (fk, c1) := fib k count
    let (fk1, c2) := fib (k + 1) c1
    (fk + fk1, c2)

#guard Count.fib 10 0 = (55, 89)
```

Subtle change in the function signature (the code is identical):
make explicit that once `n` is selected, `fib n` is a function that given
an initial count, returns a value and a new count:

```lean4
def Count.fibState (n : Nat) : Nat → Nat × Nat := fun (count : Nat) =>
  match n with
  | 0 => (0, count + 1)
  | 1 => (1, count + 1)
  | k + 2 =>
    let count := count + 1
    let (fk, c1) := fibState k count
    let (fk1, c2) := fibState (k + 1) c1
    (fk + fk1, c2)


#eval Count.fibState 4 0 -- (3, 9)
#eval Count.fibState 10 0 -- (55, 177)
```

Function types `σ → α × σ` are related to the state monad `StateM σ`:
for any type `α` (in the same universe as `σ`), by definition
`StateM σ α` is equal to `σ → α × σ`.

```lean4
-- σ: state type, α: value type
theorem about_state.{u} (σ α : Type u) : StateM σ α = (σ → α × σ) := by rfl
```

The definition of `StateM σ` is actually a special case of the definition of
the state monad transformer `StateT σ m`, when `m` (that can be any monad)
is `Id`. More on this later!

```lean4
#print StateM
-- @[reducible] def StateM.{u} : Type u → Type u → Type u :=
-- fun σ α ↦ StateT σ Id α

#print StateT
-- @[implicit_reducible] def StateT.{u, v} : Type u → (Type u → Type v) → Type u → Type (max u v) :=
-- fun σ m α ↦ σ → m (α × σ)
```

We can give a name to the version of `StateM σ` that we need. Since our state
is a count, a term of `Nat`, we use the monad `StateM Nat`:

```lean4
abbrev CounterM := StateM Nat

def Count.fibStateM (n : Nat) : CounterM Nat := fun (count : Nat) =>
  match n with
  | 0 => (0, count + 1)
  | 1 => (1, count + 1)
  | k + 2 =>
    let (fk, c1) := fibStateM k count
    let (fk1, c2) := fibStateM (k + 1) c1
    (fk + fk1, c2)
```

(Rough) semantics in the `CounterM` monad:
  - `return a`: output the value, don't change the state,
  - `sequencing`: "compose" the state updates sequentially,
  - `←` : apply the state update, return the value,

Some handy helper functions in any state monad : `get`, `set` and `modify`:
(we redefine them in the namespace `Count` only to show how they can be
implemented)


```lean4
/--
Return the current count (and don't change it) : Nat → Nat × Nat.
-/
def Count.get : CounterM Nat := fun (c : Nat) => (c, c)

/--
Change the count to the provided argument, return the unit `()`.
-/
def Count.set (count : Nat) : CounterM Unit := fun (_ : Nat) => ((), count)

/--
Transform `count` into `update count`, return the unit `()`
-/
def Count.modify (update : Nat → Nat) : CounterM Unit :=
  fun (count : Nat) => ((), update count)
```

Given this helpers function, here we can for example define the term in
`CounterM Unit` that increase the count by 1 by any of the following
five implementations:

```lean4
-- increase the count by `1`, return the unit `()` : `Nat → Unit × Nat`
def Count.inc : CounterM Unit :=
  -- fun count => ((), count + 1)
  -- ((), · + 1)
  -- modify (fun (n : Nat) => n + 1)
  -- do let c <- get; set (c + 1)
  modify (· + 1)

def Count.fibStateM' (n : Nat) : CounterM Nat := do
  modify (· + 1) -- i.e. `inc`
  if n = 0 then
    return 0
  if n = 1 then
    return 1
  let a ← fibStateM' (n - 2)
  let b ← fibStateM' (n - 1)
  return a + b
```

To get the value and state of a term `StateM σ α`, provide the initial state,
either by the classic function syntax, or by the more explicit `StateT.run`
method. `StateT.run'` is also available if you are only interested in the
value and not the state:

```lean4
#eval (Count.fibStateM' 10) 0 -- (55, 177)
#eval (Count.fibStateM' 10).run 0 -- (55, 177)
#eval (Count.fibStateM' 10).run' 0 -- 55
```


The `Option` monad
--------------------------------------------------------------------------------

⏱️: ~15 min

  - [X] write a `Option Nat` valued version of (the naive) fib, that
        chokes whenever an intermediate computation is > 255.
        No sugar initially, nested match stuff happen.
  - [X] semantics of `return`, `<-` and sequencing.
        Adapt the implementation above with a do block ;
        introduce `failure`.

```lean4
#print Option
-- inductive Option.{u} : Type u → Type u
-- number of parameters: 1
-- constructors:
-- Option.none : {α : Type u} → Option α
-- Option.some : {α : Type u} → α → Option α

#eval (none : Option Nat)
-- none

#eval (some 42 : Option Nat)
-- some 42
```

Our aim: reimplement a version of fib that fails when any computation leads
to a number greater than 255.

```lean4
def Option.fib? (n : Nat) : Option Nat :=
  match n with
  | 0 => some 0
  | 1 => some 1
  | k + 2 =>
    match (fib? k) with
    | none => none -- or `failure`
    | some fibk =>
      match (fib? (k + 1)) with
      | none => none
      | some fibk1 =>
        let sum := fibk + fibk1
        if sum < 256 then
          some sum
        else
          none
```


But luckily, `Option` is a monad, we can use `do` blocks!

(Rough) semantics:
 - `return a` : the same as `some a`,
 - `<- a?` : extract `a` if `a?` is `some a`, fail otherwise,
 - sequencing : combine actions, fails as soon as one failure happens.


```lean4
#eval Option.fib? 10 -- some 55
#eval Option.fib? 13 -- some 233
#eval Option.fib? 14 -- none

def Option.fib2? (n : Nat) : Option Nat := do
  if n = 0 then
    return 0
  if n = 1 then
    return 1
  let sum := (← fib2? (n - 2)) + (← fib2? (n - 1))
  if sum < 256 then return sum else none

#eval Option.fib2? 10 -- some 55
#eval Option.fib2? 13 -- some 233
#eval Option.fib2? 14 -- none
```

Monad transformers
--------------------------------------------------------------------------------

⏱️: ~15 min

  - [X] Combine both sugary version in `StateT Nat Option`.
        Pure magic, it works out of the box!

We combine our two previous versions of fib, into a single one,
which can count and may fail. Its signature will be equal to:

fib : Nat -> (Nat -> Option (Nat × Nat))

or equivalently, `StateT Nat Option Nat`

`StateM` refers to the state monad, `StateT` to the state transformer.
A monad transformer combines two monads to create anothe monad.
Here `StateT σ m` combines the `StateM` monad and the `Option` monad.


```lean4
abbrev CounterFailM := StateT Nat Option

def StateT.fib (n : Nat) : CounterFailM Nat := do
  modify (· + 1)
  if n = 0 then
    return 0
  if n = 1 then
    return 1
  let sum := (← fib (n - 2)) + (← fib (n - 1))
  if sum < 256 then return sum else none

#eval (StateT.fib 10).run 0 -- some (55, 177)
#eval (StateT.fib 14).run 0 -- none
```

Theory
================================================================================

⏱️: ~30 min

  - [X] pure, bind (>>=), signature from the monad type class. Diagrams!
  - [X] relate pure to `return` :
        return = pure + short-circuit + implicit `return unit`,
  - [X] relate `>>=` to `<-` : `ma >>= f` is `f (← ma)`!
  - [X] explicit their semantics for `Id`, and `Option`.
  - [X] desugar printing the timestamp and returning 0,
  - [ ] monadic laws (diagram only)


`Monad` is defined in `Lean` from a lot of sub-layers, but only two pieces
of its definition are actually important: `pure` and `bind`

```lean4
#print Monad
-- class Monad.{u, v} (m : Type u → Type v) : Type (max (u + 1) v)
--   Pure.pure : {α : Type u} → α → m α
--   Bind.bind : {α β : Type u} → m α → (α → m β) → m β
--   ...
```

`m` is any monad (ex: `IO`, `Id`, `Option`, `StateM σ`, ...).

- `pure : α → m α`** lifts a plain value `a : α` into the monad,
as the term `ma : m α`:

```mermaid
flowchart LR
  a(("a : α")) -- pure --> ma(("ma : m α"))
```

- `bind : m α → (α → m β) → m β`** takes `ma : m α` and `f : α → m β`,
"extracts" (`←`) a value `a : α` from `ma`, then feeds it to `f` to get
`mb : m β`:

```mermaid
flowchart LR
  ma(("ma : m α")) -. "←" .-> a(("a : α"))
  a -- f --> mb(("mb : m β"))
  ma == "bind · f" ==> mb
```

Note that there is a bind operator notation `>>=`,
such that `ma >>= f` denotes `bind ma f`.

In other words:

```
mb = bind ma f
    = ma >>= f
    = "f (← ma)"
```

and "`pure` = `return`" (minus the niceties of early exit and implicit
return of a unit when needed ; `pure` is a bit more minimalist and can
be used outside of a `do` block).

Example: `m = Id`

  - `pure : α → Id α := fun a => a`
  - `ma >>= f = f ma`, since `ma : Id α = α`, `f : α → Id β = α → β`
    and `f ma : Id β = β`.

```lean4
example (a : Nat) : (pure a : Id Nat) = a := rfl
example (ma : Id Nat) (f : Nat → Id Nat) : (ma >>= f) = f ma := rfl
```

Example: `m = Option`

  - `pure : α → Option α := fun a => some a`
  - `ma >>= f` with `ma : Option α`, `f : α → Option β` and the result
    `mb : Option β`:
      - if `ma = none`   then `mb = none`,
      - if `ma = some a` then `mb = f a`.

```lean4
example (a : Nat) : (pure a : Option Nat) = some a := rfl
example (f : Nat → Option Nat) : ((none : Option Nat) >>= f) = none := rfl
example (a : Nat) (f : Nat → Option Nat) : (some a >>= f) = f a := rfl
```

Now using the bind operator `>>=` and `pure`, we could theoretically
"desugar" any `do` block into an explicit functional form. For example,
consider:

```lean4
def printTime : IO UInt32 := do
  let ts ← Std.Time.Timestamp.now
  IO.println s!"time: {ts}"
  return 0

#eval printTime -- time: 1796745648
```

The same function, implemented without `do`, `<-`, `return`,
and without implicit sequencing:

```lean4
def printTimeAlt : IO UInt32 :=
  Std.Time.Timestamp.now
    >>= fun ts => IO.println s!"time: {ts}"
    >>= fun (_: Unit) => pure 0

#eval printTimeAlt -- time: 1796745889
```
