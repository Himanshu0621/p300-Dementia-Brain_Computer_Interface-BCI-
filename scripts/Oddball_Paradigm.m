%% Point MATLAB to your downloaded LSL folder
addpath(genpath('liblsl-Matlab')); 

try
    lib = lsl_loadlib();
    disp('-> LSL Library loaded successfully.');
catch
    error('FAILED: Cannot find liblsl-Matlab. Ensure the folder is in your current directory.');
end

disp('-> Searching for Unicorn EEG stream (ensure Connector App is on "START")...');
% Look for stream of type 'EEG' for 5 seconds
result = lsl_resolve_byprop(lib, 'type', 'EEG', 1, 5); 

if isempty(result)
    % Fallback: Search for anything named 'Unicorn'
    result = lsl_resolve_byprop(lib, 'name', 'Unicorn', 1, 2);
end

if isempty(result)
    error('FAILED: No stream found. Check Unicorn LSL Connector settings.');
end

inlet = lsl_inlet(result{1});
disp('-> SUCCESS: Connected to Unicorn EEG stream!');

fig = figure('Color','k','MenuBar','none','Name','P300 Task',...
    'Units','normalized','Position',[0 0 1 1]);

hText = text(0.5,0.5,'+','FontSize',220,'Color','w',...
    'HorizontalAlignment','center','FontName','Arial');
axis off;

% Fixation cross
%set(hText,'String','+','Color','w');
%drawnow;

fprintf('Starting in 5 seconds...\n');
pause(5);

% 2. Variables
current_trial = 1;
num_trials = 100;
target_ratio = 0.1;
fs = 250;
epoch_size = 2 * 250;

isTarget_full  = rand(100,1)<target_ratio;
%isTarget       = isTarget_full(current_trial);
if current_trial <= num_trials
    isTarget = isTarget_full(current_trial);
end

LAST_TARGET    = -1;

event_markers = []; % visual stim feedback
raw_eeg = []; % continous eeg data
epoch = [];

[~, ~] = inlet.pull_chunk();


t0 = datenum(now); %datetime('now','TimeZone','local','Format','HH:mm:ss.SSS');
% ... [Keep your setup code the same until the while loop] ...

while current_trial <= num_trials
    % --- 1. STIMULUS ONSET & TIMING ---
    if isempty(epoch)
        if isTarget
            set(hText,'String','O','Color','r');
            current_marker = 1;
        else
            set(hText,'String','X','Color',[0.3 0.3 0.3]);
            current_marker = 0;
        end
        
        % MEASURE FLIP LATENCY
        t_flip = tic; 
        drawnow; 
        flip_latency = toc(t_flip); % Exactly how long the 'flip' took
        
        % ACADEMIC MARKER: Use LSL clock for the actual event
        marker_time_lsl = lsl_local_clock(lib);
        
        fprintf('Trial %d: Marker %d, Flip Latency: %.4f ms\n', ...
            current_trial, current_marker, flip_latency*1000);
    end

    % --- 2. OFF-STIMULUS (Return to Fixation) ---
    % 100ms flash duration
    if size(epoch,1) == floor(fs * 0.1)
        set(hText,'String','+','Color','w');
        drawnow;
    end

    % --- 3. DATA COLLECTION ---
    [sample, ~] = inlet.pull_sample();
    epoch = [epoch; sample];

    % --- 4. END OF TRIAL LOGIC ---
    if size(epoch,1) >= epoch_size
        % Save trial data
        raw_eeg = cat(3, raw_eeg, epoch);
        
        % SAVE MARKER WITH LSL TIMESTAMP (Crucial for publication)
        event_markers = [event_markers; marker_time_lsl, current_marker, flip_latency];
        
        % Prepare for next trial
        epoch = [];
        current_trial = current_trial + 1;
        
        % FIX: Only access index if it exists
        if current_trial <= num_trials
            isTarget = isTarget_full(current_trial);
        end
    end
end

% ... [Keep your cleanup and save code the same] ...
t_epoch = linspace(0,epoch_size/250,epoch_size);

%% 6. CLEANUP
close(fig);

save('Professional_P300_Data.mat','raw_eeg','event_markers','fs','t_epoch', 't0', 'isTarget_full');

disp('=====================================================');
disp(' DATA SAVED AS: Professional_P300_Data.mat');
disp([' Total Trials: ', num2str(num_trials)]);
disp([' EEG Samples: ', num2str(size(raw_eeg,1))]);
disp('=====================================================');
