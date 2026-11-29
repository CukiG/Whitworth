# Whitworth — Three-Plate Method: Archive and Lean Formalisation Project

This repository archives the source discussion for — and is the working home of — an AI-assisted project to formalise and verify in [Lean 4](https://lean-lang.org/) (with [Mathlib](https://leanprover-community.github.io/)) the mathematical core of **Whitworth's three-plate method** (1840): the scraping protocol that produces flat reference surfaces from three imperfect plates without any pre-existing master flat.

## Contents

| Path | Description |
| --- | --- |
| [`sources/Constructive mathematics — the Whitworth debate.md`](<sources/Constructive mathematics — the Whitworth debate.md>) | Source document (verbatim): a multi-model debate (the author with Gemini 3.6 Flash, Claude Sonnet 5.5, ChatGPT, and Gemini 4 Hydrogen) on what the three-plate method establishes — geometry, metrology, and the Platonism/operationalism question. |
| [`DISCUSSION_LOG.md`](DISCUSSION_LOG.md) | Full log of the AI-assisted working sessions that produced this archive. Credentials redacted. |

## The mathematical content (formalisation target)

The source debate's final synthesis fixes these targets:

1. **Survivor theorem.** Let $P$ be the set of placements under which the protocol demands perfect mating, and $\Gamma$ the group they generate. The error shapes the protocol cannot see are exactly the simultaneous eigenfunctions of the $\Gamma$-action with the sign character: $h \circ g = \chi(g)\, h$, where $\chi(g) = -1$ for every turn-over in $P$. Flatness (the plane) is the trivial character.
2. **Rotation-subgroup case analysis.**
   - turn-over only, fixed axis → survivors are all functions odd in $x$ (twist, ripple, …);
   - turn-over + fixed $90^\circ$ turn → $\sin(4k\theta)$, the 4-lobed modes;
   - turn-over + randomized/irrational angle → subgroup dense in $SO(2)$ → constants only → flatness.
3. **Density requirement.** A fixed rotation by a rational fraction $2\pi p/q$ leaves $q$-lobed harmonics undetectable ("radial lobing"); the correct condition is that the relative rotation angles generate a **dense subgroup of $SO(2)$** — exactly the shop-floor rule of randomising the angle rather than turning by a regular-polygon angle.
4. **One-sided monotonicity (infimum).** Scraping only removes material: mating is the non-interference inequality $h_i(x) + h_j(g^{-1}x) \le c$, and the iteration is monotone. The converged shape is the pointwise infimum of the initial ensemble — a lattice-theoretic (Tarski-style) fixed point, not a gradient-flow attractor. Bumps are removed; gouges are copied into the other plates.
5. **Conclusion.** The procedure's product is *agreement* — the achieved common lower bound of three rough bodies; the historical arc is artifact → relation → law.

## Roadmap

1. Model plates as height functions $h : \Omega \to \mathbb{R}$ on a compact domain; formalise mating as $h_i(x) + h_j(g^{-1}x) \le c$ and a protocol as a finite set $P$ of placements generating $\Gamma$.
2. State and prove the Survivor theorem in Lean (eigenfunctions with the sign character).
3. Prove the case analysis for the three rotation regimes (trivial / finite / dense subgroup of $SO(2)$).
4. Formalise the monotone iteration and its infimum fixed point.
5. Keep `lake build` green with zero `sorry`s before calling any of this "formalised".

Bootstrap a Lean 4 project by following the official [Lean + Mathlib setup guide](https://leanprover-community.github.io/install/).

## Known gaps

- The source document embeds a reference to `whitworth_survivors.png` (an illustration of the survivor modes: the twist $h = xy$, its invariance under turn-over, the gap exposed by a 90° turn, and the $\sin 4\theta$ mode). That image was not present in the working workspace and is **not** included in this archive.

## Security note

A fine-grained GitHub personal access token was shared in chat to authorise the initial upload of this archive. It was never written to any file in this repository (it appears only as `[REDACTED]` in the discussion log) and its owner intended to delete it immediately. Never commit credentials to version control.
