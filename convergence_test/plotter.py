import numpy as np
import matplotlib.pyplot as plt

# Folder containing results
folder = "Results_IBS/Temp/"

# Number of turns
turns = np.arange(1, 3001)

# Files and labels
files_ES = {
   # "16.dat": "16 x 16 x 16",
    "con_temp.dat": "Temperature ON",
    "sin_temp.dat": "Temperature OFF (Local mean)",
    #"con_temp_meshmala.dat": "Temperature ON - Poor statistics",
    #"sin_temp_meshmala.dat": "Temperature OFF - Poor statistics",
    #"ES_50kpart.dat": "Npart = 50,000",
}

# Create figure
plt.figure(figsize=(8, 6))

####################################
for filename, label in files_ES.items():
    ES = np.loadtxt(folder + filename)
    ES = ES * 1000
    plt.plot(turns * 3, ES, label=label, linewidth=2)

# Labels
plt.xlabel("z [m]", fontsize=20)
plt.ylabel(r"$\sigma_E$ [keV]", fontsize=20)
plt.grid(True)
plt.legend(fontsize=18)
plt.tick_params(axis='both', which='major', labelsize=16)
plt.tight_layout()
plt.savefig("temp.png", dpi=300, bbox_inches="tight")
plt.show()
