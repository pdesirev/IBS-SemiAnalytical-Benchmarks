import matplotlib.pyplot as plt
import os
# X-axis values (Charge in pC)
charges = [100, 500, 1000, 2500, 5000]

# Data for each test
sa_data = {
    "TEST 1": [2.7, 6.1, 8.8, 14.2, 20.7],
    "TEST 2": [3.5, 8.3, 11.9, 19.5, 28.4],
    "TEST 3": [1.6, 3.3, 4.6, 7.4, 10.5],
    "TEST 4": [2.0, 4.3, 6.2, 10.0, 14.5],
}

rf_data = {
    "TEST 1": [2.7, 6.0, 8.7, 12.6, 17.3],
    "TEST 2": [4.0, 8.7, 12.0, 20.3, 27.2],
    "TEST 3": [1.7, 3.2, 4.5, 7.1, 9.7],
    "TEST 4": [2.0, 4.2, 6.5, 9.2, 14.0],
}

# Line styles and markers
styles = [
    ('-', 'o'),
    ('--', 's'),
    (':', '^'),
    ('-.', 'D')
]

# Plotting
plt.figure(figsize=(12, 8))
for i, test in enumerate(sa_data.keys()):
    linestyle, marker = styles[i]
    # SA in blue
    plt.plot(charges, sa_data[test], color='blue', linestyle=linestyle,
             marker=marker, label=f"{test} - SA No accel.", linewidth=2.5, markersize=8)
    # RF-Track in red
    plt.plot(charges, rf_data[test], color='red', linestyle=linestyle,
             marker=marker, label=f"{test} - RF-Track", linewidth=2.5, markersize=8)

# Labels and formatting
plt.xlabel("Charge [pC]", fontsize=22)
plt.ylabel("SES [keV]", fontsize=22)
plt.xticks(fontsize=18)
plt.yticks(fontsize=18)
plt.legend(fontsize=16, loc='upper left')
plt.grid(True)
plt.tight_layout()


output_dir = os.path.expanduser("~/Documents/Paper_IMAGES")
os.makedirs(output_dir, exist_ok=True)

plt.savefig(f"{output_dir}/testSimone_onlyIBS.png", dpi=300)
plt.savefig(f"{output_dir}/testSimone_onlyIBS.svg")
plt.show()