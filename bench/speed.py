# The plots of bench/speed.nox with matplotlib, at the same size in pixels.
import time, numpy as np, matplotlib
matplotlib.use("agg")
import matplotlib.pyplot as plt
N = 10_000_000
r = np.random.default_rng(7)
x = np.arange(N, dtype=float); y = np.cumsum(r.random(N) - 0.5); noise = r.random((3, N)).sum(0)
def t(name, f, file, again=3):
    best = 1e9
    for _ in range(again):
        a = time.perf_counter(); fig, ax = plt.subplots(figsize=(7.2, 4.4), dpi=200); f(ax); fig.savefig(file); plt.close(fig)
        best = min(best, time.perf_counter() - a)
    print(f"{name}: {best * 1000:.0f} ms", flush=True)
t("a line of 100 values, png", lambda a: a.plot(x[:100], y[:100], label="line"), "/tmp/m1.png")
t("a line of 100 values, svg", lambda a: a.plot(x[:100], y[:100], label="line"), "/tmp/m1.svg")
t("a line of 10 million, png", lambda a: a.plot(x, y, label="line"), "/tmp/m2.png", 2)
t("10 million points, png", lambda a: a.plot(noise, y, ","), "/tmp/m3.png", 2)
t("histogram of 10 million, png", lambda a: a.hist(noise, bins=200), "/tmp/m4.png", 2)
print(matplotlib.__version__, np.__version__)
