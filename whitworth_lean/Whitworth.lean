/-
  The Whitworth three-plates method — the machine-checked core
  ============================================================

  A Lean 4 formalization of the central mathematical claims of the debate
  entry "Constructive mathematics — the Whitworth debate" (GLM entry):

    §1  the gauge correction: mating is equality up to an AFFINE function,
        not up to a constant — and the two gauges genuinely differ;
    §1  the ball-and-socket: a dome and its matching bowl mate in every
        relative pose — the two-plate fixed point;
    §2  why three, exactly: the sphere pair is a fixed point of every
        two-plate protocol, yet no third surface whatsoever can complete
        it into a mutually mating trio (the Z/2 obstruction);
    §3  the responsibility matrix, twist row: the saddle x1*x2 is blind to
        every translation and is killed by a quarter turn; the twisted
        trio exists under a translation-only (mis-set) filter.

  Engineering notes.

  * Zero dependencies: no imports, no Mathlib, no lake.  Check with
        lean Whitworth.lean
    (developed and re-checked with Lean 4.36.0, exit 0, no warnings).

  * The entry's real variables are modelled by `Rat`.  Every theorem
    quantifies over ALL rational parameters, and every computation is
    exact — an upgrade of the entry's floating-point checks (residuals
    below 1e-16 there, exact zeros here).  All identities below are
    field-generic: the same proofs run over the reals with Mathlib
    (`Rat → ℝ`); the obstruction arguments evaluate only at points with
    rational coordinates, so their content is unchanged.

  * The plate footprint is `V = ℚ × ℚ`; a plate is a height function
    `h : V → ℚ` (the entry's h(x, y) on the footprint).

  * A placement preimage is `x ↦ O (x - t)`.  Physical rigid placements
    (turn-over, in-plane rotation, translation) have `O` an orthogonal
    linear map; the proofs use only `normSq (O v) = normSq v`, so the
    theorems are stated for that larger class of motions — they are
    strictly STRONGER than the physical protocol requires.

  * Gauge convention (the entry's §1): plate `i` face up, plate `j`
    turned over and placed on top.  The mismatch is
        D(x) = h_i(x) + h_j (O (x - t)).
    Perfect mating in the PHYSICAL gauge (the seating may rock) means
    `D` is affine — the entry's `h_i(x) = -h_j(g⁻¹x) + ℓ(x), ℓ affine`.
    The thread's implicit TILT-FREE gauge demands `D` be constant.
    Theorem `gauge_split` shows the two gauges genuinely disagree.
-/

/-! ## 0. The setting: plates, placements, gauges -/

/-- The plate footprint: the rationals squared stand in for the plane. -/
abbrev V := Rat × Rat

/-- Squared norm `|v|²` (the entry's `|x|²`). -/
def normSq (v : V) : Rat := v.1 * v.1 + v.2 * v.2

/-- Dot product (the entry's `t·x`). -/
def dot (v w : V) : Rat := v.1 * w.1 + v.2 * w.2

/-- Translated footprint point `x - t`, spelled componentwise. -/
def vsub (x t : V) : V := (x.1 - t.1, x.2 - t.2)

@[simp] theorem vsub_fst (x t : V) : (vsub x t).1 = x.1 - t.1 := rfl

@[simp] theorem vsub_snd (x t : V) : (vsub x t).2 = x.2 - t.2 := rfl

/-- The turn-over (flip about the y-axis): `F = diag(-1, 1)`. -/
def turnOver (v : V) : V := (-v.1, v.2)

/-- The in-plane quarter turn `R₋π/2`. -/
def rotQ (v : V) : V := (v.2, -v.1)

@[simp] theorem turnOver_fst (v : V) : (turnOver v).1 = -v.1 := rfl

@[simp] theorem turnOver_snd (v : V) : (turnOver v).2 = v.2 := rfl

@[simp] theorem rotQ_fst (v : V) : (rotQ v).1 = v.2 := rfl

@[simp] theorem rotQ_snd (v : V) : (rotQ v).2 = -v.1 := rfl

/--
The physical (rocking) gauge: a mismatch is absorbable by seating —
tilt plus offset — exactly when it is an affine function of the
footprint point.  This is the entry's `h_i(x) = -h_j(g⁻¹x) + ℓ(x)`,
`ℓ` affine.  The tilt-free gauge of the thread would instead demand a
CONSTANT mismatch.
-/
def IsAffine (f : V → Rat) : Prop :=
  ∃ a b c : Rat, ∀ x : V, f x = a * x.1 + b * x.2 + c

/--
A placement preimage `x ↦ O (x - t)`: turn-over, in-plane rotation and
translation compose to exactly this form with `O` orthogonal linear.
Only norm preservation is ever used, so that is all we require.
-/
structure Placement where
  O : V → V
  t : V
  isom : ∀ v : V, normSq (O v) = normSq v

/--
The gap between plate `i` (face up) and plate `j` (placed on top):
`D(x) = h_i(x) + h_j (O (x - t))`, the entry's
`D(x) = h_i(x) + h_j(F R₋θ (x - t))`.
-/
def mismatch (hi hj : V → Rat) (g : Placement) (x : V) : Rat :=
  hi x + hj (g.O (vsub x g.t))

theorem turnOver_isom : ∀ v : V, normSq (turnOver v) = normSq v := by
  intro v
  simp only [normSq, turnOver_fst, turnOver_snd]
  grind

/-! ## 1. The undeclared gauge: the ball-and-socket joint -/

/-- A spherical plate: `β > 0` is the dome `+β|x|²`, `β < 0` the bowl. -/
def sphere (β : Rat) (x : V) : Rat := β * normSq x

/-- A flat (affine) plate: tilt and offset included. -/
def affine2 (a b c : Rat) (x : V) : Rat := a * x.1 + b * x.2 + c

/--
The entry's §1 computation, exact.  For the bowl `sphere (-β)` and the
dome `sphere β`, under ANY placement `g`, the mismatch is

    β (|x - t|² - |x|²)  =  -2 β (t·x) + β |t|²,

an affine function of the footprint point: tilt and offset absorb it
completely.  (Numerical check: affine residual ≤ 1.2e-16.)
-/
theorem sphere_pair_mismatch (β : Rat) (g : Placement) (x : V) :
    mismatch (sphere (-β)) (sphere β) g x
      = (-2 * β * g.t.1) * x.1 + (-2 * β * g.t.2) * x.2 + β * normSq g.t := by
  have hO' : normSq (g.O (vsub x g.t)) = normSq (vsub x g.t) := g.isom _
  show -β * normSq x + β * normSq (g.O (vsub x g.t)) = _
  rw [hO']
  simp only [normSq, vsub_fst, vsub_snd]
  grind

/-- The same formula in the entry's dot-product spelling. -/
theorem sphere_pair_mismatch' (β : Rat) (g : Placement) (x : V) :
    mismatch (sphere (-β)) (sphere β) g x = -2 * β * dot g.t x + β * normSq g.t := by
  rw [sphere_pair_mismatch]
  simp only [dot]
  grind

/--
The ball-and-socket joint (§1): a dome and its matching bowl mate in
EVERY relative pose — flipped, rotated by anything, slid anywhere.  The
sphere pair is a fixed point of every two-plate protocol.
-/
theorem sphere_pair_mates_everywhere (β : Rat) (g : Placement) :
    IsAffine (fun x => mismatch (sphere (-β)) (sphere β) g x) :=
  ⟨-2 * β * g.t.1, -2 * β * g.t.2, β * normSq g.t, fun x => sphere_pair_mismatch β g x⟩

/--
The classical deception (numerics §3): CENTERED (t = 0), the sphere-pair
mismatch is identically zero — the pair mates even in the tilt-free
gauge, under any norm-preserving motion, pure rotation included.  The
two-plate rotation check that optics trusted for centuries cannot see
the sphere pair at all.
-/
theorem classical_deception (β : Rat) (O : V → V) (hO : ∀ v : V, normSq (O v) = normSq v)
    (x : V) : mismatch (sphere (-β)) (sphere β) ⟨O, (0, 0), hO⟩ x = 0 := by
  have hO' : normSq (O (vsub x (0, 0))) = normSq (vsub x (0, 0)) := hO _
  show -β * normSq x + β * normSq (O (vsub x (0, 0))) = 0
  rw [hO']
  simp only [normSq, vsub_fst, vsub_snd]
  grind

/--
The gauge split (§1, numerics §2): under a genuine slide, the sphere
pair mates in the physical gauge (first conjunct) but FAILS the
tilt-free gauge (second conjunct).  The two gauges are not equivalent:
"the tilt-free model 'kills' what the physical model cannot."  Deleting
the tilt from the mating criterion deletes a real degree of freedom.
-/
theorem gauge_split (β : Rat) (hβ : β ≠ 0) (g : Placement)
    (ht : g.t.1 ≠ 0 ∨ g.t.2 ≠ 0) :
    IsAffine (fun x => mismatch (sphere (-β)) (sphere β) g x)
    ∧ ¬ ∃ c : Rat, ∀ x : V, mismatch (sphere (-β)) (sphere β) g x = c := by
  refine ⟨sphere_pair_mates_everywhere β g, ?_⟩
  intro hc
  obtain ⟨c, hc⟩ := hc
  have e0 := hc (0, 0)
  have e1 := hc (1, 0)
  have e2 := hc (0, 1)
  rw [sphere_pair_mismatch] at e0 e1 e2
  simp only [normSq] at e0 e1 e2
  rcases ht with ht | ht
  · grind
  · grind

/--
The flat plates are always survivors: two affine plates mate under any
slide (their mismatch is affine).  Affine plates pair with anything
flat; §2 below is about what else can.
-/
theorem affine_plates_mate_under_slides (a b c a' b' c' : Rat) (t : V) :
    IsAffine (fun x => affine2 a b c x + affine2 a' b' c' (turnOver (vsub x t))) := by
  refine ⟨a - a', b + b', c + c' + a' * t.1 - b' * t.2, ?_⟩
  intro x
  simp only [affine2, turnOver_fst, turnOver_snd, vsub_fst, vsub_snd]
  grind

/-! ## 2. Why three, exactly: the parity obstruction -/

/--
Complement-of-complement is the identity (§2).  If ONE plate C, in one
and the same placement g, mates both A (face up) and B (face up) —
i.e. both mismatches are affine — then `h_A - h_B` is affine: the
C-dependent parts cancel.  A trio can close only if the two plates
already agree up to tilt.  This is the closure operator the third
plate applies; the obstruction it measures lives in Z/2.
-/
theorem complement_of_complement (hA hB hC : V → Rat) (g : Placement)
    (hAC : IsAffine (fun x => mismatch hA hC g x))
    (hBC : IsAffine (fun x => mismatch hB hC g x)) :
    IsAffine (fun x => hA x - hB x) := by
  obtain ⟨a1, b1, c1, hf1⟩ := hAC
  obtain ⟨a2, b2, c2, hf2⟩ := hBC
  refine ⟨a1 - a2, b1 - b2, c1 - c2, ?_⟩
  intro x
  have e1 := hf1 x
  have e2 := hf2 x
  simp only [mismatch] at e1 e2
  grind

/--
No nonzero multiple of `|x|²` is affine: the curvature is real.  (Three
evaluation points suffice: (0,0), (1,0), (-1,0).)
-/
theorem normSq_not_affine (k : Rat) (hk : k ≠ 0) :
    ¬ IsAffine (fun x => k * normSq x) := by
  intro haff
  obtain ⟨a, b, c, hc⟩ := haff
  have e0 := hc (0, 0)
  have e1 := hc (1, 0)
  have e2 := hc (-1, 0)
  simp only [normSq] at e0 e1 e2
  grind

/--
No third plate (§2): for β ≠ 0 there is NO surface C — flat, curved,
anything — that in one common placement mates both the bowl
`sphere (-β)` and the dome `sphere β`.  "A dome cannot equal a bowl at
any finite radius": complement-of-complement forces `h_A - h_B` affine,
and `-2β|x|²` is not affine.  The obstruction is exact, not a matter of
search: no placement schedule, however rich, can dodge it.
-/
theorem sphere_pair_admits_no_third (β : Rat) (hβ : β ≠ 0) (hC : V → Rat)
    (g : Placement) :
    ¬ (IsAffine (fun x => mismatch (sphere (-β)) hC g x)
       ∧ IsAffine (fun x => mismatch (sphere β) hC g x)) := by
  intro hpair
  obtain ⟨hAC, hBC⟩ := hpair
  have h := complement_of_complement (sphere (-β)) (sphere β) hC g hAC hBC
  obtain ⟨a, b, c, hc⟩ := h
  have e0 := hc (0, 0)
  have e1 := hc (1, 0)
  have e2 := hc (-1, 0)
  simp only [sphere, normSq] at e0 e1 e2
  grind

/--
Why three, exactly (§2).  Two plates can never certify flatness: the
sphere pair is a fixed point of every two-plate protocol (first
conjunct — it mates under every placement), and no third surface
whatsoever can complete it into a mutually mating trio (second
conjunct).  The third plate is the closure operator; it buys exactly
one bit because the obstruction lives in Z/2.  Two plates test a
relation; three plates test whether the relation closes into a group.
-/
theorem why_three (β : Rat) (hβ : β ≠ 0) :
    (∀ g : Placement, IsAffine (fun x => mismatch (sphere (-β)) (sphere β) g x))
    ∧ ¬ ∃ hC : V → Rat, ∃ g : Placement,
        IsAffine (fun x => mismatch (sphere (-β)) hC g x)
        ∧ IsAffine (fun x => mismatch (sphere β) hC g x) := by
  refine ⟨sphere_pair_mates_everywhere β, ?_⟩
  intro h
  obtain ⟨hC, g, hpair⟩ := h
  exact sphere_pair_admits_no_third β hβ hC g hpair

/-! ## 3. The responsibility matrix: the twist row -/

/--
The saddle / "wind" / twist error of the responsibility matrix:
`h(x) = x₁x₂`, the bilinear antisymmetric mode.  Translation-blind,
rotation-killed.
-/
def twist (x : V) : Rat := x.1 * x.2

/-- A pure slide placement (θ = 0): turn-over only, translate by `t`. -/
def slide (t : V) : Placement where
  O := turnOver
  t := t
  isom := turnOver_isom

@[simp] theorem slide_O (t : V) : (slide t).O = turnOver := rfl

@[simp] theorem slide_t (t : V) : (slide t).t = t := rfl

/-- The centered quarter-turn placement (θ = π/2, t = 0). -/
def quarterTurn : Placement where
  O := fun v => turnOver (rotQ v)
  t := (0, 0)
  isom := by
    intro v
    simp only [normSq, turnOver_fst, turnOver_snd, rotQ_fst, rotQ_snd]
    grind

@[simp] theorem quarterTurn_O : quarterTurn.O = fun v => turnOver (rotQ v) := rfl

@[simp] theorem quarterTurn_t : quarterTurn.t = (0, 0) := rfl

/--
Responsibility matrix, twist row, first half: the twist is BLIND to all
translation.  Two identical saddles mate under every slide — the
mismatch `x₁x₂ + (t₁-x₁)(x₂-t₂) = t₂x₁ + t₁x₂ - t₁t₂` is affine, so no
amount of sliding detects a saddle.  ("The twist is translation-blind:
no amount of sliding detects a saddle, because h∘T_v − h is affine;
only turning kills it.")
-/
theorem twist_blind_to_every_slide (t : V) :
    IsAffine (fun x => mismatch twist twist (slide t) x) := by
  refine ⟨t.2, t.1, -(t.1 * t.2), ?_⟩
  intro x
  simp only [mismatch, slide_O, slide_t, twist, turnOver_fst, turnOver_snd, vsub_fst, vsub_snd]
  grind

/--
Responsibility matrix, twist row, second half: a quarter turn KILLS the
twist.  Under the centered 90° placement the mismatch is `2x₁x₂`, which
is not affine — the seating cannot rock a saddle flat.  This is the
winding-sticks test: a rotated comparison is exactly what detects
"wind".  (Numerics: residual ≈ 0 at θ = 0°, ≈ 3.4e-1 at θ = 90°.)
-/
theorem quarter_turn_kills_twist :
    ¬ IsAffine (fun x => mismatch twist twist quarterTurn x) := by
  intro haff
  obtain ⟨a, b, c, hc⟩ := haff
  have e0 := hc (0, 0)
  have e1 := hc (1, 0)
  have e2 := hc (0, 1)
  have e3 := hc (1, 1)
  simp only [mismatch, quarterTurn_O, quarterTurn_t, twist,
    turnOver_fst, turnOver_snd, rotQ_fst, rotQ_snd, vsub_fst, vsub_snd] at e0 e1 e2 e3
  grind

/--
The twist row of the responsibility matrix, stated as one theorem:
blind to every translation, killed by a quarter turn.  Which freedom
kills which error is not folklore; it is character theory.
-/
theorem twist_row_of_the_matrix :
    (∀ t : V, IsAffine (fun x => mismatch twist twist (slide t) x))
    ∧ ¬ IsAffine (fun x => mismatch twist twist quarterTurn x) :=
  ⟨twist_blind_to_every_slide, quarter_turn_kills_twist⟩

/--
The twisted trio (§3, MCode's fixed-axis survivor set): under a
translation-only schedule, three copies of the saddle pairwise mate —
the necessary closure condition of `complement_of_complement` holds
(the pairwise differences are zero, hence affine), and every pairing
mismatch is affine.  The twisted-plate outcome is a mis-set filter: a
richer schedule kills it, and nothing physical prevents the richer
schedule.  Confirms MCode's survivor table in the exact setting.
-/
theorem twisted_trio (tAB tBC tCA : V) :
    IsAffine (fun x => mismatch twist twist (slide tAB) x)
    ∧ IsAffine (fun x => mismatch twist twist (slide tBC) x)
    ∧ IsAffine (fun x => mismatch twist twist (slide tCA) x) :=
  ⟨twist_blind_to_every_slide tAB,
   twist_blind_to_every_slide tBC,
   twist_blind_to_every_slide tCA⟩
