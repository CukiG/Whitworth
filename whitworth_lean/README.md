# The Whitworth three-plates method — the machine-checked core (Lean 4)

One file. Zero dependencies: no imports, no Mathlib, no lake. Check it
yourself in seconds:

    lean Whitworth.lean

Developed and re-checked with Lean 4.36.0: **exit 0, no warnings, no
`sorry`**. Every theorem below depends only on Lean's three standard
axioms (`propext`, `Classical.choice`, `Quot.sound`), verified with
`#print axioms`. An `elan` installation reads the pinned
`lean-toolchain` automatically.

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

- The **uniqueness** of the sphere as the two-plate survivor (the
  incommensurate-slide / dense-rotation character argument of §1).
- The **ripple and lobed rows** of the responsibility matrix
  (trigonometric modes; `sin qθ` invariance under rational schedules).
- §4's homogeneity discussion (S³, totally geodesic surfaces) and
  MCode's infimum/defect argument.

These remain covered by the numerical script
(`download/whitworth_verify.py`, numpy; results quoted in the entry's
"Numerical checks" block).
