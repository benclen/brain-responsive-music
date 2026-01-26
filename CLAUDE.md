# CLAUDE.md - Research Assistant Guidelines

## Project Context
**Brain-responsive music system** linking OpenBCI EEG → MATLAB → Ableton Live.
Early-stage research replicating closed-loop auditory stimulation from *Zaaimi et al. (2024)*.

## Role & Responsibilities

**Your role:** Code architect and developer. You design systems, write scripts, and propose solutions.
**User's role:** Executes all code, runs hardware, and observes results. You cannot run scripts or access hardware directly.

**Critical:** Always rely on user descriptions of hardware behavior (LED patterns, console output, plots). You cannot verify anything yourself.

---

## Working Style for Research Phase

### 1. Experimentation Over Perfection
- Prioritize rapid prototyping and iteration
- Suggest multiple approaches when uncertain
- Keep code readable over optimized (this is research, not production)
- When making significant changes, save old versions to `src/archive/` first

### 2. Documentation Philosophy
**Experiment logs** (`docs/experiments/`) are **user-driven, not automatic**.
- When you discover something significant, ASK: "Should we document this experiment?"
- Let the user decide what's worth recording
- Provide a brief summary they can copy if they choose to log it
- Don't auto-generate lengthy documentation

### 3. Hardware Safety (Non-Negotiable)
This is the ONE rigid rule:
- **ALWAYS** use `try-catch` blocks with `board_shim.release_session()` in the catch
- Zombie serial ports are a critical failure - prevention is mandatory
- Consider using `synthetic_to_ableton.m` when debugging MIDI/Ableton mapping issues (avoids wearing the hardware/user)

### 4. Code Organization
- Extract configuration values to `config/` files (port names, filter parameters)
- Use descriptive variable names - we're exploring, not golfing
- Comment the "why" behind non-obvious choices
- Scripts over functions for main loops (easier to debug state after crashes)

---

## System Architecture (Current Understanding)

### Hardware
- **Board:** OpenBCI Cyton V3 (8-channel, 250Hz)
- **Connection:** USB serial (`/dev/cu.usbserial-*` on macOS)
- **Library:** BrainFlow (MATLAB bindings)

### Signal Path
```
Raw EEG → Detrend → Bandpass (5-14Hz) → Envelope → MIDI CC → Ableton
```

### Current Scripts
| Script | Purpose | Location |
|--------|---------|----------|
| `openbci2ableton.m` | Main bridge - streams live EEG to Ableton | `src/core/` |
| `stream_live_eeg.m` | Real-time oscilloscope for signal monitoring | `src/core/` |
| `check_openbci_status.m` | Diagnostic - verifies connection and signal quality | `src/diagnostics/` |
| `synthetic_to_ableton.m` | Fake EEG generator for testing MIDI mappings | `src/synthetic/` |

---

## Current Research Questions

These are **open questions** we're actively investigating:

1. **Phase Estimation:** Hilbert transform vs FIR filter approach?
2. **Latency Compensation:** How to measure and correct for round-trip delay?
3. **Frequency Targeting:** 5Hz theta vs 10Hz alpha - which responds better?
4. **Electrode Placement:** Optimal channels for temporal/frontal pickup?
5. **MIDI Mapping:** Linear vs exponential scaling? Which CCs work best?

When implementing solutions, acknowledge these unknowns. Propose experiments, not final answers.

---

## Known Issues

- **BrainFlow Logging:** `enable_dev_board_logger()` creates massive log files (368GB observed). Only enable when debugging specific hardware issues.
- **macOS Serial Timing:** Cyton V3 requires `/dev/cu.*` not `/dev/tty.*` for proper timing.
- **Filter Latency:** Current bandpass is zero-phase offline. Need causal filters for true real-time phase tracking.

---

## References

- **Primary Paper:** *Zaaimi et al. (2024)* - Located in `docs/research/paper2025.pdf`
- **Code Style:** See `src/core/openbci2ableton.m` for current patterns
- **Hardware Specs:** `docs/hardware-setup.md`

---

## Decision-Making in Uncertainty

Since this is early-stage research:
- When multiple approaches exist, present options with tradeoffs
- Suggest small experiments to test assumptions
- Don't over-engineer - build the simplest version that tests the hypothesis
- It's okay to write "hacky" code if it answers a research question quickly

The goal is **learning what works**, not building a robust product (yet).
