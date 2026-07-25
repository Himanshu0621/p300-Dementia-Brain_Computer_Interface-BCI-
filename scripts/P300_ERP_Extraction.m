%% ---------------------------------------------------------
% P300 EXTRACTION: MILLISECONDS & TARGET SPECIFICATION
%% ---------------------------------------------------------
clc; clear; close all;

%% 1. LOAD DATA
filename = 'Professional_P300_Data_03_H.mat';
if ~exist(filename, 'file')
    error('File "Professional_P300_Data_01_M.mat" not found.');
end
load(filename);

% Matrix Dimensions: [Samples x Channels x Trials]
[num_samples, num_chans, num_trials] = size(raw_eeg);
fs = 250; 

%% 2. SIGNAL PROCESSING (0.5 - 15 Hz)
[b, a] = butter(4, [0.5 15]/(fs/2), 'bandpass');
EEG_filt = zeros(size(raw_eeg));

for t = 1:num_trials
    % Filter 8 EEG channels trial-by-trial
    EEG_filt(:, 1:8, t) = filtfilt(b, a, double(raw_eeg(:, 1:8, t)));
end

%% 3. EPOCHING & SCALING TO MILLISECONDS
% Convert time vector from seconds to milliseconds (ms)
%t_vec_ms = ((0:num_samples-1)/fs) * 1000; 
pre_stim_ms = 200;                 % 0.2 sec before stimulus
pre_samples = round((pre_stim_ms/1000)*fs);

t_vec_ms = ((-pre_samples):(num_samples-pre_samples-1))/fs * 1000;

% Baseline: first 100ms
%baseline_idx = t_vec_ms <= 100;
baseline_idx = t_vec_ms >= -200 & t_vec_ms <= 0

target_epochs = [];
nontarget_epochs = [];

for t = 1:num_trials
    marker_id = event_markers(t, 2); 
    seg = EEG_filt(:,:,t);
    
    % Baseline Correction (Subtract mean of the first 100ms)
    seg = seg - mean(seg(baseline_idx, :), 1);
    
    if marker_id == 1  % TARGET (Oddball)
        target_epochs = cat(3, target_epochs, seg);
    else               % NON-TARGET (Standard)
        nontarget_epochs = cat(3, nontarget_epochs, seg);
    end
end



%% 4. TARGET VS NON-TARGET VISUALIZATION
erp_target = mean(target_epochs, 3);
erp_nontarget = mean(nontarget_epochs, 3);

% Specify Channel for P300 (Ch 1 to 8 Unicorn, typically best for P300)
chan = (1:8); 



figure('Color', 'w', 'Name', 'P300 ERP Analysis (ms)');
% Plot Non-Target (Standard) in Gray
plot(t_vec_ms, erp_nontarget(:, chan), 'Color', [0.7 0.7 0.7], 'LineWidth', 1.5); 
hold on;
% Plot Target (Oddball) in Red
plot(t_vec_ms, erp_target(:, chan), 'r', 'LineWidth', 2.5);

% Formatting
grid on;
xline(0, '--k', 'Stimulus', 'LabelVerticalAlignment', 'bottom');
title(['ERP Response at Channel ', num2str(chan), ' (Pz)']);
xlabel('Time (ms)');
ylabel('Amplitude (\muV)');
legend('NON-TARGET (Frequent Stimulus)', 'TARGET (Rare Oddball Stimulus)');

% Highlight the P300 Window (300-600ms)
patch([300 600 600 300], [min(ylim) min(ylim) max(ylim) max(ylim)], ...
      'y', 'FaceAlpha', 0.1, 'EdgeColor', 'none', 'HandleVisibility', 'off');
text(450, max(ylim)*0.9, 'P300 Window', 'HorizontalAlignment', 'center', 'FontWeight', 'bold');

set(gca, 'FontSize', 12);




