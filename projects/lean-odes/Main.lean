

namespace ODE

namespace V0

def step (f : Float → Float → Float) (t x dt : Float) : Float × Float :=
  let dx := dt * (f t x)
  let x_next := x + dx
  let t_next := t + dt
  (t_next, x_next)

def solve (f : Float → Float → Float) (x : Float) (t0 t1 : Float) (dt : Float) :
    List (Float × Float) := Id.run do
  let mut samples := [(t0, x)]
  let mut (t, x) := (t0, x)
  while t < t1 do
    (t, x) := step f t x dt
    samples := (t, x) :: samples
  return samples.reverse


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

namespace V1

structure Result where
  count : Nat
  sol : List (Float × Float)

abbrev CounterM := StateM Nat

def counted (f : Float → Float → Float) : Float → Float → CounterM Float :=
  fun (t x : Float) => do
    modify (· + 1)
    return f t x

def sqr_x := counted V0.sqr_x
def sqrt_x := counted V0.sqrt_x
def sin_t := counted V0.sin_t

def step (f : Float → Float → CounterM Float) (t x dt : Float) : CounterM (Float × Float) := do
  let dx := dt * (← f t x)
  let x_next := x + dx
  let t_next := t + dt
  return (t_next, x_next)

def solveAux (f : Float → Float → CounterM Float) (x : Float) (t0 t1 : Float) (dt : Float) : CounterM Result := do
  let mut samples := [(t0, x)]
  let mut (t, x) := (t0, x)
  while t < t1 do
    (t, x) ← (step f t x dt)
    samples := (t, x) :: samples
  let count ← get
  return { count := count, sol := samples.reverse }

def solve (f : Float → Float → CounterM Float) (x : Float) (t0 t1 : Float) (dt : Float) : Result :=
  (solveAux f x t0 t1 dt).run' 0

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

namespace V2


def sqr_x? (t x : Float) : Option Float :=
  let _ := t
  if Float.abs x <= 1e7 then some (x ^ 2) else none

def sqrt_x? (t x : Float) : Option Float :=
  let _ := t
  if x >= 0 then some (Float.sqrt x) else none

def sin_t? (t x : Float) : Option Float :=
  let _ := x
  some (Float.sin t)

abbrev CounterM := StateM Nat

#print OptionT
-- @[implicit_reducible] def OptionT.{u, v} : (Type u → Type v) → Type u → Type v :=
-- fun m α => m (Option α)

-- abbrev CounterFailM := StateT Nat Option
example {α : Type} : (StateT Nat Option α) = (Nat → Option (α × Nat)) := by rfl

abbrev CounterFailM := OptionT CounterM
example {α : Type} : CounterFailM α = (Nat → (Option) α × Nat) := by rfl

def counted (f : Float → Float → Option Float) : Float → Float → CounterFailM Float :=
  fun (t x : Float) => do
    modify (· + 1)
    fun count => (f t x, count)

def sqr_x := counted sqr_x?
def sqrt_x := counted sqrt_x?
def sin_t := counted sin_t?

def step (f : Float → Float → CounterFailM Float) (t x dt : Float) : CounterFailM (Float × Float) := do
  let dx := dt * (← f t x)
  let x_next := x + dx
  let t_next := t + dt
  return (t_next, x_next)

structure Result where
  count : Nat := 0
  sol : List (Float × Float) := []

def solveAuxFail (f : Float → Float → CounterFailM Float) (x : Float) (t0 t1 : Float) (dt : Float) : CounterFailM Result := do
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

def solveAux (f : Float → Float → CounterFailM Float) (x : Float) (t0 t1 : Float) (dt : Float) : CounterM Result := do
  let count ← get
  let result? : Option Result × Nat := (solveAuxFail f x t0 t1 dt).run count
  match result? with
  | (none, _) => return {} -- can't actually happen.
  | (some result, count) =>
    set count
    return result

def solve (f : Float → Float → CounterFailM Float) (x : Float) (t0 t1 : Float) (dt : Float) : Result :=
  (solveAux f x t0 t1 dt).run' 0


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
