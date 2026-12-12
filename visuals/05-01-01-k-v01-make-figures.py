"""Membuat dua figur contoh untuk K-V01 dari data fiktif kecil.

Butuh: Python 3 dan matplotlib (pip install matplotlib).
Jalankan dari root repo:
    python3 visuals/05-01-01-k-v01-make-figures.py visuals
"""
import sys
from pathlib import Path
from statistics import mean, stdev

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

out = Path(sys.argv[1])
out.mkdir(parents=True, exist_ok=True)

plt.rcParams.update({"font.size": 11, "axes.spines.top": False, "axes.spines.right": False})
BLUE, ORANGE, GREY = "#0072B2", "#E69F00", "#555555"  # palet Okabe-Ito (lihat Wong, 2011)

# ---------- Figur 1: sumbu terpotong ----------
kelas = ["Kelas A", "Kelas B"]
nilai = [78.4, 81.2]
base = 77
ratio_trunc = (nilai[1] - base) / (nilai[0] - base)
ratio_true = nilai[1] / nilai[0]

fig, (a1, a2) = plt.subplots(1, 2, figsize=(9, 3.8))
a1.bar(kelas, nilai, color=["#d62728", "#2ca02c"], width=0.6)
a1.set_ylim(base, 82)
a1.set_title("Sebelum: sumbu y mulai dari 77", fontsize=11)
a1.set_ylabel("Rata-rata nilai kuis")
a2.bar(kelas, nilai, color=GREY, width=0.6)
a2.set_ylim(0, 100)
for x, v in enumerate(nilai):
    a2.text(x, v + 1.5, f"{v:.1f}".replace(".", ","), ha="center")  # koma desimal, sama dengan teks
a2.set_title("Sesudah: sumbu y mulai dari 0, angka ditulis", fontsize=11)
a2.set_ylabel("Rata-rata nilai kuis (0-100)")
fig.tight_layout()
fig.savefig(out / "05-01-01-k-v01-sumbu-terpotong.png", dpi=150)
plt.close(fig)

# ---------- Figur 2: bar rata-rata vs titik data ----------
x = [62, 66, 70, 74, 76, 80, 84, 88]          # menyebar merata
y = [55, 57, 58, 60, 88, 90, 92, 100]         # dua kelompok terpisah
mx, my, sx, sy = mean(x), mean(y), stdev(x), stdev(y)

fig, (b1, b2) = plt.subplots(1, 2, figsize=(9, 3.8), sharey=True)
b1.bar(["Metode X", "Metode Y"], [mx, my], yerr=[sx, sy], capsize=6,
       color=[BLUE, ORANGE], width=0.6)
b1.set_ylim(0, 105)
b1.set_ylabel("Nilai tugas")
b1.set_title("Sebelum: rata-rata ± SD saja", fontsize=11)
for i, (vals, c) in enumerate([(x, BLUE), (y, ORANGE)]):
    jitter = [i + (k % 2) * 0.08 - 0.04 for k in range(len(vals))]
    b2.scatter(jitter, vals, color=c, s=40, zorder=3)
    b2.hlines(mean(vals), i - 0.2, i + 0.2, color="black", lw=1.5, zorder=4)
b2.set_xticks([0, 1], ["Metode X", "Metode Y"])
b2.set_xlim(-0.6, 1.6)
b2.set_title("Sesudah: semua titik data (n = 8 per kelompok)", fontsize=11)
fig.tight_layout()
fig.savefig(out / "05-01-01-k-v01-bar-vs-titik.png", dpi=150)
plt.close(fig)

print(f"Fig1 rasio tinggi batang terpotong = {ratio_trunc:.2f}x, rasio nilai sebenarnya = {ratio_true:.3f}x")
print(f"Fig2 X: mean={mx:.2f} sd={sx:.2f} | Y: mean={my:.2f} sd={sy:.2f}")
