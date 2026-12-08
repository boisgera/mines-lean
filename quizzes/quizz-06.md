# Quiz 6: Session 04

Each question has **one or more** correct answers. Click on "Answer" to check
your choices.

`do` blocks, `IO` and `Id` monads
--------------------------------------------------------------------------------

### 1. Loops

Consider the definition below:

```lean
def loop : IO Unit := do
  for i in 0...5 do
    if i = 2 then continue
    if i = 4 then break
    IO.println s!"{i}"
```

Which numbers does `#eval loop` display?

- [ ] `0`
- [ ] `1`
- [ ] `2`
- [ ] `3`
- [ ] `4`

<details>
<summary>Answer</summary>

`0`, `1` and `3`. `continue` skips the rest of the loop body for `i = 2` and moves
on to the next value, while `break` exits the loop for `i = 4`, before anything
gets printed. (`5` is never reached anyway: the range `0...5` stops at `4`.)

</details>

### 2. Mutable variables

Which definitions does Lean accept?

- [ ] A

  ```lean
  def a : IO Unit := do
    let x := 0
    x := x + 1
  ```

- [ ] B

  ```lean
  def b (n : Nat) : Nat :=
    let mut x := n
    x := x + 1
    x
  ```

- [ ] C

  ```lean
  def c (n : Nat) : Nat := Id.run do
    let mut x := n
    x := x + 1
    return x
  ```

- [ ] D

  ```lean
  def d : IO Nat := do
    let mut x := 0
    for _ in 0...3 do
      x := x + 2
    return x
  ```

- [ ] E

  ```lean
  def e : IO Unit := do
    let mut x := 1
    x := "one"
  ```

<details>
<summary>Answer</summary>

C and D. Only variables declared with `let mut` can be mutated (A), and `let mut`
is only available in a `do` block (B). A mutable variable still has a fixed type,
here `Nat` (E).

</details>

### 3. The `Id` monad

Which statements are true?

- [ ] `Id Nat` is equal to `Nat`, by definition
- [ ] `Id.run` maps `(x : Id α)` to `(x : α)`
- [ ] With `def Id.fib (n : Nat) : Id Nat := ...`, `#eval Id.fib 10` is an error:
      we need to write `#eval Id.run (Id.fib 10)`
- [ ] A `do` block in the `Id` monad can call `IO.println`

<details>
<summary>Answer</summary>

The first and second ones. `#eval Id.fib 10` works and displays `55`, since `Id Nat`
is converted silently to `Nat` in many cases. But `Id` has no side effects: in a
`do` block, `IO.println "hi" : IO Unit` is not a term of `Id Unit`.

</details>

### 4. Default arguments

Consider the definition below:

```lean
def fib2 (n : Nat) (f0 : Nat := 0) (f1 : Nat := 1) : Nat :=
  match n with
  | 0 => f0
  | 1 => f1
  | k + 2 =>
    let a := f1
    let b := f0 + f1
    fib2 (k + 1) a b
```

Which expressions evaluate to `55`?

- [ ] `fib2 10`
- [ ] `fib2 10 0 1`
- [ ] `fib2 9 1 1`
- [ ] `fib2 0 55`
- [ ] `fib2 (f0 := 0) 10`

<details>
<summary>Answer</summary>

All of them. `fib2 n f0 f1` is the term of index `n` of the Fibonacci-like sequence
that starts with `f0` and `f1`; when they are not given, `f0` and `f1` default to
`0` and `1`. `fib2 9 1 1` starts one step further in the sequence, and `fib2 0 55`
simply returns `f0`. Arguments can also be passed by name.

</details>

The state monad
--------------------------------------------------------------------------------

### 5. State and value

Which statements are true?

- [ ] `StateM Nat Bool` is equal to `Nat → Bool × Nat`
- [ ] `StateM Nat Bool` is equal to `Nat → Nat × Bool`
- [ ] `get : StateM Nat Nat` returns the current state, and leaves it unchanged
- [ ] The result of `set 3 : StateM Nat Unit` does not depend on the current
      state

