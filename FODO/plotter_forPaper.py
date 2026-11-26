import numpy as np
import matplotlib.pyplot as plt
import os

# ------------------------
# Load data
# ------------------------
file_SES_IBS_0 = "Results_IBS/SES_noAcceleration.dat"
file_SES_IBS_1 = "Results_IBS/SES_acceleration.dat"
file_SES_IBS_2 = "Results_IBS/SES_acceleration_2.dat"

data0 = np.loadtxt(file_SES_IBS_0)
data1 = np.loadtxt(file_SES_IBS_1)
data2 = np.loadtxt(file_SES_IBS_2)

s = [0, 3, 6, 9, 12, 15, 18]
x_sa = 18

# ------------------------
# Figure
# ------------------------
plt.figure(figsize=(12, 8))

# RF-Track curves
plt.plot(s, data0, color="black", lw=2.5, label="RF-Track, G = 0 MV/m")
plt.plot(s, data1, color="blue",  lw=2.5, label="RF-Track, G = 3.33 MV/m")
plt.plot(s, data2, color="red",   lw=2.5, label="RF-Track, G = 20 MV/m")
# ------------------------
# SA values (offset in x for clarity)
# ------------------------
# ------------------------
# SA values (artificial horizontal offsets for clarity)
# ------------------------
x_sa = 18.0
dx_blue = 0.25

# ---- G = 0 MV/m (black, no offset)
plt.scatter(
    x_sa, 11.9,
    color="black", s=90, marker="o",
    label="SA – Av., G = 0 MV/m"
)

# ---- G = 3.33 MV/m (blue, offset)
x_sa_blue = x_sa - dx_blue
sa_333 = [12.2, 14.4, 17.2]

plt.vlines(
    x_sa_blue, min(sa_333), max(sa_333),
    color="blue", linestyle=":", linewidth = 2.0
)

plt.scatter(x_sa_blue, sa_333[0], color="blue", s=90, marker="o",
            label="SA – Av., G = 3.33 MV/m")
plt.scatter(x_sa_blue, sa_333[1], color="blue", s=120, marker="^",
            label="SA – Num., G = 3.33 MV/m")
plt.scatter(x_sa_blue, sa_333[2], color="blue", s=150, marker="*",
            label="SA – Fou., G = 3.33 MV/m")

# ---- G = 20 MV/m (red, no offset)
sa_20 = [13.1, 15.5, 18.5]

plt.vlines(
    x_sa, min(sa_20), max(sa_20),
    color="red", linestyle=":", linewidth = 2.0
)

plt.scatter(x_sa, sa_20[0], color="red", s=90, marker="o",
            label="SA – Av., G = 20 MV/m")
plt.scatter(x_sa, sa_20[1], color="red", s=120, marker="^",
            label="SA – Num., G = 20 MV/m")
plt.scatter(x_sa, sa_20[2], color="red", s=150, marker="*",
            label="SA – Fou., G = 20 MV/m")

# ------------------------
# Axes & style
# ------------------------
plt.xlabel("S [m]", fontsize=22)
plt.ylabel("SES [keV]", fontsize=22)

plt.xticks(fontsize=18)
plt.yticks(fontsize=18)

plt.grid(True, alpha=0.3)

plt.legend(fontsize=15, frameon=True)
plt.tight_layout()

# ------------------------
# Save
# ------------------------
outdir = os.path.expanduser("~/Documents/Paper_IMAGES")
os.makedirs(outdir, exist_ok=True)

plt.savefig(f"{outdir}/FODO_SA.png", dpi=300)
plt.savefig(f"{outdir}/FODO_SA.svg")

plt.show()
