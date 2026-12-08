# Quiz 8: Session 04

Each question has **one or more** correct answers. Click on "Answer" to check
your choices.

`do` blocks, `IO` and `Id` monads
--------------------------------------------------------------------------------

### 1. Actions are values

Consider the definition below:

```lean
def twice : IO Unit := do
  let hello := IO.println "Hello"
  hello
  hello
```

Which statements are true?

- [ ] `#eval twice` prints `Hello` twice
- [ ] `#eval twice` prints `Hello` three times
- [ ] The line `let hello := IO.println "Hello"` prints nothing by itself
- [ ] With `let hello ← IO.println "Hello"` instead, Lean rejects the definition

<details>
<summary>Answer</summary>

All of them except the second one. With `:=`, `hello` is the action itself, which
can be executed as many times as we want. With `←`, the action is executed right
away and `hello` is its result, the unit `()`, which is not an action.

</details>

### 2. What is mutable?

What does `#eval f` print?

```lean
def f : IO Unit := do
  let mut xs := [1, 2]
  let ys := xs
  xs := 0 :: xs
  IO.println s!"{xs} {ys}"
```

- [ ] `[0, 1, 2] [0, 1, 2]`
- [ ] `[0, 1, 2] [1, 2]`
- [ ] `[1, 2] [1, 2]`
- [ ] Nothing: Lean rejects the definition

<details>
<summary>Answer</summary>

`[0, 1, 2] [1, 2]`. The *variable* `xs` is mutable, but the *data* is not: the list
`[1, 2]` is never modified. `xs := 0 :: xs` builds a new list and binds `xs` to it,
while `ys` still refers to the original list.

</details>

### 3. Three stars

Which definitions print exactly three stars?

- [ ] A

  ```lean
  def a : IO Unit := do
    let mut i := 0
    while i < 3 do
      IO.println "*"
      i := i + 1
  ```

- [ ] B

  ```lean
  def b : IO Unit := do
    let mut i := 0
    while i ≤ 3 do
      IO.println "*"
      i := i + 1
  ```

- [ ] C

  ```lean
  def c : IO Unit := do
    let mut i := 0
    repeat
      IO.println "*"
      i := i + 1
      if i = 3 then break
  ```

- [ ] D

  ```lean
  def d : IO Unit := do
    let mut i := 0
    repeat
      if i = 3 then break
      IO.println "*"
      i := i + 1
  ```

- [ ] E

  ```lean
  def e : IO Unit := do
    for _ in 0...4 do
      IO.println "*"
  ```

<details>
<summary>Answer</summary>

A, C and D. B prints a fourth star for `i = 3`, and E prints four stars, for `0`,
`1`, `2` and `3`.

</details>

### 4. Living in `Id`

Which definitions does Lean accept?

- [ ] `def x : Id Nat := 42`
- [ ] `def y : Nat := (pure 42 : Id Nat)`
- [ ] `def z : Nat := Id.run (pure 42)`
- [ ] `def w : Id Unit := IO.println "x"`

<details>
<summary>Answer</summary>

The first three ones. `Id Nat` is equal to `Nat` by definition, and `pure` in `Id`
does nothing. But `IO Unit` is not `Id Unit`: `Id` cannot perform `IO` operations.

</details>

The state monad
--------------------------------------------------------------------------------

### 5. What do we count?

Remember the three counting versions of the naive Fibonacci function of the
session:

```lean
def Count.fib' (n : Nat) : (Nat × Nat) :=
  match n with
  | 0 => (0, 1)
  | 1 => (1, 1)
  | k + 2 =>
    let (fk, c1) := fib' k
    let (fk1, c2) := fib' (k + 1)
    (fk + fk1, c1 + c2)

def Count.fib (n : Nat) (count : Nat) : (Nat × Nat) :=
  match n with
  | 0 => (0, count + 1)
  | 1 => (1, count + 1)
  | k + 2 =>
    let (fk, c1) := fib k count
    let (fk1, c2) := fib (k + 1) c1
    (fk + fk1, c2)

def Count.fibState (n : Nat) : Nat → Nat × Nat := fun (count : Nat) =>
  match n with
  | 0 => (0, count + 1)
  | 1 => (1, count + 1)
  | k + 2 =>
    let count := count + 1
    let (fk, c1) := fibState k count
    let (fk1, c2) := fibState (k + 1) c1
    (fk + fk1, c2)
```

Which results are correct?

- [ ] `Count.fib' 4` is `(3, 9)`
- [ ] `Count.fib' 4` is `(3, 5)`
- [ ] `Count.fib 4 5` is `(3, 10)`
- [ ] `Count.fibState 4 0` is `(3, 9)`

<details>
<summary>Answer</summary>

