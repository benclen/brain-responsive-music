# Brain-Responsive Music

Real-time brain-computer interface (BCI) for generative music control. This project streams live EEG data from an OpenBCI Cyton board through MATLAB to control synthesis parameters in Ableton Live.

## Project Status

**Early-stage research** - currently exploring closed-loop auditory stimulation based on *Zaaimi et al. (2024)*.

## Overview

```
OpenBCI Cyton (EEG) → BrainFlow → MATLAB → IAC MIDI → Ableton Live
```

The system performs real-time signal processing on brain activity and translates specific frequency bands (theta 5Hz, alpha 10Hz) into musical parameters like filter cutoff, timing, and modulation depth.

## Quick Start

### Prerequisites
- MATLAB R2024a (with Signal Processing Toolbox)
- OpenBCI Cyton V3 board
- BrainFlow library (MATLAB bindings)
- Ableton Live (with IAC Driver enabled on macOS)

### Running the System

**Important:** Run all commands from the project root directory (`/Users/benjiman/Documents/brain-responsive-music`)

1. **Check hardware connection:**
   ```matlab
   cd /Users/benjiman/Documents/brain-responsive-music
   run('src/diagnostics/check_openbci_status.m')
   ```

2. **Stream to Ableton:**
   ```matlab
   run('src/core/openbci2ableton.m')
   ```

3. **Test without hardware:**
   ```matlab
   run('src/synthetic/synthetic_to_ableton.m')
   ```

**Note:** BrainFlow logging is disabled by default to prevent massive log files (100GB+). Only enable it when debugging hardware issues by uncommenting the logging lines in the scripts.

## Project Structure

```
├── src/
│   ├── core/          # Main streaming scripts
│   ├── diagnostics/   # Hardware testing tools
│   ├── synthetic/     # Synthetic data generators
│   └── archive/       # Old versions
├── docs/
│   ├── research/      # Papers and research notes
│   ├── experiments/   # Experiment logs
│   └── hardware-setup.md
├── data/              # Experimental data (not in git)
├── analysis/          # Post-processing scripts
└── config/            # Configuration files
```

## Research Goals

1. Implement real-time phase estimation (Hilbert/FIR methods)
2. Measure and compensate for system latency
3. Map brain phase to musical parameters:
   - Timbral: Filter cutoff modulation
   - Temporal: Note triggering and arpeggiator control

## Documentation

- **CLAUDE.md** - Development guidelines for AI assistance
- **docs/hardware-setup.md** - Hardware configuration details
- **docs/experiments/** - Log of experimental findings

## Current Limitations

- Single-channel processing (using Channel 5)
- Simple amplitude-to-MIDI mapping
- No phase-dependent modulation yet
- High logging overhead (disable `enable_dev_board_logger()` for performance)

## References

Zaaimi, B., et al. (2024). "Closed-loop auditory stimulation of sleep rhythms in musicians and non-musicians." *[Paper details in docs/research/]*

## License

Research project - no formal license yet.
