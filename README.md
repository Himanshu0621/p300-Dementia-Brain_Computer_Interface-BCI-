# Real-Time Non-Invasive BCI Framework for Cognitive Assessment in Dementia

A reactive Brain-Computer Interface (BCI) pipeline that uses the **P300 event-related potential (ERP)** as an objective, quantifiable biomarker of cognitive state — motivated by the fact that dementia is typically diagnosed too late for early intervention to be most effective.

Built around a live EEG oddball paradigm (visual "target vs. standard" stimuli), real-time LSL-based data acquisition from a Unicorn EEG headset, and offline ERP extraction/visualization in MATLAB.

![P300 ERP result — clear target/non-target separation in the 300–600 ms window](docs/images/p300_erp_result.png)

## Motivation

Dementia (Alzheimer's being the most common form) progressively impairs memory, attention, decision-making, and behavior. Diagnosis today relies heavily on subjective clinical assessment and typically happens after significant decline has already occurred. The P300 — a positive-going ERP component that appears ~300 ms after a subject consciously detects a rare "oddball" stimulus — is a well-documented, clinically validated biomarker: its **amplitude drops and its latency increases** with cognitive decline, and it is directly linked to attention allocation and working memory updating. This makes it a strong candidate for a non-invasive, objective, real-time cognitive screening tool.

| Project requirement | P300 characteristic | Why it fits |
|---|---|---|
| Non-invasive EEG system | Strong scalp-level ERP | Easily detectable with standard EEG |
| Real-time detection | Time-locked (~300 ms) response | Enables fast stimulus-response classification |
| Cognitive state monitoring | Reflects attention & working memory updating | Direct biomarker of cognitive processing |
| Early detection of decline | Amplitude ↓ and latency ↑ in dementia | Clinically validated cognitive indicator |

## Pipeline

![Pipeline](docs/images/pipeline_diagram.png)

1. **Visual Stimulus** — an oddball paradigm rendered full-screen: a frequent "standard" stimulus (X) and a rare "target" stimulus (O, ~10% probability)
2. **Real-time Data Acquisition** — 8-channel EEG streamed live via Lab Streaming Layer (LSL) from a g.tec Unicorn headset
3. **Preprocessing / Filtering** — 4th-order Butterworth bandpass filter (0.5–15 Hz)
4. **Epoching & Segmentation** — 2-second epochs, 200 ms pre-stimulus baseline correction, split into target vs. non-target trials
5. **ERP Extraction & Visualization** — trial-averaged ERP waveforms per condition, with the 300–600 ms P300 window highlighted

## Repository contents

```
scripts/
  Oddball_Paradigm.m       # Real-time stimulus presentation + LSL EEG acquisition
  P300_ERP_Extraction.m    # Offline filtering, epoching, baseline correction, ERP plotting
docs/
  images/                  # Result figures and pipeline diagram
```

### `Oddball_Paradigm.m`
Presents the visual oddball task and streams EEG in real time:
- Connects to a Unicorn EEG stream over LSL (`liblsl-Matlab`)
- Randomizes target/standard stimulus order (10% target ratio, 100 trials)
- Uses the LSL local clock (rather than MATLAB's system clock) for event marker timestamps, since this was critical for keeping stimulus-EEG synchronization accurate for publication-quality analysis
- Logs per-trial flip latency to characterize stimulus-presentation jitter
- Saves raw EEG, event markers, and timing metadata to a `.mat` file

### `P300_ERP_Extraction.m`
Offline analysis of the recorded session:
- 0.5–15 Hz Butterworth bandpass filter (zero-phase, `filtfilt`) per trial
- 200 ms pre-stimulus baseline correction
- Splits epochs into target (oddball) vs. non-target (standard) trials based on event markers
- Plots grand-average ERP waveforms across all 8 channels, highlighting the 300–600 ms P300 window

## Results

The oddball paradigm and ERP extraction pipeline were run across multiple subjects. In every case, the target (oddball) condition produced a clear positive deflection within the 300–600 ms P300 window relative to the non-target condition — the expected P300 signature — confirming the acquisition and processing pipeline works consistently across different individuals, not just a single cherry-picked run.

| Subject N | Subject J |
|---|---|
| ![Subject N, run 1](results/P300_ERP_N_01.png) | ![Subject J, run 1](results/P300_ERP_J_01.png) |
| ![Subject N, run 2](results/P300_ERP_N_02.png) | ![Subject J, run 2](results/P300_ERP_J_02.png) |
| ![Subject N, run 3](results/P300_ERP_N_03.png) | |

| Subject M |
|---|
| ![Subject M, run 1](results/P300_ERP_M_01.png) |

Full-resolution figures for all subjects/runs are in [`results/`](results).

## Engineering challenges & approach

Getting accurate, low-jitter stimulus-EEG synchronization turned out to be the hardest part of this project:

- **OpenViBE** (initial approach): built-in P300-speller paradigm showed large timestamp drift (3-digit ms range) and an unexpected negative peak polarity — not usable for reliable ERP extraction.
- **LSL streaming**: more control over acquisition, but Bluetooth introduced its own timestamp synchronization delay and noise.
- **Final approach**: a custom oddball paradigm in MATLAB using the LSL local clock for event markers (rather than relying on GPU/render-loop timing), which reduced drift enough to recover a clean, textbook P300 waveform.

## Future work

- Apply ICA for artifact removal and PCA for dimensionality reduction
- Move from offline ERP averaging to real-time single-trial classification (true reactive BCI)
- Improve synchronization further with a dedicated timestamp-correction algorithm
- Explore deep learning-based classifiers for single-trial P300 detection

## Background / requirements

- MATLAB with the Signal Processing Toolbox
- [liblsl-Matlab](https://github.com/labstreaminglayer/liblsl-Matlab) for Lab Streaming Layer support
- A g.tec Unicorn EEG headset (or any LSL-compatible 8-channel EEG system) with the Unicorn LSL Connector running

## References

- [Brain-Computer Interface System for Training Memory and Attention in Elderly — ClinicalTrials.gov (NCT02228187)](https://clinicaltrials.gov/study/NCT02228187)
- [Online Detection of P300 and Error Potentials in a BCI](https://pmc.ncbi.nlm.nih.gov/articles/PMC2821756/)
- [Utility of the P300 EEG Biomarker in the Early Identification of Alzheimer's Disease: A Systematic Review — Neurology (2025)](https://www.neurology.org/doi/10.1212/WNL.0000000000211707)

## Data availability & privacy

The EEG recordings used to generate the results in this repository were collected by the project team from ourselves as volunteer subjects. Because EEG is biometric data and its subjects include identifiable teammates, the **raw recordings are intentionally not published in this repository** (see `.gitignore`) — only the acquisition and analysis code is shared. This follows standard data-protection practice for biometric data under GDPR, and mirrors the confidentiality approach used for the clinical-partner data referenced in the author's related work.

## Team & attribution

This project was carried out as part of the *Advanced Brain-Computer Interfaces* course, Winter Semester 2025/2026, at the **Systems Neuroscience & Neurotechnology Unit, HTW des Saarlandes / Universität des Saarlandes**, under the supervision of **Dr. Denial J. Strausse** and **Mr. Thobias Grüen**.

**Project team (equal contribution to study design, data collection, and the course deliverable):**
- Maharshi Patel (5021182)
- **Himanshu Tripathi (5021295)**
- Nevil Vora (5019036)
- Jatin Chouhan (5021373)

**Repository maintainer:** Himanshu Tripathi — this repository packages the real-time acquisition (`Oddball_Paradigm.m`) and offline ERP extraction (`P300_ERP_Extraction.m`) code that I personally wrote and ran as part of the team's shared codebase, published here for portfolio purposes with the team's project results and framing credited above.

If you build on or reference this work, please credit the full project team and supervisors listed above, and cite the sources below.

### Suggested citation
```
Patel, M., Tripathi, H., Vora, N., Chouhan, J. (2026). Real-Time Non-Invasive BCI
Framework to Assess Dementia Patients' Brain Work. Course project, Advanced
Brain-Computer Interfaces, Systems Neuroscience & Neurotechnology Unit,
HTW des Saarlandes / Universität des Saarlandes. Supervised by D. J. Strausse
and T. Grüen.
```
