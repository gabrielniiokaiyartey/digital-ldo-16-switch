# 16-Switch Digital Low-Dropout Regulator (Cadence, gpdk045)

Independent project, December 2026.

I designed and simulated a digital low-dropout (LDO) regulator with 16 PMOS power switches, a clocked comparator and a bidirectional shift register. The regulator takes 1.0 V in and holds 0.9 V out while the load steps between 1 mA and 10 mA. I compared the simulated results with hand estimates, then swept switch width, clock frequency and output capacitance to study the trade-off between load-step droop and limit-cycle ripple.

**Tools:** Cadence Virtuoso (ADE Explorer), Spectre, gpdk045 (generic 45 nm kit), Verilog-A, MATLAB.

## How it works

![Block diagram](figures/fig_A_block_diagram.png)

On each rising clock edge, the comparator checks whether Vout is below Vref (0.9 V). On the falling edge, the shift register turns one more switch on if Vout is low, or one switch off if it is high. The switches that are on always form one block starting at switch 0 (thermometer code), so only one switch changes per clock edge, as in the first digital LDO by Okuma et al. [1].

The comparator and shift register are behavioral Verilog-A models (in `veriloga/`). The power switches are gpdk045 PMOS transistors.

## Design

| Parameter | Value |
|---|---|
| Vin / Vref | 1.0 V / 0.9 V |
| Load step | 1 mA → 10 mA at 20 µs, back to 1 mA at 40 µs |
| Power switches | 16 PMOS, 11 µm each (11 × 1 µm fingers, L = 45 nm) |
| Clock | 10 MHz |
| Output capacitor | 100 nF (off-chip) |
| Initial condition | Output capacitor starts at 0.9 V in all runs |

**Switch sizing:** one 11 µm switch carries 0.915 mA in the typical corner at 27 °C and 0.679 mA in the slow corner at 85 °C. In the slow corner, 16 switches give 10.9 mA, enough for the 10 mA load.

## Baseline results

![Baseline transient](figures/fig_baseline_transient.png)

| Quantity | Hand estimate | Simulation |
|---|---|---|
| Switches on at 1 mA | 1.1 | 1.09 |
| Switches on at 10 mA | 10.9 | 11 |
| Response time after the step up | 0.98 µs | about 1 µs |
| Droop after the step up | 44.3 mV | 49.6 mV |
| Ripple at 10 mA | 0.92 mV (one switch toggling) | 22.2 mV |
| Recovery after the step down | 6.4 µs | 7.15 µs |

Mean Vout is 900.6 mV at 1 mA and 900.1 mV at 10 mA. The hand estimates match the simulation well except for the ripple at 10 mA. There, the loop settles into a limit cycle that swings over several switches instead of one, so the ripple is about 24 times the one-switch value. Multiphase digital LDOs target this ripple; Kuttappa et al. report a 38% reduction compared with a conventional design [2].

The droop also depends on where in the limit cycle the load step lands. An otherwise identical run with the capacitor starting at 0 V gave 34.7 mV.

## Parameter sweeps

![Sweeps](figures/fig_I_sweeps.png)

- **Switch width (6–22 µm):** ripple at 10 mA rises from 3 mV at 8 µm to 37 mV at 22 µm. Droop falls overall, from 41 to 30 mV, but not smoothly. At 6 µm, 16 switches cannot supply 10 mA and Vout falls to 868 mV.
- **Clock (2–50 MHz):** droop falls from 142 to 8 mV, close to the hand estimate from 10 MHz upward. Ripple at 1 mA halves each time the clock doubles.
- **Output capacitance (22–470 nF):** droop falls from 174 to 11 mV, and ripple at 1 mA falls in proportion to 1/C.

![Trade-off](figures/fig_J_tradeoff.png)

Switch width mainly sets the ripple. A faster clock or a larger capacitor reduces both droop and ripple, at the cost of controller power or board space.

## Recommended design

11 µm switches, a 10 MHz clock and a 220 nF capacitor. Compared with the 100 nF baseline, droop falls from 49.6 to 25.2 mV and ripple at 10 mA from 22.2 to 14.3 mV, with no extra clock power. A 20 MHz clock with 100 nF does slightly better (20.0 mV droop, 11.4 mV ripple), but choosing between the two needs the controller's real current.

## Limitations

- The comparator and shift register are ideal behavioral models, so controller power and comparator offset are not included.
- Sources and the capacitor are ideal, and there is no layout.
- The full loop was simulated in the typical corner only.
- Each result comes from one load-step timing.
- The capacitors (22–470 nF) are too large to build on-chip at this clock rate.
- gpdk045 is a generic teaching kit, not a foundry process.

## Files

| Folder | Contents |
|---|---|
| `veriloga/` | `cmp_va.va` (comparator), `sr16_va.va` (shift register) |
| `data/` | Sweep results exported from ADE Explorer (CSV) |
| `matlab/` | `dldo_sweep_figures.m`, which draws the sweep and trade-off figures |
| `figures/` | Schematic, waveforms and sweep plots |

The gpdk045 kit and the Cadence library files are not included.

## References

[1] Y. Okuma et al., "0.5-V input digital LDO with 98.7% current efficiency and 2.7-µA quiescent current in 65nm CMOS," in *Proc. IEEE Custom Integrated Circuits Conf. (CICC)*, 2010, doi: 10.1109/CICC.2010.5617586.

[2] R. Kuttappa, L. Wang, S. Köse, and B. Taskin, "Multiphase digital low-dropout regulators," *IEEE Trans. Very Large Scale Integr. (VLSI) Syst.*, vol. 30, no. 1, pp. 40–50, Jan. 2022, doi: 10.1109/TVLSI.2021.3115037.
