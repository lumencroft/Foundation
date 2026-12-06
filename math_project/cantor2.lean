import Mathlib

-- 1. 대상의 코드화: 객체는 완결된 함수 공간(ℕ → Bool)이 아닌 유한 알고리즘 코드(Nat)
abbrev Code := Nat

-- 2. 부분 계산 평가기: `some b`는 유한 단계 내 정지한 출력, `none`은 비종료/미정의(⊥)
opaque eval : Code → Nat → Option Bool

-- 3. System T의 유효성 가드 (Val_D): 모든 입력 n에 대해 유한 단계 내 정지(Totality)
def Val_D (e : Code) : Prop :=
  ∀ n : Nat, ∃ b : Bool, eval e n = some b

-- 유효한 알고리즘들로 이루어진 목록
def ValidList (f : Nat → Code) : Prop :=
  ∀ n : Nat, Val_D (f n)

-- 4. ι-번역이 적용된 보호된 전사성: ι(∀ d:D, ∃ k, f k = d) ≡ ∀ d, Val_D d → ∃ k, f k = d
def GuardedSurjective (f : Nat → Code) : Prop :=
  ∀ d : Code, Val_D d → ∃ k : Nat, f k = d

-- 부분 대각선 알고리즘의 입출력 명세: f n n이 b로 정지하면 e_diag n은 !b를 출력
def IsDiagonalCode (f : Nat → Code) (e_diag : Code) : Prop :=
  ∀ (n : Nat) (b : Bool), eval (f n) n = some b → eval e_diag n = some (!b)

-- [정리 1: 전체 목록 가정 시 대각선 코드의 ⊥-격리]
-- 모든 유효 코드를 포괄하는 목록 f 위에서 정의된 대각선 코드 e_diag는
-- 유효성 가드 Val_D를 통과하지 못한다 (즉, 자기 인덱스 k에서 ⊥로 격리됨).
theorem diagonal_code_is_bottom
    (f : Nat → Code)
    (h_valid : ValidList f)
    (h_surj : GuardedSurjective f)
    (e_diag : Code)
    (h_diag : IsDiagonalCode f e_diag) :
    ¬ Val_D e_diag := by
  intro h_val_diag
  -- e_diag가 유효하다고 가정하면, 보호된 전사성에 의해 인덱스 k가 존재 (f k = e_diag)
  have ⟨k, hk⟩ := h_surj e_diag h_val_diag
  -- f k는 유효한 원소이므로 자기 인덱스 k에서 불리언 값 b를 출력
  have ⟨b, hb⟩ := h_valid k k
  -- 대각선 명세에 의해 e_diag는 k에서 !b를 출력해야 함
  have h_neg : eval e_diag k = some (!b) := h_diag k b hb
  -- f k = e_diag 이므로 동일 코드의 평가 결과가 충돌 (some b = some (!b))
  have h_same : eval e_diag k = some b := by
    rw [← hk]
    exact hb
  have h_eq : some b = some (!b) := by
    rw [← h_same, h_neg]
  injection h_eq with h_bool
  cases b <;> contradiction

-- [정리 2: ι-번역된 존재 명제의 기각]
-- 보호된 전사 목록 f에 대해서는 Val_D를 만족하는 대각선 객체가 존재하지 않는다.
theorem guarded_cantor_isolation
    (f : Nat → Code)
    (h_valid : ValidList f)
    (h_surj : GuardedSurjective f) :
    ¬ (∃ d : Code, Val_D d ∧ IsDiagonalCode f d) := by
  intro ⟨d, h_val, h_diag⟩
  exact diagonal_code_is_bottom f h_valid h_surj d h_diag h_val

-- [정리 3: 유효한 부분 목록(Partial List)의 자연스러운 확장]
-- 반대로 대각선 코드 e_diag가 유효한 알고리즘(Val_D e_diag)으로 판명되면,
-- 목록 f는 e_diag를 누락한 유한/부분 목록임이 입증된다 ([1,2,3] → 4).
theorem partial_list_omits_diagonal
    (f : Nat → Code)
    (h_valid : ValidList f)
    (e_diag : Code)
    (h_diag : IsDiagonalCode f e_diag)
    (h_val_diag : Val_D e_diag) :
    ∃ d : Code, Val_D d ∧ ∀ k : Nat, f k ≠ d := by
  refine ⟨e_diag, h_val_diag, ?_⟩
  intro k hk
  have ⟨b, hb⟩ := h_valid k k
  have h_neg : eval e_diag k = some (!b) := h_diag k b hb
  have h_same : eval e_diag k = some b := by
    rw [← hk]
    exact hb
  have h_eq : some b = some (!b) := by
    rw [← h_same, h_neg]
  injection h_eq with h_bool
  cases b <;> contradiction