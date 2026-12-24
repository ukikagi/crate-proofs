import Utf8Width
open Aeneas Aeneas.Std

namespace RFC3629
-- Project the grammar in section 4 onto the first octet.
def lead1 (n : Nat) : Prop := n ≤ 0x7F
def lead2 (n : Nat) : Prop := 0xC2 ≤ n ∧ n ≤ 0xDF
def lead3 (n : Nat) : Prop := 0xE0 ≤ n ∧ n ≤ 0xEF
def lead4 (n : Nat) : Prop := 0xF0 ≤ n ∧ n ≤ 0xF4
def valid (n : Nat) : Prop := lead1 n ∨ lead2 n ∨ lead3 n ∨ lead4 n

-- A relational specification independent of the order of Rust branches.
def width (n k : Nat) : Prop :=
  (k = 0 ∧ ¬ valid n) ∨ (k = 1 ∧ lead1 n) ∨ (k = 2 ∧ lead2 n) ∨
  (k = 3 ∧ lead3 n) ∨ (k = 4 ∧ lead4 n)
end RFC3629

namespace utf8_width
open RFC3629

theorem is_width_0_spec (b : U8) :
    ∃ r, is_width_0 b = .ok r ∧ (r = true ↔ ¬ valid b.val) := by
  unfold is_width_0 MIN_0_1 MAX_0_1 MIN_0_2 valid lead1 lead2 lead3 lead4
  split_ifs <;> simp <;> scalar_tac

theorem is_width_1_spec (b : U8) :
    ∃ r, is_width_1 b = .ok r ∧ (r = true ↔ lead1 b.val) := by
  unfold is_width_1 MAX_1 lead1
  simp

theorem is_width_2_spec (b : U8) :
    ∃ r, is_width_2 b = .ok r ∧ (r = true ↔ lead2 b.val) := by
  unfold is_width_2 MIN_2 MAX_2 lead2
  split <;> simp <;> scalar_tac

theorem is_width_3_spec (b : U8) :
    ∃ r, is_width_3 b = .ok r ∧ (r = true ↔ lead3 b.val) := by
  unfold is_width_3 MIN_3 MAX_3 lead3
  split <;> simp <;> scalar_tac

theorem is_width_4_spec (b : U8) :
    ∃ r, is_width_4 b = .ok r ∧ (r = true ↔ lead4 b.val) := by
  unfold is_width_4 MIN_4 MAX_4 lead4
  split <;> simp <;> scalar_tac

theorem get_width_spec (b : U8) :
    ∃ r, get_width b = .ok r ∧ width b.val r.val := by
  obtain ⟨a, ha, pa⟩ := is_width_1_spec b
  obtain ⟨c, hc, pc⟩ := is_width_2_spec b
  obtain ⟨d, hd, pd⟩ := is_width_3_spec b
  obtain ⟨e, he, pe⟩ := is_width_4_spec b
  simp [get_width, ha, hc, hd, he, pa, pc, pd, pe]
  split_ifs <;> simp [width, valid, *] <;> scalar_tac

theorem get_width_assume_valid_spec (b : U8) (h : valid b.val) :
    ∃ r, get_width_assume_valid b = .ok r ∧ width b.val r.val ∧ 1 ≤ r.val := by
  unfold get_width_assume_valid MAX_1 MAX_2 MAX_3
  unfold valid lead1 lead2 lead3 lead4 at h
  split_ifs <;> simp [width, valid, lead1, lead2, lead3, lead4] <;> scalar_tac

end utf8_width