All of them except the first one. `Count.fib'` and `Count.fib` only count the calls
that end up in the `0` and `1` branches (5 for `n = 4`), and `Count.fib` adds them
to the initial count. `Count.fibState` also counts the calls in the `k + 2` branch,
that is every call (9 for `n = 4`).

</details>

### 6. Homemade helpers

Which definitions are valid *and* behave like `get`, `set n` and `modify f` in
`StateM Nat`?

- [ ] `def myGet : StateM Nat Nat := fun c => (c, c)`
- [ ] `def myGet' : StateM Nat Nat := fun c => (c, 0)`
- [ ] `def mySet (n : Nat) : StateM Nat Unit := fun _ => ((), n)`
- [ ] `def mySet' (n : Nat) : StateM Nat Unit := fun c => ((), c)`
- [ ] `def myModify (f : Nat → Nat) : StateM Nat Unit := do let c ← get; set (f c)`

<details>
<summary>Answer</summary>

`myGet`, `mySet` and `myModify`. The other two are valid, but `myGet'` resets the
state to `0`, and `mySet'` leaves the state unchanged, ignoring `n`.

</details>

The `Option` monad
--------------------------------------------------------------------------------

### 7. Loops that may fail

Consider the definition below:

```lean
def sum? (xs : List (Option Nat)) : Option Nat := do
  let mut s := 0
  for x? in xs do
    s := s + (← x?)
  return s
```

Which results are correct?

- [ ] `sum? [some 1, some 2]` is `some 3`
- [ ] `sum? []` is `some 0`
- [ ] `sum? [some 1, none, some 2]` is `some 3`
- [ ] `sum? [none]` is `none`

<details>
<summary>Answer</summary>

All of them except the third one, which is `none`: as soon as one `← x?` meets
`none`, the whole computation fails. Loops and mutable variables work in any monad,
not only in `IO`.

</details>

### 8. Getting rid of nested matches

With the definition below:

```lean
def half? (n : Nat) : Option Nat :=
  if n % 2 = 0 then some (n / 2) else none
```

which definitions are valid and equivalent to the following one?

```lean
def quarter? (n : Nat) : Option Nat :=
  match half? n with
  | none => none
  | some a => half? a
```

- [ ] `def q1 (n : Nat) : Option Nat := half? n >>= half?`
- [ ] `def q2 (n : Nat) : Option Nat := do let a ← half? n; half? a`
- [ ] `def q3 (n : Nat) : Option Nat := half? (half? n)`
- [ ] `def q4 (n : Nat) : Option Nat := (half? n).bind half?`
- [ ] `def q5 (n : Nat) : Option Nat := half? n >>= fun a => some (half? a)`

<details>
<summary>Answer</summary>

`q1`, `q2` and `q4`. `half?` expects a `Nat`, not an `Option Nat` (`q3`), and
in `q5`, `some (half? a)` is an `Option (Option Nat)`. `Option.bind` is the `bind`
of the `Option` monad, here used with the dot syntax.

</details>

Monad transformers
--------------------------------------------------------------------------------

### 9. Terms of `StateT Nat Option Nat`

Which definitions does Lean accept?

- [ ] `def t1 : StateT Nat Option Nat := fun n => some (n, n)`
- [ ] `def t2 : StateT Nat Option Nat := fun _ => none`
- [ ] `def t3 : StateT Nat Option Nat := failure`
- [ ] `def t4 : StateT Nat Option Nat := get`
- [ ] `def t5 : StateT Nat Option Nat := fun n => (some n, n)`
- [ ] `def t6 : StateT Nat Option Nat := modify (· + 1)`

<details>
<summary>Answer</summary>

All of them except the last two. A term of `StateT Nat Option Nat` is a function of
type `Nat → Option (Nat × Nat)`: `t5` returns an `Option Nat × Nat` instead. In
`t6`, `modify` returns the unit `()`, not a `Nat`.

</details>

Theory
--------------------------------------------------------------------------------

### 10. Bind in the state monad

Given `ma : StateM Nat Nat` and `f : Nat → StateM Nat Nat`, which definitions are
valid and equal to `ma >>= f`?

- [ ] `fun s => let (a, s') := ma s; f a s'`
- [ ] `fun s => let (a, _) := ma s; f a s`
- [ ] `fun s => f (ma s).1 (ma s).2`
- [ ] `fun s => let (a, s') := ma s; (f a s').1`

<details>
<summary>Answer</summary>

The first and third ones, which are the same thing: `ma` is run with the initial
state, then `f` is applied to its value *and* to the new state. The second one
forgets the state update made by `ma`, and the last one only returns a value,
without a new state: it doesn't even have the right type.

</details>
