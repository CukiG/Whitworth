# The Whitworth three-plates method — the machine-checked core (Lean 4)

One file. Zero dependencies: no imports, no Mathlib, no lake. Check it
yourself in seconds:

    lean Whitworth.lean

Developed with Lean 4.36.0 and recompiled in the archiving session:
**exit 0, no warnings, no `sorry`, zero imports**, 51 theorem
declarations. Sampled theorems were re-checked with `#print axioms`
(embedded at the end of the file) and depend only on Lean's three
standard axioms (`propext`, `Classical.choice`, `Quot.sound`). An
`elan` installation reads the pinned `lean-toolchain` automatically.

The file covers both layers of the project: the GLM entry's core
(§1–§3: gauge split, ball-and-socket, parity obstruction, twist row)
and the debate synthesis's four formalisation targets (§4–§7:
survivor theorem, rotation case analysis, density requirement,
one-sided monotone infimum).

`Whitworth.lean` formalizes the central mathematical claims of the
debate entry *"Constructive mathematics — the Whitworth debate"* (GLM
entry). The file's header comments carry the full correspondence.

## What is proven, and what it certifies

| theorem | claim certified (entry section) |
|---|---|
| `sphere_pair_mismatch`, `sphere_pair_mismatch'` | §1's computation, exact: `β(|x−t|² − |x|²) = −2β(t·x) + β|t|²` for every norm-preserving placement — the mismatch of a bowl/dome pair is always affine |
| `sphere_pair_mates_everywhere` | §1's ball-and-socket: a dome and its matching bowl mate in every relative pose; the sphere pair is a fixed point of every two-plate protocol |
| `classical_deception` | numerics §3: centered, the sphere-pair mismatch is identically zero — the classical two-plate rotation check cannot see the pair at all |
| `gauge_split` | §1's undeclared gauge: under a genuine slide the sphere pair mates in the physical (affine) gauge but fails the tilt-free gauge — the two gauges are provably not equivalent |
| `affine_plates_mate_under_slides` | the flat plates are survivors: two affine plates mate under any slide |
| `complement_of_complement` | §2's closure lemma: if one plate C, in one common placement, mates both A and B, then `h_A − h_B` is affine — complement-of-complement is the identity, the third plate is the closure operator |
| `normSq_not_affine` | curvature is real: no nonzero multiple of `|x|²` is affine |
| `sphere_pair_admits_no_third` | §2, strongest form: NO surface C whatsoever — quantified over all functions, flat or curved — in any common placement, mates both the bowl and the dome |
| `why_three` | §2's headline: the sphere pair survives every two-plate protocol, and no third surface can complete it — the third plate buys exactly one bit |
| `twist_blind_to_every_slide` | §3's twist row, first half: the saddle `x₁x₂` is blind to all translation |
| `quarter_turn_kills_twist` | §3's twist row, second half: a quarter turn kills the twist (the winding-sticks test) |
| `twist_row_of_the_matrix` | the twist row as one theorem: translation-blind, rotation-killed |
| `twisted_trio` | MCode's fixed-axis survivor set: the twisted trio exists under a translation-only (mis-set) filter |
| `eigenmode_neg_one`, `characters_split`, `eigenmode_compose` | the sign-character formalism: the χ = −1 eigen-equation; the χ = −1 and χ = +1 eigenspaces meet only in zero (flatness is the trivial character); χ is multiplicative under composition |
| `survivor_theorem`, `survivor_theorem_centered` | THE SURVIVOR THEOREM of the debate, exact: a plate mates with itself under a motion iff its error is (flat offset) + (χ = −1 eigenmode) — the undetectable shapes are precisely the eigenfunctions of the schedule with the sign character |
| `wedge_eigen`, `wedge_undetectable_by_flips`, `wedge_trio` | rotation case analysis, fixed axis: the wedge x₁ is a χ = −1 eigenmode that mates under EVERY slide — a flip-only schedule (even a wedge trio) can never certify flatness |
| `quarter_detects_wedge` | rotation case analysis, fixed 90°: a single quarter turn detects the wedge — mismatch provably non-constant |
| `fourLobed_eigen`, `fourLobed_rotQ_invariant`, `fourLobed_undetectable_by_fixed_quarter` | rotation case analysis, survivor side: the four-lobed mode x₁x₂(x₁²−x₂²) — the rational sin 4θ — mates under the centered flip AND the flipped quarter turn: MCode's `sin(4kθ)` row, exact over ℚ |
| `survivor_reduction`, `eigen_flip_quarter_invariant` | the case-analysis engine: χ = −1 for the flip AND for F∘ρ forces invariance under ρ — survivors are odd modes invariant under the schedule's rotation part |
| `survivors_invariant_under_subgroup`, `invariant_compose`, `rotQ_order_four` | the density requirement, algebraic half: survivors are invariant under the whole generated subgroup ⟨ρ⟩; the quarter turn has order exactly 4 — finite order is precisely what leaves q-lobed harmonics undetectable |
| `scraping_preserves_clearance`, `infimum_stays_compliant`, `le_infFun`, `scraping_only_removes`, `scraping_descends` | one-sidedness: clearance is downward-closed (scraping only removes material); compliant plates are closed under the pointwise infimum — the Tarski-style fixed point the process converges to; iterated scraping descends monotonically |

## Design: why ℚ and not ℝ

The entry's real variables are modelled by `Rat`. Consequences:

- Every theorem quantifies over **all** rational parameters (placements,
  surfaces, curvatures, translations), so nothing is checked merely by
  example.
- Every computation is **exact**: the entry's numpy residuals of
  ~1e-16 become exact zeros here.
- All identities are field-generic; the same proofs compile over ℝ with
  Mathlib (`Rat → ℝ`). The obstruction arguments evaluate only at
  points with rational coordinates, so their content is unchanged.

The `Placement` hypothesis is only `normSq (O v) = normSq v` — a
superset of the physical rigid placements (turn-over ∘ rotation ∘
translation), so each "mates everywhere" statement is *stronger* than
the physical protocol requires.

## What is deliberately not formalized here

- The **analytic half of the density requirement**: a dense subgroup
  `⟨ρ⟩ ⊆ SO(2)` forcing CONTINUOUS invariants to be constant.  The
  algebraic half (`survivors_invariant_under_subgroup`) is proven;
  this step needs ℝ, topology and continuity, and is the declared
  interface to the Mathlib port.
- The **uniqueness** of the sphere as the two-plate survivor (the
  incommensurate-slide / dense-rotation character argument of §1) —
  depends on the same analytic half.
- **Ripple rows and general q-lobed harmonics** beyond the q = 2
  (saddle, §3) and q = 4 (wind, §5) rows done exactly here;
  trigonometric modes for other q remain numerical.
- §4's homogeneity discussion (S³, totally geodesic surfaces) and
  MCode's defect/information reading of the infimum.

These remain covered by the numerical script
(`scripts/whitworth_verify.py`, numpy; results quoted in the entry's
"Numerical checks" block).