<details>
<summary>Answer</summary>

All of them except the second one. In `StateM σ α`, given an initial state of type
`σ`, we get a pair made of a value of type `α` *first*, and of a new state of type
`σ`.

</details>

### 6. Running a stateful computation

Remember that `Count.fibStateM' (n : Nat) : CounterM Nat` (with
`CounterM := StateM Nat`) computes `fib n` and increases the count by one for
every call to `Count.fibStateM'`. We have:

```lean
#eval (Count.fibStateM' 4) 0
-- (3, 9)
```

Which results are correct?

- [ ] `#eval (Count.fibStateM' 4).run 0` gives `(3, 9)`
- [ ] `#eval (Count.fibStateM' 4).run' 0` gives `(3, 9)`
- [ ] `#eval (Count.fibStateM' 4).run' 0` gives `3`
- [ ] `#eval (Count.fibStateM' 4).run 10` gives `(3, 19)`
- [ ] `#eval (Count.fibStateM' 4).run 10` gives `(13, 9)`

<details>
<summary>Answer</summary>

The first, third and fourth ones. `run` is the same as the function call, and
`run'` only keeps the value. The initial state is the initial count: the value is
the same, but 9 is added to the count.

</details>

The `Option` monad
--------------------------------------------------------------------------------

### 7. Chaining failures

With the definition below:

```lean
def half? (n : Nat) : Option Nat :=
  if n % 2 = 0 then some (n / 2) else none
```

which `do` blocks (of type `Option Nat`) evaluate to `some 5`?

- [ ] `do let a ← half? 20; half? a`
- [ ] `do let a ← half? 10; return a`
- [ ] `do let _ ← half? 5; return 5`
- [ ] `do let _ ← half? 3; half? 10`

<details>
<summary>Answer</summary>

The first and second ones. In the last two, the first action is `none`: the
computation fails right away, the rest of the block doesn't matter, and the result
is `none`.

</details>

Monad transformers
--------------------------------------------------------------------------------

### 8. Equal by definition

Which theorems does Lean accept?

- [ ] `example : StateT Nat Option Nat = (Nat → Option (Nat × Nat)) := rfl`
- [ ] `example : StateT Nat Option Nat = Option (Nat → Nat × Nat) := rfl`
- [ ] `example : StateM Nat Nat = StateT Nat Id Nat := rfl`
- [ ] `example : StateM Nat Nat = (Nat → Nat × Nat) := rfl`
- [ ] `example : StateT Nat Option Nat = StateM Nat (Option Nat) := rfl`

<details>
<summary>Answer</summary>

The first, third and fourth ones. `StateT σ m α` is `σ → m (α × σ)`, and `StateM σ`
is `StateT σ Id`. On the other hand, `StateM Nat (Option Nat)` is
`Nat → Option Nat × Nat`: the computation always produces a new state, even when
the value is `none`.

</details>

Theory
--------------------------------------------------------------------------------

### 9. Signatures

For any monad `m`, which statements are true?

- [ ] `pure : α → m α`
- [ ] `bind : m α → (α → m β) → m β`
- [ ] `bind : (α → β) → m α → m β`
- [ ] `ma >>= f` is a notation for `bind ma f`

<details>
<summary>Answer</summary>

All of them except the third one. `bind` "extracts" a value of type `α` from
`ma : m α` and feeds it to `f`, whose result is already in the monad.

</details>

### 10. Bind in `Option`

Which expressions evaluate to `some 4`?

- [ ] `some 3 >>= fun a => some (a + 1)`
- [ ] `(none : Option Nat) >>= fun _ => some 4`
- [ ] `some 4 >>= pure`
- [ ] `some 3 >>= fun _ => (none : Option Nat)`
- [ ] `pure 4 >>= fun a => if a < 256 then some a else none`

<details>
<summary>Answer</summary>

The first, third and last ones. `none >>= f` is `none` whatever `f`, and
`some a >>= f` is `f a`. In `Option`, `pure` is `some`.

</details>
