# LEO Satellite Direct-to-Device Emergency Messaging Simulation

MATLAB-based analysis of **Low Earth Orbit (LEO) satellite-to-device (D2D) emergency messaging**, using **Hatay / Antakya, Türkiye** as a reference disaster-response scenario.

The project evaluates satellite visibility, access continuity, RF link performance, Doppler shift, and theoretical emergency-message delivery probability. It also compares selected **Walker-Delta constellation** configurations and produces figures for paper- and thesis-oriented analysis.

> **Project status:** Research simulation. The orbital and radio parameters are engineering assumptions, **not** an operational satellite configuration or field-validated coverage guarantee. All required MATLAB source functions have been supplied. The simulation has **not been execution-tested** in MATLAB in this environment.

## Features

- Circular LEO orbit propagation and ground-station elevation, azimuth, and slant range.
- Satellite pass detection using a configurable minimum elevation angle.
- Visibility duration, access-window counts, mean waiting time, and maximum waiting time (including the simulation-window wraparound gap).
- RF link-budget, SNR, free-space path loss (FSPL), and Doppler analysis, including received-power and thermal-noise estimates.
- Theoretical **BPSK, QPSK, and 8-PSK** bit error rate (BER) and message success probability under the defined SNR assumptions.
- Usable visibility analysis using message-success thresholds and illustrative residual-Doppler sensitivity.
- Comparison of eight Walker-Delta satellite configurations for access continuity.
- Export of paper figures (PNG and PDF), thesis figures, text summaries, and a MAT results file.

## Reference scenario

The defaults are defined in [`config_parameters.m`](config_parameters.m):

| Parameter | Default |
| --- | --- |
| Reference location | Hatay / Antakya, Türkiye |
| Latitude / longitude | 36.20° N / 36.16° E |
| Minimum elevation | 10° |
| Simulation start | 2026-03-01 00:00 |
| Duration / sampling | 24 hours / 5 seconds |
| Orbit altitude | 600 km |
| Inclination / eccentricity | 53° / 0 |
| RAAN / initial true anomaly | 0° / 0° |
| Carrier frequency | 2 GHz |
| Terminal transmit power / antenna gain | 23 dBm / 0 dBi |
| Satellite receive gain | 25 dBi |
| Channel bandwidth | 180 kHz |
| System noise temperature | 300 K |
| Additional losses | 3 dB |
| Emergency message size | 1,120 bits (140 bytes) |
| Reference modulation | BPSK |
| Study-defined maximum-wait target | 60 minutes |

These values are **simulation inputs**, not measured performance results. The 60-minute waiting-time target is specific to this study and should not be interpreted as a 3GPP emergency-service requirement.

## Requirements

- MATLAB with support for the functions used by the scripts (including `datetime`, plotting, and `exportgraphics`).
- **Optional:** Satellite Communications Toolbox. `compute_visibility.m` uses `satelliteScenario`, `satellite`, `groundStation`, and `aer` when available; otherwise it falls back to Keplerian/ECEF geometry.
- **Optional:** Communications Toolbox for `berawgn`. The message-success routines include analytical BER fallbacks.

`find_orbit_for_hatay.m` is an **optional utility that explicitly requires Satellite Communications Toolbox**. It is not called by the main script, which uses the configured RAAN and initial true anomaly without automatic tuning.

## Required files

The complete supplied MATLAB source set is organized as follows (keep these files together):

```text
.
├── main_iac_hatay_simulation.m    # Main workflow
├── main_iac_constellation.m      # Walker-Delta configuration comparison
├── config_parameters.m          # Scenario, orbit, RF, and output settings
├── compute_visibility.m         # Elevation mask and access statistics
├── compute_orbit_geometry.m     # Alternative Keplerian/ECEF geometry routine
├── leo_elevation_series.m       # Vectorized elevation / range / azimuth
├── compute_wait_from_mask.m     # Access-window and waiting-time metrics
├── compute_link_budget.m        # FSPL, received power, noise and SNR
├── compute_doppler.m            # Doppler estimation
├── compute_message_success.m    # BER and message success probabilities
├── compute_summary.m            # Summary statistics
├── compute_thesis_q12.m         # Additional thesis metrics
├── find_orbit_for_hatay.m       # Optional toolbox-based orbit search
├── plot_iac_figures.m           # Paper figures 2–5
├── plot_wait_vs_T.m             # Paper figure 6
├── plot_thesis_q12.m            # Additional thesis figures
├── setup_iac_simulation.m       # MATLAB path and output folder setup
└── export_results.m             # Paper/thesis summary and figure export
```

**Filename note:** The uploaded `plot_wait_vs_T(1).m` contains the function `plot_wait_vs_T`. Rename it to **`plot_wait_vs_T.m`** before running the simulation. A correctly named copy is provided alongside this README.

## Running the simulation

1. Place all 18 `.m` files in the same directory. Ensure the plot file is named `plot_wait_vs_T.m` (without `(1)`).
2. Open MATLAB and set that directory as the current folder.
3. Review the parameters in `config_parameters.m`.
4. Run:

