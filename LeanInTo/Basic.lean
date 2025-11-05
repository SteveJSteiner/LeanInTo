/-
  Basic.lean - Simple examples to demonstrate Lean functionality
-/

namespace LeanInTo.Basic

/-- A simple function that adds two natural numbers -/
def add (a b : Nat) : Nat := a + b

/-- A simple theorem proving addition is commutative -/
theorem add_comm (a b : Nat) : add a b = add b a := by
  simp [add]
  exact Nat.add_comm a b

/-- The answer to life, the universe, and everything -/
def answer : Nat := 42

/-- A simple inductive type representing a binary tree -/
inductive Tree (α : Type) where
  | leaf : Tree α
  | node : α → Tree α → Tree α → Tree α

/-- Calculate the size of a tree -/
def Tree.size : Tree α → Nat
  | .leaf => 0
  | .node _ left right => 1 + left.size + right.size

/-- Example usage of the Tree type -/
def exampleTree : Tree Nat :=
  .node 1
    (.node 2 .leaf .leaf)
    (.node 3 .leaf .leaf)

#eval exampleTree.size  -- Should output 3

end LeanInTo.Basic
