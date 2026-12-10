
Lean ODEs
================================================================================


```lean4
namespace ODE
```


Introduction
--------------------------------------------------------------------------------

We develop a numeric solver for scalar differential equations

$$
\dot{x} = f(t, x), t \in \mathbb{R}, x \in \mathbb{R}.
$$

Given the function `f`, an initial value `x0`,
an initial time `t0`, a final time `t1` and a time step
`dt`, we compute a finite sequence of pairs $(t_n, x_n)$
determined by the explicit Euler update rules:

$$
t_{n+1} = t_n + dt
$$

$$
x_{n+1} = x_n + f(t_n, x_n) dt
$$

We start with $(t_0, x_0)$ as the first pair and end the sequence as soon as
we reach the first `n` for which `t_f ≤ t_{n}`.


Basic solver
--------------------------------------------------------------------------------

```lean4
namespace V0
```

Implement a function `step` that performs a one-step update to the pair `(t, x)`:

```lean4
def step (f : Float → Float → Float) (t x dt : Float) : Float × Float :=
  sorry
```

Use this function to implement the solver using a `do` block of that
represents a term of type `Id (List (Float × Float))` in order to have
an implementation based on loops (instead of recursion).

```lean4
def solve (f : Float → Float → Float) (x : Float) (t0 t1 : Float) (dt : Float) :
    List (Float × Float) := Id.run do
  sorry
```

Test your solver with the following examples:

```lean4
def sqr_x (t x : Float) : Float :=
  let _ := t
  x ^ 2

def sqrt_x (t x : Float) : Float :=
  let _ := t
  Float.sqrt x

def sin_t (t x : Float) : Float :=
  let _ := x
  Float.sin t

#eval solve (f := sqr_x) (x := 1.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- [(0.000000, 1.000000),
--  (0.100000, 1.100000),
--  (0.200000, 1.221000),
--  (0.300000, 1.370084),
--  (0.400000, 1.557797),
--  (0.500000, 1.800470),
--  (0.600000, 2.124640),
--  (0.700000, 2.576049),
--  (0.800000, 3.239652),
--  (0.900000, 4.289186),
--  (1.000000, 6.128898),
--  (1.100000, 9.885238)]

#eval solve (f := sqrt_x) (x := 1.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- [(0.000000, 1.000000),
--  (0.100000, 1.100000),
--  (0.200000, 1.204881),
--  (0.300000, 1.314648),
--  (0.400000, 1.429306),
--  (0.500000, 1.548860),
--  (0.600000, 1.673313),
--  (0.700000, 1.802669),
--  (0.800000, 1.936933),
--  (0.900000, 2.076107),
--  (1.000000, 2.220194),
--  (1.100000, 2.369197)]

#eval solve (f := sin_t) (x := 0.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- [(0.000000, 0.000000),
--  (0.100000, 0.000000),
--  (0.200000, 0.009983),
--  (0.300000, 0.029850),
--  (0.400000, 0.059402),
--  (0.500000, 0.098344),
--  (0.600000, 0.146287),
--  (0.700000, 0.202751),
--  (0.800000, 0.267173),
--  (0.900000, 0.338908),
--  (1.000000, 0.417241),
--  (1.100000, 0.501388)]


end V0
```

Evaluation count
--------------------------------------------------------------------------------

```lean4
namespace V1
```

We now want to develop a solver that provides the previous solution as well
as the number of times that the `f` function was evaluated. We will pack this
information into a result, of type `Result`.

```lean4
structure Result where
  count : Nat
  sol : List (Float × Float)
```

Given the notation `CounterM` for the monad

```lean4
abbrev CounterM := StateM Nat
```

develop a function `counted` that builds from any classic vector field `f`
the corresponding vector field that increment the count state by one each
time that it is called.

```lean4
def counted (f : Float → Float → Float) : Float → Float → CounterM Float :=
  sorry

def sqr_x := counted V0.sqr_x
def sqrt_x := counted V0.sqrt_x
def sin_t := counted V0.sin_t
```

Adapt the implementation of `step` accordingly.

```lean4
def step (f : Float → Float → CounterM Float) (t x dt : Float) :
    CounterM (Float × Float) := do
  sorry
```

Implement a function `solveAux` that adapts `solve` to this context.

