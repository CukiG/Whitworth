#!/usr/bin/env python3
"""
Numerical verification for the Whitworth-debate entry (GLM).

Model: plate faces are height functions h(x, y) on the footprint [-1,1]^2.
A placement of plate j onto plate i: turn j over about the y-axis
(x -> -x, z -> -z), rotate in-plane by theta, translate by t.
The placed height of j above footprint point x is  -h_j(F R_{-theta} (x - t)),
with F = diag(-1, 1)  (so u = F R_{-theta}(x - t) is the preimage point).

Mating criterion:
  physical gauge (seating may rock/tilt): mismatch
      D(x) = h_i(x) + h_j(F R_{-theta}(x - t))
  must be an AFFINE function of x  (tilt + offset absorb it).
  tilt-free gauge (the thread's implicit model): D must be CONSTANT.
"""
import numpy as np

rng = np.random.default_rng(11)
n = 90
ax = np.linspace(-1, 1, n)
X, Y = np.meshgrid(ax, ax)
P = np.stack([X.ravel(), Y.ravel()], axis=1)


def placed(h, pts, theta, t):
    """height of the flipped/rotated/translated plate j above pts"""
    c, s = np.cos(theta), np.sin(theta)
    Rinv = np.array([[c, s], [-s, c]])          # R_{-theta}
    u = (Rinv @ (pts - t).T).T
    u = u * np.array([-1.0, 1.0])               # F: flip x
    return -h(u)


def resid_affine(D, pts):
    A = np.stack([pts[:, 0], pts[:, 1], np.ones(len(pts))], axis=1)
    coef, *_ = np.linalg.lstsq(A, D, rcond=None)
    r = D - A @ coef
    return float(np.sqrt(np.mean(r * r)))


def resid_const(D):
    return float(np.sqrt(np.mean((D - D.mean()) ** 2)))


def D_of(hA, hB, theta, t):
    return hA(P) - placed(hB, P, theta, t)      # = hA(x) + hB(u)


# ---- surfaces ----
bowl   = lambda p: -0.30 * (p ** 2).sum(1)
dome   = lambda p: +0.30 * (p ** 2).sum(1)
quartA = lambda p: -0.30 * (p ** 2).sum(1) ** 2
quartB = lambda p: +0.30 * (p ** 2).sum(1) ** 2
twist  = lambda p:  0.50 * p[:, 0] * p[:, 1]
ripple = lambda p:  0.10 * np.sin(3 * np.pi * p[:, 0])
lobed  = lambda p:  np.sin(4 * np.arctan2(p[:, 1], p[:, 0]))

print("=== 1. sphere pair (bowl + dome) under rich random placements ===")
for k in range(4):
    th = rng.uniform(0, 2 * np.pi)
    t = rng.uniform(-0.4, 0.4, 2)
    D = D_of(bowl, dome, th, t)
    print(f"  theta={th:5.2f}  t=({t[0]:+.2f},{t[1]:+.2f})"
          f"   affine-resid {resid_affine(D, P):9.2e}   const-resid {resid_const(D):9.2e}")

print("\n=== 2. gauge sensitivity: sphere pair, pure slide t=(0.5,0.3), theta=0 ===")
D = D_of(bowl, dome, 0.0, np.array([0.5, 0.3]))
print(f"  affine-resid {resid_affine(D, P):9.2e}   const-resid {resid_const(D):9.2e}")
print("  -> physical (affine) gauge: mates everywhere; tilt-free gauge: 'killed'.")

print("\n=== 3. sphere pair, rotation only, centered (classical deception) ===")
for th_deg in (37, 90, 143):
    D = D_of(bowl, dome, np.deg2rad(th_deg), np.zeros(2))
    print(f"  theta={th_deg:3d} deg: affine-resid {resid_affine(D, P):9.2e}"
          f"   const-resid {resid_const(D):9.2e}")

print("\n=== 4. quartic radial pair, slide t=(0.4,0) ===")
D = D_of(quartA, quartB, 0.0, np.array([0.4, 0.0]))
print(f"  affine-resid {resid_affine(D, P):9.2e}  -> killed: only the quadratic is motion-blind")

print("\n=== 5. twist pair ===")
cases = [("centered, theta=0", 0.0, np.zeros(2)),
         ("slide only (theta=0)", 0.0, np.array([0.3, -0.2])),
         ("theta=45 deg", np.pi / 4, np.zeros(2)),
         ("theta=90 deg", np.pi / 2, np.zeros(2))]
for label, th, t in cases:
    D = D_of(twist, twist, th, t)
    print(f"  {label:24s}: affine-resid {resid_affine(D, P):9.2e}")

print("\n=== 6. lobed pair sin(4 phi) ===")
cases = [("theta=0  centered", 0, (0, 0)),
         ("theta=90 centered", 90, (0, 0)),
         ("theta=180 centered", 180, (0, 0)),
         ("theta=45 centered", 45, (0, 0)),
         ("theta=0, slide (0.3,0.1)", 0, (0.3, 0.1))]
for label, th_deg, t in cases:
    D = D_of(lobed, lobed, np.deg2rad(th_deg), np.array(t, dtype=float))
    print(f"  {label:26s}: affine-resid {resid_affine(D, P):9.2e}")

print("\n=== 7. three-plate closure (common placement): a C mating both A and B")
print("    exists only if h_B - h_A is affine ===")
for name, hA_, hB_ in [("sphere pair (bowl,dome)", bowl, dome),
                       ("twist pair (A=B=twist)", twist, twist)]:
    D3 = hB_(P) - hA_(P)
    print(f"  {name:26s}: affine-resid of (h_B - h_A): {resid_affine(D3, P):9.2e}")

print("\n=== 8. ripple pair ===")
cases = [("slide by full period (2/3)", np.array([2.0 / 3.0, 0.0])),
         ("generic slide (0.11,0.07)", np.array([0.11, 0.07]))]
for label, t in cases:
    D = D_of(ripple, ripple, 0.0, t)
    print(f"  {label:30s}: affine-resid {resid_affine(D, P):9.2e}")
D = D_of(ripple, ripple, np.pi / 3, np.zeros(2))
print(f"  {'rotation 60 deg':30s}: affine-resid {resid_affine(D, P):9.2e}")
