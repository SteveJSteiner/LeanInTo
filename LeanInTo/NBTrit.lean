/-
  NBTrit.lean - Four-valued "nbtrit" signal type for balanced-ternary memory designs

  This module defines a four-valued signal type with constructors:
  - neg: negative signal (-1)
  - zero: neutral signal (0)
  - pos: positive signal (+1)
  - null: no signal/high-impedance state

  The update function implements a state-accumulation rule where:
  - null acts as identity
  - conflicts between pos and neg collapse to zero
  - otherwise the prior state is preserved
-/

namespace LeanInTo.NBTrit

/-- Four-valued signal type for balanced-ternary memory -/
inductive NBTrit : Type where
  | neg  : NBTrit  -- Negative signal (-1)
  | zero : NBTrit  -- Neutral/ground signal (0)
  | pos  : NBTrit  -- Positive signal (+1)
  | null : NBTrit  -- No signal/high-impedance
  deriving Repr, DecidableEq

open NBTrit

/--
  State-accumulation update function.

  Given a current state and an incoming signal, compute the new state:
  - If incoming is null, preserve current state (null is identity)
  - If current is null, accept the incoming signal
  - If pos and neg conflict, collapse to zero
  - Otherwise, preserve the prior (current) state
-/
def update : NBTrit → NBTrit → NBTrit
  | a, null => a          -- null is identity on the right
  | null, b => b          -- null state accepts any non-null signal
  | pos, neg => zero      -- conflict: pos ← neg collapses to zero
  | neg, pos => zero      -- conflict: neg ← pos collapses to zero
  | a, _ => a             -- otherwise preserve prior state

/-! ## Property 1: null-identity -/

/-- Proof that null acts as a right identity for update -/
theorem update_null_right (a : NBTrit) : update a null = a := by
  cases a <;> rfl

/-- Proof that null acts as a left identity for null -/
theorem update_null_left : update null null = null := by
  rfl

/-- For non-null signals, null state accepts the signal -/
theorem update_null_left_nonnull (b : NBTrit) (h : b ≠ null) :
    update null b = b := by
  cases b <;> (first | rfl | contradiction)

/-! ## Property 2: Totality (no overflow/saturation) -/

/--
  Proof that update always returns a value in NBTrit.

  This is automatically guaranteed by Lean's type system - the function
  has type NBTrit → NBTrit → NBTrit, which means it must return an NBTrit
  for all inputs. This theorem makes the totality explicit.
-/
theorem update_total (a b : NBTrit) : ∃ c : NBTrit, update a b = c := by
  exists (update a b)

/--
  Alternative formulation: update is a total function (always produces a result).
  For any inputs a and b, there exists an output c.
-/
theorem update_is_total : ∀ (a b : NBTrit), ∃ (c : NBTrit), update a b = c := by
  intros a b
  exists (update a b)

/--
  The result of update is always a valid NBTrit value.
  This is a tautology in Lean's type system, but we state it for completeness.
-/
theorem update_produces_nbtrit (a b : NBTrit) :
    (update a b = neg) ∨ (update a b = zero) ∨ (update a b = pos) ∨ (update a b = null) := by
  cases a <;> cases b <;> simp [update]

/-! ## Property 3: Commutativity analysis -/

/--
  The update function is NOT commutative.

  Counterexample: update zero pos ≠ update pos zero
  - update zero pos = zero (preserve prior state)
  - update pos zero = pos (preserve prior state)

  This demonstrates that update has stateful semantics where order matters:
  the first argument represents the current state, and the second represents
  the incoming signal.
-/
theorem update_not_commutative : ∃ a b : NBTrit, update a b ≠ update b a := by
  -- Witness: a = zero, b = pos
  refine ⟨zero, pos, ?_⟩
  -- Prove update zero pos ≠ update pos zero
  -- update zero pos = zero, update pos zero = pos
  simp [update]

/--
  Explicit counterexample showing non-commutativity.
  update zero pos = zero, but update pos zero = pos.
-/
example : update zero pos ≠ update pos zero := by
  decide

/--
  When null is on the right, it preserves the left value.
  When null is on the left (and right is non-null), it takes the right value.
-/
theorem update_null_symmetric (a : NBTrit) (h : a ≠ null) :
    update a null = a ∧ update null a = a := by
  cases a <;> (first | decide | contradiction)

/--
  Conflicts are commutative (both orderings collapse to zero).
-/
theorem update_conflict_commutative :
    update pos neg = update neg pos := by
  rfl

/--
  Same-value updates are commutative (since both preserve the value).
-/
theorem update_same_commutative (a : NBTrit) :
    update a a = update a a := by
  rfl

/-! ## Additional useful properties -/

/--
  Updating with the same value preserves that value.
-/
theorem update_idempotent (a : NBTrit) : update a a = a := by
  cases a <;> rfl

/--
  The conflict cases are explicit.
-/
theorem update_pos_neg : update pos neg = zero := by rfl
theorem update_neg_pos : update neg pos = zero := by rfl

/--
  When neither argument is null and there's no conflict,
  the result is the first argument (prior state preserved).
-/
theorem update_preserves_prior_non_conflict (a b : NBTrit)
    (ha : a ≠ null) (hb : b ≠ null) (hnc : ¬(a = pos ∧ b = neg ∨ a = neg ∧ b = pos)) :
    update a b = a := by
  cases a <;> cases b <;> simp [update] at * <;>
    first | rfl | contradiction

/-! ## Example evaluations

  Demonstration that update correctly implements the state-accumulation semantics:

  - update pos null  = pos   (null preserves state)
  - update null pos  = pos   (null accepts signal)
  - update pos neg   = zero  (conflict)
  - update neg pos   = zero  (conflict)
  - update pos pos   = pos   (same value preserved)
  - update zero pos  = zero  (prior state preserved)
  - update pos zero  = pos   (prior state preserved)
-/

end LeanInTo.NBTrit
