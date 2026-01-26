function status = check_openbci_status()
% CHECK_OPENBCI_STATUS - The "Pre-Flight" System Check
%
% Usage: Run from project root directory:
%   cd /Users/benjiman/Documents/brain-responsive-music
%   check_openbci_status()
%
% Returns:
%   true  = All Systems Green (Ready to Record)
%   false = Hardware Error or Poor Signal
% ---------------------------------------------------------

    % --- CONFIGURATION ---
    % Your specific port (Hardcoded for convenience)
    PORT_NAME = '/dev/cu.usbserial-DM0258GH'; 
    BOARD_ID = int32(0); % Cyton
    
    status = false; % Default to fail

    % 1. CLEANUP & CONNECT
    try
        if exist('BoardShim', 'class')
            try BoardShim.release_all_sessions(); catch, end
        end
        
        params = BrainFlowInputParams();
        params.serial_port = PORT_NAME;
        params.timeout = 15; % Generous timeout for V3 board startup
        
        fprintf('1. CONNECTING to %s... ', PORT_NAME);
        board = BoardShim(BOARD_ID, params);
        board.prepare_session();
        fprintf('SUCCESS [OK]\n');
        
    catch e
        fprintf('FAILED [X]\n');
        fprintf('   Error: %s\n', e.message);
        fprintf('   Fix: Unplug Dongle, Turn Board OFF/ON, then Retry.\n');
        return;
    end

    % 2. RADIO STREAM TEST
    try
        fprintf('2. TESTING RADIO STREAM (2 seconds)... ');
        board.start_stream(45000, '');
        pause(2);
        
        % Fetch data (Preset 0 is default)
        % Note: Using try/catch for "get_board_data_count" in case of library version mismatch
        try
            count = board.get_board_data_count(0);
            data = board.get_board_data(count, 0);
        catch
            % Fallback for older BrainFlow versions
            count = board.get_board_data_count();
            data = board.get_board_data(count);
        end
        
        board.stop_stream();
        board.release_session();
        
        if size(data, 2) < 100
            error('Received too few packets (Radio Interference?)');
        end
        fprintf('SUCCESS (%d samples) [OK]\n', size(data, 2));
        
    catch e
        fprintf('FAILED [X]\n');
        fprintf('   Error: %s\n', e.message);
        try board.release_session(); catch, end
        return;
    end
    
    % 3. SIGNAL QUALITY CHECK (Channel 5)
    fprintf('3. ANALYZING SIGNAL QUALITY (Channel 5)... ');
    
    % Index 6 = Channel 5
    raw_sig = data(6, :); 
    
    % Check for RAILING (Signal stuck at max/min)
    % Typical rail values are > 150,000 uV or < -150,000 uV
    avg_val = mean(raw_sig);
    
    if abs(avg_val) > 100000
        fprintf('FAILED [X]\n');
        fprintf('   STATUS: RAILED (Avg: %.0f uV)\n', avg_val);
        fprintf('   FIX: Check Reference (SRB) ear clip. Is it wet?\n');
        return;
    elseif std(raw_sig) < 1
        fprintf('FAILED [X]\n');
        fprintf('   STATUS: FLATLINE (No signal variations)\n');
        fprintf('   FIX: Check if board is actually streaming.\n');
        return;
    end
    
    % If we get here, the signal is electrically valid
    fprintf('SUCCESS [OK]\n');
    fprintf('   Avg Offset: %.0f uV (Normal)\n', avg_val);
    fprintf('   System is READY for recording.\n');
    
    status = true;
end