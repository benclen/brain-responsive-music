function stream_live_eeg(channel_idx)
% STREAM_LIVE_EEG - Real-time Oscilloscope for OpenBCI
%
% Usage: Run from project root directory:
%   cd /Users/benjiman/Documents/brain-responsive-music
%   stream_live_eeg(6)  % Monitors Channel 5 (Index 6)
% ---------------------------------------------------------

    % --- DEFAULTS ---
    if nargin < 1
        channel_idx = 6; % Default to Channel 5 (Temporal)
    end
    
    % Hardcoded Port (The one that works)
    PORT_NAME = '/dev/cu.usbserial-DM0258GH'; 
    BOARD_ID = int32(0);
    FS = 250;
    WINDOW_SECONDS = 5; 
    BUFFER_SIZE = FS * WINDOW_SECONDS;

    % --- FILTER SETUP ---
    % 50Hz Notch Filter (UK Mains)
    d_notch = designfilt('bandstopiir','FilterOrder',2, ...
               'HalfPowerFrequency1',48, 'HalfPowerFrequency2',52, ...
               'DesignMethod','butter','SampleRate',FS);

    % --- GRAPHICS SETUP ---
    f = figure('Name', ['Live EEG Monitor - Channel ' num2str(channel_idx-1)], ...
               'Color', 'w', 'NumberTitle', 'off');
    
    % Main Plot
    ax = axes('Parent', f);
    hLine = plot(ax, zeros(1, BUFFER_SIZE), 'LineWidth', 1);
    
    % Styling
    grid(ax, 'on');
    title(ax, 'Real-Time Alpha Monitor (Close Eyes to Test)');
    xlabel(ax, 'Time (s)');
    ylabel(ax, 'Amplitude (uV)');
    ylim(ax, [-80 80]); % Fixed scale for Brain Waves
    xlim(ax, [0, WINDOW_SECONDS]);
    
    % Time Vector for X-axis
    t_vec = linspace(0, WINDOW_SECONDS, BUFFER_SIZE);
    set(hLine, 'XData', t_vec);

    % --- CONNECTION ---
    try
        % Clean up any old sessions
        if exist('BoardShim', 'class')
            try BoardShim.release_all_sessions(); catch, end
        end
        
        params = BrainFlowInputParams();
        params.serial_port = PORT_NAME;
        params.timeout = 15;
        
        board = BoardShim(BOARD_ID, params);
        board.prepare_session();
        board.start_stream(45000, '');
        
        disp('>> STREAMING... Press Ctrl+C in Command Window to stop.');
        
        % --- MAIN LOOP ---
        data_buffer = zeros(1, BUFFER_SIZE);
        
        while ishandle(f) % Run until window is closed
            % 1. Get new data points
            num_new = board.get_board_data_count(0);
            if num_new > 0
                new_chunk = board.get_board_data(num_new, 0);
                new_signal = new_chunk(channel_idx, :);
                
                % 2. Rolling Buffer Update
                % Shift left, append new
                nb = length(new_signal);
                if nb > BUFFER_SIZE
                    data_buffer = new_signal(end-BUFFER_SIZE+1:end);
                else
                    data_buffer = [data_buffer(nb+1:end), new_signal];
                end
                
                % 3. Real-Time Processing Pipeline
                % A. Detrend (Remove DC Offset)
                proc_data = data_buffer - mean(data_buffer);
                
                % B. Notch Filter (Remove 50Hz)
                % (Note: Filtering the buffer frame-by-frame is a visualization hack,
                % but works perfectly for looking at waves)
                proc_data = filtfilt(d_notch, proc_data);
                
                % 4. Draw
                set(hLine, 'YData', proc_data);
                drawnow limitrate;
            end
            pause(0.04); % ~25 fps
        end
        
    catch e
        disp('>> STOPPING STREAM.');
        try board.stop_stream(); board.release_session(); catch, end
        if ishandle(f), close(f); end
        rethrow(e);
    end
    
    % Final Cleanup
    try board.stop_stream(); board.release_session(); catch, end
    disp('>> SESSION ENDED.');
end