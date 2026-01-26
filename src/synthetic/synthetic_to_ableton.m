% Synthetic Board to Ableton Test Script
% Combines brainflow_test.m (synthetic board) with musetomidi.m (MIDI output)
% Uses synthetic EEG data to send volume control messages to Ableton
%
% Usage: Run from project root directory:
%   cd /Users/benjiman/Documents/brain-responsive-music
%   run('src/synthetic/synthetic_to_ableton.m')

% Clean up any existing connections
try
    board_shim.stop_stream();
end
try
    board_shim.release_session();
end
close all
clear all

cfg=[];

gain=0.4;

% Set up MIDI device (uses first available output device like musetomidi)
availableDevices = mididevinfo;
device = mididevice(availableDevices.output(1).ID);

status=0;

buflen=300;

buffer=zeros(buflen,2);

% Create live plotting figure
figure
for i=1:2
    subplot(2,1,i)
    h(i)=plot(buffer(:,i));
    if i==1
        title('Raw EEG Signal');
        ylabel('Amplitude');
    else
        title('MIDI Volume Values');
        ylabel('MIDI Value (0-127)');
        set(gca,'YLim',[0 127])
    end
end

% Initialize BrainFlow with synthetic board
% WARNING: BrainFlow logging creates HUGE files (100GB+ in hours)
% Only uncomment these lines when debugging specific hardware issues
% BoardShim.set_log_file('data/logs/brainflow_log.txt');
% BoardShim.enable_dev_board_logger();

params = BrainFlowInputParams();

% Use synthetic board instead of real Muse
board_shim = BoardShim(int32(-1), params);  % -1 = synthetic board
preset = int32(0);  % Default preset for synthetic board
board_shim.prepare_session();
board_shim.start_stream(45000, '');

out=[];rate=0.075;output=0;i_all=[];
Fs=256;

% Set up filters (same as musetomidi)
[filtb,filta]=butter(8,14*2/Fs,'low');   % 14 Hz lowpass
[filtd,filtc]=butter(8,5*2/Fs,'high');   % 5 Hz highpass (creates 5-14 Hz bandpass)
Zf=zeros(max(length(filta),length(filtb))-1,1);
Zf2=zeros(max(length(filtc),length(filtd))-1,1);

tp=0.003;

disp('Starting synthetic EEG -> Ableton MIDI stream...');
disp('Press Ctrl+C to stop');

while true
    num_samples=board_shim.get_board_data_count(preset);
    if num_samples>0
        data = board_shim.get_board_data(num_samples,preset);
        
        % Process synthetic data (adapted from musetomidi)
        % For synthetic board, use first few channels instead of [2 5]
        if size(data,1) >= 2
            output=mean(data(1:2,:));  % Use first 2 channels of synthetic data
        else
            output=mean(data(1,:));    % Use first channel if only one available
        end
        
        output=output/200;

        % --- GEMINI FIX STARTS HERE ---
        % If more samples are available than the buffer can hold,
        % truncate the data to only use the most recent samples.
        if num_samples > buflen
            output = output(end-buflen+1:end);
            num_samples = buflen;
        end
        % --- FIX ENDS HERE ---

        buffer(:,1)=[buffer(num_samples+1:end,1);output'];

        % Apply bandpass filtering (5-14 Hz)
        [output Zf]=filter(filtb,filta,output,Zf);
        [output Zf2]=filter(filtd,filtc,output,Zf2);
        output=output*gain;
        output=output+0.5;
        
        if num_samples>12
            output=output(end-11:end);
            num_samples=12;
        end
        msg=[];

        % Convert to MIDI range (0-127)
        output(find(output>1))=1;
        output(find(output<=0))=0;
        output=ceil(output*127);
        buffer(:,2)=[buffer(num_samples+1:end,2);output'];
        
        % Create MIDI control change messages (CC 7 = volume)
        for j=1:num_samples
            msg=[msg,midimsg('ControlChange',1,7,output(j),double(j-1)*0.0039)];
        end
        
        % Send MIDI to Ableton
        midisend(device,msg);
        
        % Update live plots
        for i=1:2
            set(h(i),'YData',buffer(:,i));
        end
        drawnow
    end
end