```matlab
main_iac_hatay_simulation
```

The main script loads the parameters, evaluates satellite visibility, computes link metrics and message success, generates summary and thesis analyses, evaluates Walker-Delta configurations, and writes output to the `results/` directory.

To run the constellation-comparison function separately (once any necessary setup is complete):

```matlab
p = config_parameters();
walker = main_iac_constellation(p);
```

## Analysis workflow

```text
config_parameters
       |
       v
compute_visibility ----> leo_elevation_series
       |                        |
       |                compute_wait_from_mask
       v
compute_link_budget
       |
       +----> compute_doppler
       +----> compute_message_success
       |                |
       +----------------+----> compute_summary
                                |
                                +----> compute_thesis_q12
                                +----> plot_iac_figures
                                +----> plot_thesis_q12

main_iac_constellation ---> leo_elevation_series
                       ---> compute_wait_from_mask
                       ---> plot_wait_vs_T

export_results ---> paper_summary.txt / thesis_q12_summary.txt
               ---> copies paper figure 2–6 exports
```

The constellation study evaluates the following `(T, P, F)` configurations, where `T` denotes total satellites, `P` orbital planes, and `F` relative phasing:

`(1,1,0)`, `(6,6,3)`, `(8,4,2)`, `(9,3,0)`, `(12,6,0)`, `(16,4,3)`, `(20,5,4)`, `(24,6,1)`.

## Outputs

The included plotting functions write these files into `results/`:

| Output | Description |
| --- | --- |
| `fig2_elevation_range.png/.pdf` | Elevation and slant range over time |
| `fig3_fspl_snr.png/.pdf` | Free-space path loss and SNR |
| `fig4_doppler.png/.pdf` | Doppler shift |
| `fig5_message_success.png/.pdf` | BPSK BER and message success probability |
| `fig6_wait_vs_T.png/.pdf` | Maximum waiting time vs. constellation satellite count |
| `thesis_q1_q3_geometri_fspl.png` | Geometry and path loss vs. elevation |
| `thesis_q4_q5_snr.png` | SNR vs. elevation |
| `thesis_q6_doppler.png` | Doppler vs. elevation |
| `thesis_q7_modulasyon_ber.png` | BER across modulation assumptions |
| `thesis_q8_doppler_ber.png` | Illustrative residual-Doppler BER analysis |
| `thesis_q9_q11_pmsg.png` | Message success probability vs. elevation |
| `walker_continuity_matlab.txt` | Walker configuration visibility/waiting-time table |
| `paper_summary.txt` | Main simulation summary metrics |
| `thesis_q12_summary.txt` | Thesis extensions and residual-Doppler table |
| `iac_hatay_results.mat` | Saved simulation structures (main script) |

`export_results.m` also copies `fig2`–`fig6` PNG/PDF files to a `paper/figures/` directory located relative to the code directory (`fullfile(fileparts(p.output.dir), "..", "..", "paper", "figures")`). This is the path defined in the supplied MATLAB source and may need adjustment for your repository layout. Thesis plots remain in `results/`.

## Link budget model

`compute_link_budget.m` evaluates the following quantities for samples above the elevation mask:

- **FSPL (dB):** `32.44 + 20 log10(distance_km) + 20 log10(frequency_MHz)`.
- **Received power (dBm):** transmit power + transmit antenna gain + receive antenna gain − FSPL − additional losses.
- **Thermal noise (dBm):** `10 log10(k_B × T_sys × B) + 30`.
- **SNR (dB):** received power − thermal noise.

These are simplified theoretical link-budget calculations, not measured radio-channel data.

## Methodological notes and limitations

- The orbit is an idealized **circular Keplerian orbit** with Earth rotation. The fallback geometry is not a high-fidelity orbit propagator, and the configured orbit is **not a real operator TLE**.
- Access is determined using a **10° elevation mask**. Visibility does not necessarily imply a decodable link or successful emergency-message delivery.
- Doppler is calculated from toolbox output when available or from a numerical range-rate gradient on the full time series. The full-series approach avoids discontinuities caused by differentiating only isolated visible samples.
- The packet-success model uses `P_msg = (1 - BER)^N` for `N = 1120` bits, reflecting a theoretical independent-bit-error approximation without explicit coding, retransmission, or protocol overhead.
- BPSK is the **paper reference case**. QPSK and 8-PSK are additional comparisons at the same assumed link-budget SNR; the scripts adjust bit energy according to bits per symbol.
- Doppler-residual and usable-pass results are analytical extensions, **not field tests** or a complete receiver synchronization model.
- Access/waiting-time figures are computed for the selected geometry and finite 24-hour window. The wraparound treatment is a study-specific metric, not a statement of continuous real-world coverage.
- This repository does not establish performance compliance with any satellite operator or emergency-services standard.

## License and citation

No license or publication citation is specified in the supplied source files. Add a `LICENSE` file and a citation to the associated paper or thesis if you want to make the intended reuse terms and academic attribution explicit.
