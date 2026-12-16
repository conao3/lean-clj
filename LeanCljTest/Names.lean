namespace LeanCljTest.Names

@[noinline] def qualified.part (n : Nat) : Nat := n + 1
@[noinline] def «qualified.part» (n : Nat) : Nat := n + 10
@[noinline] def «odd:part» (n : Nat) : Nat := n + 100
@[noinline] def odd_x58_part (n : Nat) : Nat := n + 1000

mutual
  @[noinline] def cycleA : Nat → Nat
    | 0 => 4
    | n + 1 => cycleB n

  @[noinline] def cycleB : Nat → Nat
    | 0 => 5
    | n + 1 => cycleA n
end

@[noinline] def cycleA.tc (n : Nat) : Nat := n + 10000

def exerciseNames (n : Nat) : List Nat :=
  [qualified.part n, «qualified.part» n, «odd:part» n, odd_x58_part n, cycleA n, cycleA.tc n]

def camelCase : Nat := 1
def camelCASE : Nat := 2

def declare : Nat := 7
def force : Nat := declare + 1
def «let» (n : Nat) : Nat := if n == 0 then force else n
def nil : Nat := «let» 0

end LeanCljTest.Names
