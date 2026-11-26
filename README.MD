# IBS Semi-Analytical Benchmarks and Numerical Validation

**Authors:** Paula Desire, Andrea Latina

## Overview

This repository contains numerical validation and convergence studies of the hybrid Monte Carlo intrabeam scattering (IBS) model implemented in RF-Track, associated with the manuscript *A hybrid Monte Carlo model of intrabeam scattering*.

The studies include comparisons with semi-analytical predictions in drift sections and FODO lattices, together with an investigation of the numerical parameters of the Monte Carlo algorithm.

## Repository structure

### `FODO/` — FODO lattice benchmarks

Comparison of Monte Carlo and semi-analytical IBS predictions in FODO lattices with and without acceleration.

- `noAcceleration.m`: Simulations without acceleration.
- `acceleration_fixed.m`: Simulations with acceleration.
- `get_SES.m`: Slice energy spread calculation.
- `plotter_forPaper.py`: Analysis and generation of publication figures.

### `drift-scans/` — Drift benchmarks

Investigation of IBS and space-charge (SC) effects in drift sections under different beam conditions.

The simulation cases include:

- Beam transport without collective effects.
- Intrabeam scattering only.
- Space charge only.
- Combined intrabeam scattering and space charge.

![Drift benchmark](drift-scans/final_plots/testSimone_onlyIBS.png)

### `convergence_test/` — Numerical convergence

Sensitivity and convergence studies of the hybrid Monte Carlo IBS algorithm with respect to:

- Number of macroparticles.
- Mesh resolution.
- Number of sampled collisions.
- Number of kicks.
- Temperature treatment.

![Macroparticle convergence](convergence_test/final_plots/Npart.png)

![Mesh convergence](convergence_test/final_plots/Nmesh.png)

Additional figures are available in `convergence_test/final_plots/`.

## Software and dependencies

- RF-Track
- GNU Octave
- Python
- NumPy
- Matplotlib

For further information, consult the [RF-Track Reference Manual](https://gitlab.cern.ch/rf-track/rf-track-reference-manual/-/raw/master/RF_Track_reference_manual.pdf).

## Reproducibility

The repository includes simulation scripts, initial distribution generation tools, post-processing scripts and selected numerical results in graphical form.

Large particle distributions and raw simulation outputs are not included.

## Acknowledgements

Special thanks to Simone for the semi-analytical reference calculations and discussions contributing to the numerical benchmarks.