```lean4
def solveAux (f : Float → Float → CounterM Float) (x : Float) (t0 t1 : Float) (dt : Float) :
    CounterM Result := do
  sorry
```

Use `solveAux` to provide a solver that merely outputs a `Result`.

```lean4
def solve (f : Float → Float → CounterM Float) (x : Float) (t0 t1 : Float) (dt : Float) :
    Result :=
  sorry
```

Test your solver using the following examples:

```lean4
#eval solve (f := sqr_x) (x := 1.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- { count := 11,
--   sol := [(0.000000, 1.000000),
--           (0.100000, 1.100000),
--           (0.200000, 1.221000),
--           (0.300000, 1.370084),
--           (0.400000, 1.557797),
--           (0.500000, 1.800470),
--           (0.600000, 2.124640),
--           (0.700000, 2.576049),
--           (0.800000, 3.239652),
--           (0.900000, 4.289186),
--           (1.000000, 6.128898),
--           (1.100000, 9.885238)] }

#eval solve (f := sqrt_x) (x := 1.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- { count := 11,
--   sol := [(0.000000, 1.000000),
--           (0.100000, 1.100000),
--           (0.200000, 1.204881),
--           (0.300000, 1.314648),
--           (0.400000, 1.429306),
--           (0.500000, 1.548860),
--           (0.600000, 1.673313),
--           (0.700000, 1.802669),
--           (0.800000, 1.936933),
--           (0.900000, 2.076107),
--           (1.000000, 2.220194),
--           (1.100000, 2.369197)] }

#eval solve (f := sin_t) (x := 0.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- { count := 11,
--   sol := [(0.000000, 0.000000),
--           (0.100000, 0.000000),
--           (0.200000, 0.009983),
--           (0.300000, 0.029850),
--           (0.400000, 0.059402),
--           (0.500000, 0.098344),
--           (0.600000, 0.146287),
--           (0.700000, 0.202751),
--           (0.800000, 0.267173),
--           (0.900000, 0.338908),
--           (1.000000, 0.417241),
--           (1.100000, 0.501388)] }




end V1
```

Partial vector fields
--------------------------------------------------------------------------------

```lean4
namespace V2
```

We modify the signature of our vector fields to account for functions
who a defined for a subset of the $(t, x) \in \mathbb{R}\times \mathbb{R}$.

```lean4
def sqr_x? (t x : Float) : Option Float :=
  let _ := t
  if Float.abs x <= 1e7 then some (x ^ 2) else none

def sqrt_x? (t x : Float) : Option Float :=
  let _ := t
  if x >= 0 then some (Float.sqrt x) else none

def sin_t? (t x : Float) : Option Float :=
  let _ := x
  some (Float.sin t)
```

We know intend to develop a solver that will still count the number of
calls to the vector fields and produce a sequence of values until the
final time is reached or the solution gets out of the domain, in which
case we will provide the solution up to this point.

We want to introduce new monad `CounterFailM` to perform these computation,
that combines `Option` and `State`. Which one of the definition
`abbrev CounterFailM := StateT Nat Option` or
`abbrev CounterFailM := OptionT StateM Nat` seems more appropriate?
(Have a look at the definition of `StateM` and `OptionT` and at the two
`examples` below that explicit what these monads represents)


```lean4
abbrev CounterM := StateM Nat
abbrev CounterFailM := sorry

#print StateM
-- @[reducible] def StateM.{u} : Type u → Type u → Type u :=
-- fun σ α => StateT σ Id α

#print StateT
-- @[implicit_reducible] def StateT.{u, v} : Type u → (Type u → Type v) → Type u → Type (max u v) :=
-- fun σ m α => σ → m (α × σ)

example {α : Type} : (StateT Nat Option α) = (Nat → Option (α × Nat)) := by rfl

#print OptionT
-- @[implicit_reducible] def OptionT.{u, v} : (Type u → Type v) → Type u → Type v :=
-- fun m α => m (Option α)

example {α : Type} : OptionT CounterM α = (Nat → (Option) α × Nat) := by rfl

/-
Adapt the `counted` function that given a vector field with a partial domain
produces a function whose output is in `CounterFailM Float`.
-/

def counted (f : Float → Float → Option Float) : Float → Float → CounterFailM Float :=
  sorry

def sqr_x := counted sqr_x?
def sqrt_x := counted sqrt_x?
def sin_t := counted sin_t?
```

