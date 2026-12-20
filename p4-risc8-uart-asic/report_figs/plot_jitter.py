import re, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
here = os.path.dirname(os.path.abspath(__file__))
setup, hold = [], []
for line in open(os.path.join(here, "B10_jitter_sweep.txt")):
    m = re.match(r"(setup|hold) uncertainty ([\d.]+)\s+setup WNS\s+(-?[\d.]+).*hold WNS\s+(-?[\d.]+)", line)
    if not m: continue
    kind, u, sw, hw = m.group(1), float(m.group(2)), float(m.group(3)), float(m.group(4))
    (setup if kind == "setup" else hold).append((u, sw if kind == "setup" else hw))
fig, ax = plt.subplots(1, 2, figsize=(10, 4))
for a, data, title, xl in ((ax[0], setup, "Setup WNS vs setup uncertainty", "setup uncertainty (ns)"),
                           (ax[1], hold, "Hold WNS vs hold uncertainty", "hold uncertainty (ns)")):
    x = [d[0] for d in data]; y = [d[1] for d in data]
    a.plot(x, y, "o-")
    a.axhline(0, color="red", lw=1, ls="--")
    for xi, yi in zip(x, y):
        a.annotate(f"{yi:.3f}", (xi, yi), textcoords="offset points", xytext=(0, 6), ha="center", fontsize=7)
    a.set_title(title); a.set_xlabel(xl); a.set_ylabel("WNS (ns)"); a.grid(alpha=.3)
fig.suptitle("risc8_uart_top, 200 MHz, tt corner, pre-layout STA (Yosys 0.62 netlist)")
fig.tight_layout()
fig.savefig(os.path.join(here, "B10_jitter.png"), dpi=150)
print("setup pts", len(setup), "hold pts", len(hold))
