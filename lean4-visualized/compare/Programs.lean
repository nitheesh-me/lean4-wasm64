/- Machine numbers, floats, strings, arrays, errors and proofs: what small lesson programs use. -/

#eval (200 : UInt8) + 100
#eval (5 : UInt8) - 6
#eval (2 : UInt64) ^ 63 * 2
#eval (-128 : Int8) / (-1)
#eval (1 : UInt32) <<< 35
#eval (-7 : Int64) % 3
#eval (0.1 + 0.2 : Float)
#eval Float.sqrt 2
#eval (1e308 * 10 : Float)
#eval Float.sin 1.0
#eval (3.99 : Float).toUInt64
#eval Float.floor (-2.5)
#eval "héllo, 𝔸 🎉".length
#eval "héllo, 𝔸 🎉".utf8ByteSize
#eval ("a,b,,c".splitOn ",", "Lean".toUpper, ("abc" < "abd" : Bool), 'λ'.toNat)
#eval hash "Lean"
#eval #[3, 1, 2].qsort (· < ·)
#eval (Array.range 1000).foldl (· + ·) 0

def collatz (n : Nat) : Nat := Id.run do
  let mut n := n
  let mut steps := 0
  while n != 1 do
    n := if n % 2 == 0 then n / 2 else 3 * n + 1
    steps := steps + 1
  return steps
#eval (List.range 30).map fun i => collatz (i + 1)

inductive Tree where
  | leaf
  | node (l : Tree) (x : Nat) (r : Tree)
  deriving Repr, DecidableEq

def Tree.insert : Tree → Nat → Tree
  | leaf, x => node leaf x leaf
  | node l y r, x => if x < y then node (l.insert x) y r else node l y (r.insert x)

#eval [3, 1, 2].foldl Tree.insert .leaf

def risky (n : Nat) : IO Nat := do
  if n > 2 then throw (IO.userError s!"{n} is too big")
  return n
#eval risky 1
#eval risky 5
#eval show IO Unit from do
  let total ← IO.mkRef 0
  for i in [0:10] do total.modify (· + i)
  try discard <| risky 9 catch e => IO.println s!"caught: {e}"
  IO.println (← total.get)

#eval (Task.spawn fun _ => (List.range 1000).sum).get
#eval #[1, 2, 3][7]?

theorem and_swap' (p q : Prop) : p ∧ q → q ∧ p := fun ⟨a, b⟩ => ⟨b, a⟩
#print axioms and_swap'
theorem em' (p : Prop) : p ∨ ¬p := Classical.em p
#print axioms em'
example (a b c : Nat) (h : a < b) : a + c < b + c := by omega
example (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  simp [Nat.add_comm]
example : ∀ n : Fin 20, n.val * n.val < 400 := by decide
theorem unfinished : 1 = 2 := sorry
#print axioms unfinished
example : 1 = 2 := by decide
example (p q : Prop) (h : p) : p ∧ q := by
  constructor
  · exact h
#eval (1 : Nat) + "one"
#check undefinedName
