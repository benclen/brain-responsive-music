% OPENBCI TO ABLETON BRIDGE
% ---------------------------------------------------------
% Based on: musetomidi.m (Author's script)
% Adapted for: OpenBCI Cyton (Channel 5)
% Output: MIDI CC 7 (Volume) -> Ableton Live
%
% Usage: Run from project root directory:
%   cd /Users/benjiman/Documents/brain-responsive-music
%   run('src/core/openbci2ableton.m')
% ---------------------------------------------------------

% 1. CLEANUP
try board_shim.stop_stream(); catch, end
try board_shim.release_session(); catch, end
close all; clear all;

% --- CONFIGURATION ---
% Hardware
PORT_NAME = '/dev/cu.usbserial-DM0258GH';
BOARD_ID = int32(0); % Cyton
CHANNEL_IDX = 6;     % Channel 5 (Temporal)
Fs = 250;            % Cyton Sampling Rate (Hz)
MIDI_DT = 1/Fs;      % Time between samples (0.004s)

% Processing
GAIN = 1.5;          % Increase this if the signal is too weak in Ableton
BUFFER_LEN = 300;    % For visualization

% 2. MIDI SETUP
try
    availableDevices = mididevinfo;
    % Automatically pick the first output (usually IAC Driver on Mac)
    device = mididevice(availableDevices.output(1).ID);
    disp(['MIDI Output: ' availableDevices.output(1).Name]);
catch
    error('No MIDI Interface found! Enable "IAC Driver" in Audio MIDI Setup.');
end

% 3. FILTER SETUP (Matched to Author''s Paper)
% Bandpass 5-14 Hz (Theta + Alpha)
[filtb, filta] = butter(4, 14*2/Fs, 'low');
[filtd, filtc] = butter(4, 5*2/Fs, 'high');

% Filter States (to keep continuity between loops)
Zf_low = zeros(max(length(filta), length(filtb))-1, 1);
Zf_high = zeros(max(length(filtc), length(filtd))-1, 1);

% 4. VISUALIZATION SETUP
f = figure('Name', 'Brain -> Ableton', 'Color', 'w');
subplot(2,1,1);
hRaw = plot(zeros(1, BUFFER_LEN)); 
title('Raw EEG (Channel 5)'); axis tight;
subplot(2,1,2);
hMidi = plot(zeros(1, BUFFER_LEN), 'r'); 
title('MIDI Output (CC 7)'); ylim([0 127]);

% 5. CONNECT TO OPENBCI
% WARNING: BrainFlow logging creates HUGE files (100GB+ in hours)
% Only uncomment these lines when debugging specific hardware issues
% BoardShim.set_log_file('data/logs/brainflow_log.txt');
% BoardShim.enable_dev_board_logger();
params = BrainFlowInputParams();
params.serial_port = PORT_NAME;
params.timeout = 15;

try
    board_shim = BoardShim(BOARD_ID, params);
    board_shim.prepare_session();
    board_shim.start_stream(45000, '');
    disp('>> STREAMING TO ABLETON... (Ctrl+C to stop)');
    
    % --- MAIN LOOP ---
    vis_buffer_raw = zeros(BUFFER_LEN, 1);
    vis_buffer_midi = zeros(BUFFER_LEN, 1);
    
    while ishandle(f)
        num_samples = board_shim.get_board_data_count(0);
        
        if num_samples > 0
            % Get data
            chunk = board_shim.get_board_data(num_samples, 0);
            raw_signal = chunk(CHANNEL_IDX, :); 
            
            % 1. Detrend (Remove DC Offset)
            % For streaming, we subtract the mean of the current chunk.
            % (A real-time highpass filter is better, but this mirrors the author's logic)
            centered = raw_signal - mean(raw_signal);
            
            % 2. Scale for Filtering
            % The Muse is +/- 800uV, Cyton is +/- 100uV. 
            % We normalize slightly so the gain behaves similarly.
            input_signal = centered / 100; 
            
            % 3. Apply Filters (Step-by-Step to preserve state)
            [filtered_low, Zf_low] = filter(filtb, filta, input_signal, Zf_low);
            [filtered_final, Zf_high] = filter(filtd, filtc, filtered_low, Zf_high);
            
            % 4. Apply Gain & Offset
            processed = (filtered_final * GAIN) + 0.5; % Center at 0.5 (MIDI 64)
            
            % 5. Clip to 0-1
            processed(processed > 1) = 1;
            processed(processed < 0) = 0;
            
            % 6. Convert to MIDI (0-127)
            midi_vals = floor(processed * 127);
            
            % 7. Send MIDI Messages
            msg = [];
            for j = 1:length(midi_vals)
                % Create message with precise timestamp spacing
                % CC 7 = Volume Control
                timestamp = double(j-1) * MIDI_DT; 
                msg = [msg, midimsg('ControlChange', 1, 7, midi_vals(j), timestamp)];
            end
            midisend(device, msg);
            
            % 8. Update Plots
            vis_buffer_raw = [vis_buffer_raw(num_samples+1:end); centered'];
            vis_buffer_midi = [vis_buffer_midi(num_samples+1:end); midi_vals'];
            
            set(hRaw, 'YData', vis_buffer_raw);
            set(hMidi, 'YData', vis_buffer_midi);
            drawnow limitrate;
        end
        pause(0.01); % Yield to MATLAB
    end

catch e
    disp('ERROR:');
    disp(e.message);
    try board_shim.stop_stream(); catch, end
    try board_shim.release_session(); catch, end
end