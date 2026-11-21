/-!
# E-Rank: first proofs

One file per quest or per small group of quests. Every file builds without `sorry`,
and `#print axioms` on the main results shows only the standard axioms.
-/

namespace Hunter.E

theorem and_swap (p q : Prop) (h : p ∧ q) : q ∧ p :=
  ⟨h.2, h.1⟩

theorem add_zero' (n : Nat) : n + 0 = n := rfl

#print axioms and_swap

end Hunter.E
