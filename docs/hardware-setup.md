# Hardware Setup

## OpenBCI Cyton V3

### Specifications
- **Board ID:** 0 (in BrainFlow)
- **Channels:** 8
- **Sampling Rate:** 250 Hz
- **Resolution:** 24-bit ADC
- **Input Range:** ±187.5 μV to ±750 μV (gain dependent)

### macOS Connection
- **Port:** `/dev/cu.usbserial-XXXXXXXX` (replace with your serial number)
- **Important:** Use `/dev/cu.*` NOT `/dev/tty.*` for proper V3 timing
- **Driver:** FTDI USB serial driver (built into macOS)

### Current Configuration
- **Active Channel:** Channel 5 (Index 6 in MATLAB arrays)
- **Reference:** Standard reference (not SRB)
- **Gain:** Default (24x)

## MIDI Configuration (macOS)

### IAC Driver Setup
1. Open "Audio MIDI Setup" application
2. Window → Show MIDI Studio
3. Double-click "IAC Driver"
4. Check "Device is online"
5. Ensure "Bus 1" exists in Ports list

### MATLAB MIDI
- **Library:** Built-in MIDI support (R2020b+)
- **Default Device:** Usually "IAC Driver Bus 1" (index 1)
- **Message Type:** Control Change (CC)
- **Primary CC:** CC 7 (Volume) - mapped to various parameters in Ableton

## Ableton Live

### MIDI Input Setup
1. Preferences → Link/Tempo/MIDI
2. In "MIDI Ports" section, find "IAC Driver Bus 1"
3. Enable "Track" and "Remote"

### Common Mappings
- **CC 7 (Volume):** Auto Filter Cutoff, LFO Rate, Oscillator Pitch
- **CC 1 (Modulation):** Filter Resonance, Reverb Mix
- **CC 74:** Various effect parameters

### Recommended Instruments/Effects
- **Operator:** For pitch modulation
- **Auto Filter:** For timbral changes (cutoff tracking)
- **Arpeggiator:** For rhythmic triggering (future implementation)
- **CV Tools (Max for Live):** For precise voltage-style control

## Electrode Placement

### Current Setup
- **Channel 5:** Temporal lobe (left hemisphere)
- **Ground:** Ear clip or mastoid
- **Reference:** Opposite ear or forehead

### Signal Quality Indicators
- **Good:** ±50 μV fluctuations, clear alpha peaks (8-12 Hz)
- **Poor (Railing):** Signal stuck at +/- max values
- **Noisy:** Large 50/60 Hz spikes (mains hum)

### Troubleshooting
- Dry electrodes: Add conductive gel or water
- Motion artifacts: Reduce cable movement
- Mains hum: Move away from power cables, use notch filter

## Known Hardware Issues

1. **Zombie Serial Ports:** Cyton V3 can lock the serial port if session not released properly
   - **Solution:** Always use `board_shim.release_session()` in try-catch blocks
   - **Recovery:** Restart MATLAB or use `check_openbci_status.m`

2. **Packet Loss:** USB hub issues or cable length
   - **Solution:** Use direct USB connection, shorter cable

3. **Verbose Logging:** BrainFlow creates massive log files
   - **Solution:** Comment out `BoardShim.enable_dev_board_logger()` unless debugging
