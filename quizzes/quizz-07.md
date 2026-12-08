# Quiz 7: Session 04

Each question has **one or more** correct answers. Click on "Answer" to check
your choices.

`do` blocks, `IO` and `Id` monads
--------------------------------------------------------------------------------

### 1. Extracting values

Which definitions does Lean accept?

- [ ] A

  ```lean
  def a : IO Unit := do
    let ts ← Std.Time.Timestamp.now
    IO.println s!"{ts}"
  ```

- [ ] B

  ```lean
  def b : IO Unit := do
    IO.println s!"{← Std.Time.Timestamp.now}"
  ```

- [ ] C

  ```lean
  def c : IO Unit := do
    let ts := Std.Time.Timestamp.now
    IO.println s!"{ts}"
  ```

- [ ] D

  ```lean
  def d : IO Unit :=
    IO.println s!"{← Std.Time.Timestamp.now}"
  ```

<details>
<summary>Answer</summary>

A and B. In C, `ts` is the action `Std.Time.Timestamp.now : IO Std.Time.Timestamp`,
not a timestamp, and such an action cannot be converted to a string. In D, the
nested action `(← ...)` has to be inside a `do` block.

</details>

### 2. Early exit

Consider the definition below:

```lean
def f (n : Nat) : Nat := Id.run do
  if n < 10 then
    return 0
  let mut x := n
  while x ≥ 10 do
    x := x / 10
  return x
```

Which results are correct?

- [ ] `f 5` is `0`
- [ ] `f 10` is `0`
- [ ] `f 42` is `4`
- [ ] `f 2026` is `2`

<details>
<summary>Answer</summary>

All of them except the second one: `f 10` is `1`. The first `return` exits the
whole `do` block when `n < 10`; otherwise, `f n` is the leading digit of `n`.

</details>

### 3. Loop bodies

Consider the function below, where `???` stands for the body of the loop:

```lean
def fib (n : Nat) : Nat := Id.run do
  let mut a := 0
  let mut b := 1
  if n = 0 then return a
  for _ in 0...n-1 do
    ???
  return b
```

Which bodies make `fib n` the `n`-th Fibonacci number for every `n`?

- [ ] A

  ```lean
  (a, b) := (b, a + b)
  ```

- [ ] B

  ```lean
  a := b
  b := a + b
  ```

- [ ] C

  ```lean
  b := a + b
  a := b - a
  ```

- [ ] D

  ```lean
  let c := b
  b := a + b
  a := c
  ```

<details>
<summary>Answer</summary>

A, C and D. In B, `a + b` is computed with the *new* value of `a`, which is the old
value of `b`, so `b` simply doubles. In C, `b - a` is the old value of `b`, and the
subtraction on `Nat` is safe since `a ≤ b`. In D, `c` is an (immutable) local
variable of the loop body.

</details>

The state monad
--------------------------------------------------------------------------------

### 4. A small program

Consider the definitions below:

```lean
def tick : StateM Nat Unit := modify (· + 1)

def prog : StateM Nat Nat := do
  tick
  tick
  let c ← get
  set 10
  return c * 2
```

Which results are correct?

- [ ] `#eval prog.run 0` gives `(4, 10)`
- [ ] `#eval prog.run' 0` gives `4`
- [ ] `#eval prog.run 5` gives `(14, 10)`
- [ ] `#eval prog 0` gives `(2, 10)`
- [ ] `#eval prog.run' 5` gives `10`

<details>
<summary>Answer</summary>

The first, second and third ones. The two `tick`s increase the initial state by `2`,
`c` is this new state, then the state is reset to `10` and `c * 2` is returned.
`prog 0` is the same as `prog.run 0`, and `prog.run' 5` gives `14`.

</details>

### 5. Increment

Which definitions are valid and increase the state by `1`?

- [ ] `def i1 : StateM Nat Unit := fun count => ((), count + 1)`
- [ ] `def i2 : StateM Nat Unit := fun count => (count + 1, ())`
- [ ] `def i3 : StateM Nat Unit := modify (· + 1)`
- [ ] `def i4 : StateM Nat Unit := do let c ← get; set (c + 1)`
- [ ] `def i5 : StateM Nat Unit := set (get + 1)`

<details>
<summary>Answer</summary>

