import Utf8Width
open Aeneas Aeneas.Std

namespace RFC3629
-- Project the grammar in section 4 onto the first octet.
def lead1 (n : Nat) : Prop := n ≤ 0x7F
def lead2 (n : Nat) : Prop := 0xC2 ≤ n ∧ n ≤ 0xDF
def lead3 (n : Nat) : Prop := 0xE0 ≤ n ∧ n ≤ 0xEF
def lead4 (n : Nat) : Prop := 0xF0 ≤ n ∧ n ≤ 0xF4
def valid (n : Nat) : Prop := lead1 n ∨ lead2 n ∨ lead3 n ∨ lead4 n

end RFC3629

namespace utf8_width
open RFC3629

theorem is_width_0_spec (b : U8) :
    (¬ valid b.val ∧ is_width_0 b = .ok true) ∨
    (valid b.val ∧ is_width_0 b = .ok false) := by
  unfold is_width_0 MIN_0_1 MAX_0_1 MIN_0_2 valid lead1 lead2 lead3 lead4
  split_ifs <;> simp <;> scalar_tac

theorem is_width_1_spec (b : U8) :
    (lead1 b.val ∧ is_width_1 b = .ok true) ∨
    (¬ lead1 b.val ∧ is_width_1 b = .ok false) := by
  unfold is_width_1 MAX_1 lead1
  simp
  scalar_tac

theorem is_width_2_spec (b : U8) :
    (lead2 b.val ∧ is_width_2 b = .ok true) ∨
    (¬ lead2 b.val ∧ is_width_2 b = .ok false) := by
  unfold is_width_2 MIN_2 MAX_2 lead2
  split <;> simp <;> scalar_tac

theorem is_width_3_spec (b : U8) :
    (lead3 b.val ∧ is_width_3 b = .ok true) ∨
    (¬ lead3 b.val ∧ is_width_3 b = .ok false) := by
  unfold is_width_3 MIN_3 MAX_3 lead3
  split <;> simp <;> scalar_tac

theorem is_width_4_spec (b : U8) :
    (lead4 b.val ∧ is_width_4 b = .ok true) ∨
    (¬ lead4 b.val ∧ is_width_4 b = .ok false) := by
  unfold is_width_4 MIN_4 MAX_4 lead4
  split <;> simp <;> scalar_tac

theorem get_width_spec (b : U8) :
    (¬ valid b.val ∧ get_width b = .ok 0#usize) ∨
    (lead1 b.val ∧ get_width b = .ok 1#usize) ∨
    (lead2 b.val ∧ get_width b = .ok 2#usize) ∨
    (lead3 b.val ∧ get_width b = .ok 3#usize) ∨
    (lead4 b.val ∧ get_width b = .ok 4#usize) := by
  rcases is_width_1_spec b with ⟨p1, h1⟩ | ⟨n1, h1⟩
  · simp [get_width, h1, p1]
  rcases is_width_2_spec b with ⟨p2, h2⟩ | ⟨n2, h2⟩
  · simp [get_width, h1, h2, p2]
  rcases is_width_3_spec b with ⟨p3, h3⟩ | ⟨n3, h3⟩
  · simp [get_width, h1, h2, h3, p3]
  rcases is_width_4_spec b with ⟨p4, h4⟩ | ⟨n4, h4⟩
  · simp [get_width, h1, h2, h3, h4, p4]
  · simp [get_width, h1, h2, h3, h4, valid, n1, n2, n3, n4]

theorem get_width_assume_valid_spec (b : U8) (h : valid b.val) :
    (lead1 b.val ∧ get_width_assume_valid b = .ok 1#usize) ∨
    (lead2 b.val ∧ get_width_assume_valid b = .ok 2#usize) ∨
    (lead3 b.val ∧ get_width_assume_valid b = .ok 3#usize) ∨
    (lead4 b.val ∧ get_width_assume_valid b = .ok 4#usize) := by
  unfold get_width_assume_valid MAX_1 MAX_2 MAX_3
  unfold valid lead1 lead2 lead3 lead4 at h
  split_ifs <;> simp [lead1, lead2, lead3, lead4] <;> scalar_tac

end utf8_width
