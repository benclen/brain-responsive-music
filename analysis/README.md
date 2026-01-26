# Analysis Scripts

This directory contains offline analysis scripts for processing recorded EEG data.

## Purpose

Unlike the real-time scripts in `src/`, these tools are for:
- Post-hoc analysis of experimental sessions
- Validation of signal processing pipelines
- Generating figures and statistics
- Testing new algorithms before real-time implementation

## Typical Workflow

1. Record data during live session (save to `data/raw/`)
2. Run analysis scripts on saved data
3. Evaluate results, adjust parameters
4. Implement validated approach in real-time scripts

## Placeholder

*Add analysis scripts here as the project develops...*

Examples of future scripts:
- `plot_spectrogram.m` - Visualize frequency content over time
- `validate_phase_estimation.m` - Compare phase methods on recorded data
- `measure_latency.m` - Calculate system round-trip delay
- `compare_sessions.m` - Statistical comparison across experiments