`i1`, `i3` and `i4`. In `i2`, the value and the state are swapped: the value comes
first. In `i5`, `get` is not a number, but an action that returns one: its value
has to be extracted with `←` first, as in `i4`.

</details>

The `Option` monad
--------------------------------------------------------------------------------

### 6. `do` blocks in `Option`

Which definitions does Lean accept?

- [ ] A

  ```lean
  def a (o : Option Nat) : Option Nat := do
    let x ← o
    return x + 1
  ```

- [ ] B

  ```lean
  def b (o : Option Nat) : Nat := do
    let x ← o
    return x + 1
  ```

- [ ] C

  ```lean
  def c (o : Option Nat) : Option Nat := do
    let x ← o
    if x > 10 then failure
    return x
  ```

- [ ] D

  ```lean
  def d (o : Option Nat) : Option Nat := o + 1
  ```

<details>
<summary>Answer</summary>

A and C. In B, `Nat` is not a monad application, so the `do` block makes no sense:
the result could not be `none` when `o` is `none`. In D, there is no addition
between an `Option Nat` and a `Nat`.

</details>

### 7. Options

Which statements are true?

- [ ] `none` and `some` are the constructors of `Option`
- [ ] `some none` is a term of `Option Nat`
- [ ] In the `Option` monad, `return a` is the same as `some a`
- [ ] In the `Option` monad, `failure` is the same as `none`

<details>
<summary>Answer</summary>

All of them except the second one: `some none` is a term of `Option (Option Nat)`.

</details>

Monad transformers
--------------------------------------------------------------------------------

### 8. Counting and failing

Remember the `StateT.fib` function of the session, of type `Nat → CounterFailM Nat`
where `CounterFailM := StateT Nat Option`:

```lean
#eval (StateT.fib 10).run 0 -- some (55, 177)
#eval (StateT.fib 14).run 0 -- none
```

Which statements are true?

- [ ] `(StateT.fib 10).run 0` has type `Option (Nat × Nat)`
- [ ] `(StateT.fib 10).run 0` has type `Option Nat × Nat`
- [ ] `#eval (StateT.fib 10).run' 0` gives `some 55`
- [ ] `#eval (StateT.fib 10).run 1` gives `some (55, 178)`
- [ ] When the computation fails, the final count is still available

<details>
<summary>Answer</summary>

The first, third and fourth ones. A failure produces `none`, which contains
neither the value nor the count.

</details>

Theory
--------------------------------------------------------------------------------

### 9. `pure` and `return`

Which statements are true?

- [ ] `def p : Option Nat := pure 3` is a valid definition, even without `do`
- [ ] In a `do` block, `return` exits the block early, `pure` doesn't
- [ ] In a `do` block, a bare `return` returns `()`
- [ ] `#eval (pure 42 : IO Nat)` prints `42` as a side effect, then returns `42`

<details>
<summary>Answer</summary>

The first three ones. `pure` has no side effect: it only lifts a value into the
monad (`#eval` does display `42`, but because it is the returned value). In a
`do` block of type `Option Nat`, `if n = 0 then pure 0` is actually rejected: the
`if` without `else` expects an `Option Unit`, while `if n = 0 then return 0` works.

</details>

### 10. Desugaring

Which definitions are valid and equivalent to the one below?

```lean
def hello : IO UInt32 := do
  IO.print "Hello "
  IO.println "world!"
  return 0
```

- [ ] A

  ```lean
  def hello : IO UInt32 :=
    IO.print "Hello " >>= fun _ => IO.println "world!" >>= fun _ => pure 0
  ```

- [ ] B

  ```lean
  def hello : IO UInt32 :=
    IO.print "Hello " >>= IO.println "world!" >>= pure 0
  ```

- [ ] C

  ```lean
  def hello : IO UInt32 :=
    bind (IO.print "Hello ") (fun _ => bind (IO.println "world!") (fun _ => pure 0))
  ```

- [ ] D

  ```lean
  def hello : IO UInt32 :=
    pure 0 >>= fun _ => IO.print "Hello " >>= fun _ => IO.println "world!"
  ```

<details>
<summary>Answer</summary>

A and C, which are the same thing, with or without the `>>=` notation. In B, the
right-hand side of `>>=` has to be a function (here of the unit `()`), not an
action. In D, the last action determines the type of the result, which is
`IO Unit`, not `IO UInt32`.

</details>
