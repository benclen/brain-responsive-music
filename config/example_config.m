% CONFIG - Hardware and Signal Processing Parameters
% Copy this file and customize for your setup
%
% Usage:
%   1. Copy to config/my_config.m
%   2. Update values for your hardware
%   3. Load in scripts: run('config/my_config.m')

%% Hardware Configuration
PORT_NAME = '/dev/cu.usbserial-DM0258GH';  % Update with your serial port
BOARD_ID = int32(0);                        % 0 = Cyton, 2 = Cyton+Daisy
CHANNEL_IDX = 6;                            % MATLAB array index (Channel 5 = index 6)
Fs = 250;                                   % Sampling rate (Hz)

%% Signal Processing
% Bandpass Filter (Theta + Alpha)
FILTER_LOW_CUTOFF = 5;    % Hz
FILTER_HIGH_CUTOFF = 14;  % Hz
FILTER_ORDER = 4;         % Butterworth order

% Notch Filter (Mains Hum)
NOTCH_FREQ = 50;          % Hz (50 for EU/AU, 60 for US)

%% MIDI Configuration
MIDI_DT = 1/Fs;           % Time between MIDI messages
MIDI_CC_NUMBER = 7;       % CC 7 = Volume, CC 1 = Modulation
MIDI_CHANNEL = 1;         % MIDI channel (1-16)

%% Visualization
BUFFER_LEN = 300;         % Number of samples to display
UPDATE_RATE = 0.01;       % Update interval (seconds)

%% Gain and Scaling
GAIN = 1.5;               % Signal amplification
MIDI_OFFSET = 0.5;        % Center point (0-1, maps to MIDI 0-127)

%% BrainFlow Logging
ENABLE_LOGGING = false;   % Set to true only when debugging hardware
LOG_FILE = 'data/logs/brainflow_log.txt';