Adap the `step` function:

```lean4
def step (f : Float → Float → CounterFailM Float) (t x dt : Float) : CounterFailM (Float × Float) := do
  sorry
```

Adapt `solveAux` into a `solveAuxFail` with the signature below.

Note: in the do blocks associated to the `Option` and `OptionT m` monads,
if you don't want the failure of a step to immediately fail the function,
you can catch the failure and handle it:

```lean
try
    -- do something that may fail
catch _ : Unit =>
    -- if that failed, do that
```

```lean4
structure Result where
  count : Nat := 0
  sol : List (Float × Float) := []

def solveAuxFail (f : Float → Float → CounterFailM Float) (x : Float) (t0 t1 : Float) (dt : Float) :
    CounterFailM Result := do
  let mut samples := [(t0, x)]
  let mut (t, x) := (t0, x)
  while t < t1 do
    try
      (t, x) ← (step f t x dt)
      samples := (t, x) :: samples
    catch _ : Unit =>
      break
  let count ← get
  return { count := count, sol := samples.reverse }
```

Note that `solveAuxFail`, despite its type signature, actually **cannot fail**.
Wrap its usage into a `solveAux` function that reflects that more acurately:

```lean4
def solveAux (f : Float → Float → CounterFailM Float) (x : Float) (t0 t1 : Float) (dt : Float) : CounterM Result := do
  sorry
```

Use `solveAux` to provide the final `solve`:

```lean4
def solve (f : Float → Float → CounterFailM Float) (x : Float) (t0 t1 : Float) (dt : Float) : Result :=
  sorry
```

Test you solver with the following examples:

```lean4
#eval solve (f := sqr_x) (x := 1.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- { count := 11,
--   sol := [(0.000000, 1.000000),
--           (0.100000, 1.100000),
--           (0.200000, 1.221000),
--           (0.300000, 1.370084),
--           (0.400000, 1.557797),
--           (0.500000, 1.800470),
--           (0.600000, 2.124640),
--           (0.700000, 2.576049),
--           (0.800000, 3.239652),
--           (0.900000, 4.289186),
--           (1.000000, 6.128898),
--           (1.100000, 9.885238)] }
```

Here there is a finite-time explosition, before the expected final time.

```lean4
#eval solve (f := sqr_x) (x := 1.0) (t0 := 0.0) (t1 := 100.0) (dt := 1.0)
-- { count := 7,
--   sol := [(0.000000, 1.000000),
--           (1.000000, 2.000000),
--           (2.000000, 6.000000),
--           (3.000000, 42.000000),
--           (4.000000, 1806.000000),
--           (5.000000, 3263442.000000),
--           (6.000000, 10650056950806.000000)] }

#eval solve (f := sqrt_x) (x := 1.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- { count := 11,
--   sol := [(0.000000, 1.000000),
--           (0.100000, 1.100000),
--           (0.200000, 1.204881),
--           (0.300000, 1.314648),
--           (0.400000, 1.429306),
--           (0.500000, 1.548860),
--           (0.600000, 1.673313),
--           (0.700000, 1.802669),
--           (0.800000, 1.936933),
--           (0.900000, 2.076107),
--           (1.000000, 2.220194),
--           (1.100000, 2.369197)] }
```

Here we start out of the domain of definition of the vector field

```lean4
#eval solve (f := sqrt_x) (x := -1.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- { count := 1, sol := [(0.000000, -1.000000)] }

#eval solve (f := sin_t) (x := 0.0) (t0 := 0.0) (t1 := 1.0) (dt := 0.1)
-- { count := 11,
--   sol := [(0.000000, 0.000000),
--           (0.100000, 0.000000),
--           (0.200000, 0.009983),
--           (0.300000, 0.029850),
--           (0.400000, 0.059402),
--           (0.500000, 0.098344),
--           (0.600000, 0.146287),
--           (0.700000, 0.202751),
--           (0.800000, 0.267173),
--           (0.900000, 0.338908),
--           (1.000000, 0.417241),
--           (1.100000, 0.501388)] }


end V2

end ODE
```
