# Whitworth — Three-Plate Method: Archive and Lean Formalisation Project

This repository archives the source discussion for — and is the working home of — an AI-assisted project to formalise and verify in [Lean 4](https://lean-lang.org/) the mathematical core of **Whitworth's three-plate method** (1840): the scraping protocol that produces flat reference surfaces from three imperfect plates without any pre-existing master flat.

## Status

A first machine-checked core exists: [`whitworth_lean/Whitworth.lean`](whitworth_lean/Whitworth.lean) — one file, zero dependencies (no imports, no Mathlib, no lake) — proving the GLM entry's central claims: the gauge split, the ball-and-socket sphere pair, the parity obstruction ("why three, exactly"), and the twist row of the responsibility matrix.

It was developed and checked in a parallel working session on **Lean 4.36.0** (`lean Whitworth.lean` exits 0; no `sorry`; every theorem depends only on Lean's three standard axioms `propext`, `Classical.choice`, `Quot.sound`, per `#print axioms`), as recorded in [`whitworth_lean/README.md`](whitworth_lean/README.md). The archiving session re-verified the file statically — zero imports, no `sorry`, no `axiom` declarations, 15 top-level `theorem` declarations (the companion table's 13 content theorems, the `sphere_pair_mismatch'` re-spelling, and the `turnOver_isom` lemma) plus 10 `@[simp]` helper lemmas — and re-ran the numerical script with all results reproduced; it did not recompile the file (no Lean toolchain in that sandbox). Re-check locally with `lean Whitworth.lean`; an `elan` installation reads the pinned [`whitworth_lean/lean-toolchain`](whitworth_lean/lean-toolchain) automatically.

## Contents

| Path | Description |
| --- | --- |
| [`whitworth_lean/Whitworth.lean`](whitworth_lean/Whitworth.lean) | The machine-checked core: standalone Lean 4, zero dependencies, exact arithmetic over ℚ, all parameters universally quantified. |
| [`whitworth_lean/README.md`](whitworth_lean/README.md) | Companion notes: theorem-by-theorem table, design rationale (why ℚ and not ℝ), what is deliberately not formalized, verification commands. |
| [`whitworth_lean/lean-toolchain`](whitworth_lean/lean-toolchain) | Toolchain pin: `leanprover/lean4:v4.36.0`. |
| [`scripts/whitworth_verify.py`](scripts/whitworth_verify.py) | Numerical checks (numpy, seeded): placement model, gauge sensitivity, twist/lobed/ripple rows, three-plate closure. |
| [`sources/Constructive mathematics — the Whitworth debate.md`](<sources/Constructive mathematics — the Whitworth debate.md>) | The original multi-model debate (verbatim). |
| [`sources/whitworth_debate_GLM_entry.md`](sources/whitworth_debate_GLM_entry.md) | The GLM entry into the debate — the write-up that `Whitworth.lean` formalizes. |
| [`DISCUSSION_LOG.md`](DISCUSSION_LOG.md) | Full log of the AI-assisted working sessions. Credentials redacted. |

## The two layers of source material

1. **The original debate** (Gemini 3.6 Flash, Claude Sonnet 5.5, ChatGPT, Gemini 4 Hydrogen, and the author) ends in a synthesis fixing these targets: the **Survivor theorem** (undetectable error modes as simultaneous eigenfunctions of the placement group with the sign character: $h \circ g = \chi(g)\, h$); the **rotation-subgroup case analysis** (odd functions / $\sin(4k\theta)$ / constants); the **density requirement** (relative rotations must generate a dense subgroup of $SO(2)$ — the shop-floor "randomise the angle" rule); and the **one-sided monotone infimum** reading of scraping (a Tarski-style fixed point: bumps removed, gouges copied).
2. **The GLM entry** audited that synthesis. Its correction: mating is equality up to an **affine** function — the seating rocks — not up to a constant; that undeclared gauge choice changes exactly the two-plate row. With the gauge fixed, the two-plate survivor set is the affine functions plus the sphere pair (a ball-and-socket that mates in every relative pose); "why three" becomes an exact **parity obstruction** (complement-of-complement is the identity; no third surface whatsoever can mate both a dome and its bowl); the shop's error taxonomy becomes the **responsibility matrix** (which freedom kills which error); and the philosophical residue relocates to the local homogeneity of free rigid motion. The entry's numerical checks live in `scripts/whitworth_verify.py`; its load-bearing claims are what `Whitworth.lean` proves exactly.

## Roadmap (remaining)

1. **Uniqueness of the sphere** as the two-plate survivor (the incommensurate-slide / dense-rotation character argument) — deliberately not yet formalized.
2. **Ripple and lobed rows** of the responsibility matrix (periodic modes; $\sin q\theta$ invariance under rational rotation schedules).
3. **The infimum / defect argument** — scraping as a monotone, one-sided iteration; Tarski-style fixed point; damage as an information channel.
4. **A port to ℝ with Mathlib** of the field-generic identities (`Rat → ℝ`), which would introduce a lake-managed project.

## Known gaps

- The original debate document embeds a reference to `whitworth_survivors.png` (an illustration of the survivor modes: the twist $h = xy$, its invariance under turn-over, the gap exposed by a 90° turn, and the $\sin 4\theta$ mode). That image was never present in the working workspace and is not in this archive.

## Security note

A fine-grained GitHub personal access token was shared in chat to authorise the repository uploads. It was never written to any file in this repository (it appears only as `[REDACTED]` in the discussion log) and its owner intended to delete it immediately. Never commit credentials to version control.
