/- Arithmetic on numbers of many sizes. The browser build does not use the GMP library, so its own
   big-number code has to agree with the official build's, in compiled code and in the kernel. -/

def next (s : Nat) : Nat := (s * 6364136223846793005 + 1442695040888963407) % 2 ^ 64

def big (seed limbs : Nat) : Nat := Id.run do
  let mut s := seed
  let mut r := 0
  for _ in [0:limbs] do
    s := next s
    r := r * 2 ^ 64 + s
  return r

def mix (h n : Nat) : Nat := (h * 1000003 + n) % (2 ^ 127 - 1)

def natSum : Nat := Id.run do
  let mut h := 1
  for i in [1:400] do
    let a := big i (i % 23 + 1)
    let b := big (i + 1000) (i % 11 + 1)
    for v in [a + b, a - b, b - a, a * b, a / b, a % b, a / 0, a % 0, Nat.gcd a b, a &&& b, a ||| b,
              a ^^^ b, a >>> (i % 200), a <<< (i % 200), Nat.log2 a, b ^ (i % 5)] do
      h := mix h v
    h := mix h (if a < b then 1 else 0)
    h := mix h (if a == b then 1 else 0)
    unless a / b * b + a % b == a do h := mix h 7
  return h

def intSum : Nat := Id.run do
  let mut h := 1
  for i in [1:400] do
    let a : Int := big i (i % 9 + 1) * (if i % 2 == 0 then 1 else -1)
    let b : Int := big (i + 77) (i % 5 + 1) * (if i % 3 == 0 then 1 else -1)
    for v in [a + b, a - b, a * b, a / b, a % b, a.tdiv b, a.tmod b, a.fdiv b, a.fmod b] do
      h := mix h v.natAbs
      h := mix h (if v < 0 then 1 else 0)
  return h

#eval natSum
#eval intSum
#eval (big 5 3, big 6 2, big 5 3 / big 6 2, big 5 3 % big 6 2)
#eval 2 ^ 521 - 1
#eval (2 ^ 521 - 1 : Nat) % 1000000007
#eval (toString (3 ^ 2000)).length

-- The same operations, computed by the kernel.
example : 123456789012345678901234567890 * 987654321098765432109876543210
    = 121932631137021795226185032733622923332237463801111263526900 := by decide
example : 3 ^ 200 % 2 ^ 130 = 3 ^ 200 - 3 ^ 200 / 2 ^ 130 * 2 ^ 130 := by decide
example : Nat.gcd (2 ^ 200 - 1) (2 ^ 120 - 1) = 2 ^ 40 - 1 := by decide
example : (2 ^ 250 + 12345) >>> 70 = (2 ^ 250 + 12345) / 2 ^ 70 := by decide
example : (2 ^ 200 - 1) &&& (2 ^ 130 + 5) = 2 ^ 130 + 5 := by decide
-- These are false and must stay errors.
example : 2 ^ 200 % 7 = 3 := by decide
example : (2 ^ 128 : Nat) = 2 ^ 128 + 1 := by decide
example : (2 ^ 64 : Nat) * 2 ^ 64 = 2 ^ 64 := rfl
