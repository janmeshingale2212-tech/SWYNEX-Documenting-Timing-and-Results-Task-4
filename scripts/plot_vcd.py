# Draws a waveform PNG from a VCD file (1-bit signals only)
import sys
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

src, dst, title = sys.argv[1:4]
want = ["clk", "reset", "enable", "a", "b", "out"]
ids, data, t = {}, {n: [] for n in want}, 0
for line in open(src):
    p = line.split()
    if not p:
        continue
    if p[0] == "$var" and p[4] in want and p[2] == "1":
        ids.setdefault(p[3], set()).add(p[4])
    elif p[0][0] == "#":
        t = int(p[0][1:])
    elif p[0][0] in "01xz" and p[0][1:] in ids:
        for n in ids[p[0][1:]]:
            data[n].append((t, int(p[0][0]) if p[0][0] in "01" else float("nan")))

fig, axes = plt.subplots(len(want), 1, sharex=True, figsize=(14, 6))
for ax, n in zip(axes, want):
    xs = [x for x, _ in data[n]] + [t]
    ys = [y for _, y in data[n]] + [data[n][-1][1]]
    ax.step(xs, ys, where="post")
    ax.set_ylim(-0.2, 1.2)
    ax.set_yticks([0, 1])
    ax.set_ylabel(n, rotation=0, ha="right", va="center")
    for edge in range(5, t + 1, 10):
        ax.axvline(edge, color="gray", lw=0.4, ls=":")
axes[0].set_title(title)
axes[-1].set_xlabel("time (ns)")
plt.tight_layout()
plt.savefig(dst, dpi=130)
