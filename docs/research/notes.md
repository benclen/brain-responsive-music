# Research Notes

## Key Papers

### Zaaimi et al. (2024) - Primary Reference
**File:** `paper2025.pdf`

**Key Findings:**
- Closed-loop phase-dependent auditory stimulation
- Target frequencies: 5Hz (theta), 10Hz (alpha)
- Signal processing: FIR filter for phase estimation
- Latency compensation crucial for phase-locked stimulation

**Sections to Review:**
- Section 2.3: Signal Processing methodology
- Section 3: Experimental protocol
- Figure references for filter design

---

## Open Questions

### Phase Estimation Methods
- [ ] Hilbert transform vs FIR filter - which is more robust?
- [ ] Real-time performance comparison
- [ ] How much latency does each method introduce?

### Frequency Bands
- [ ] Is 5-14Hz bandpass optimal, or should we narrow it?
- [ ] Separate theta (4-8Hz) and alpha (8-12Hz) processing?
- [ ] Individual alpha frequency (IAF) calibration needed?

### Musical Mapping Strategies
- [ ] Linear vs exponential CC scaling
- [ ] Which parameters create most salient effects?
- [ ] Threshold-based triggering vs continuous modulation

---

## Ideas to Explore

- **Multi-channel processing:** Average across channels vs single-channel
- **Adaptive filtering:** Automatically tune to individual's peak frequency
- **Phase-locking validation:** Record MIDI timestamps and EEG to verify timing
- **Subjective measures:** Develop a simple rating system for "felt connection" to music

---

## Observations

*Add dated observations here as you work with the system...*
