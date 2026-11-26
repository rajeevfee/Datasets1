%% ============================================================
%  FFT Plot — All Fault Types, Both Channels
%  Uses FFT_yang(x, Fs) function
% ============================================================

clear; clc;

%% ─── CONFIG (same as loader) ─────────────────────────────────
DATA_ROOT = fullfile("D:\Rajeev\XJTUGearbox-and-XJTUSuprgear-datasets-20250902T224608Z-1-001", ...
                     "XJTUGearbox-and-XJTUSuprgear-datasets", "XJTU_Gearbox");

FAULT_TYPES  = [
    "1ndBearing_Normal"
    "1ndBearing_ball"
    "1ndBearing_inner"
    "1ndBearing_mix(inner+outer+ball)"
    "1ndBearing_outer"
];

FAULT_LABELS = containers.Map( ...
    cellstr(FAULT_TYPES), ...
    {"Normal", "Ball", "InnerRace", "Compound", "OuterRace"} );

CHANNEL_FILES = ["Data_Chan1.txt", "Data_Chan2.txt"];

FS          = 20480;
SKIP_HEADER = 14;
DOWNSAMPLE  = 10;          % effective Fs = 2048 Hz
MAX_SAMPLES = 200000;

fs_eff = FS / DOWNSAMPLE;

%% ─── PLOT COLORS ─────────────────────────────────────────────
colors = [
    0.00  0.45  0.74;   % Normal    — blue
    0.47  0.67  0.19;   % Ball      — green
    0.93  0.69  0.13;   % InnerRace — orange
    0.49  0.18  0.56;   % Compound  — purple
    0.85  0.33  0.10;   % OuterRace — red
];

n_faults   = numel(FAULT_TYPES);
n_channels = numel(CHANNEL_FILES);

%% ─── FIGURE: n_faults rows × n_channels columns ─────────────
figure('Name', 'FFT — All Fault Types', ...
       'Color', 'w', ...
       'Units', 'normalized', ...
       'Position', [0.02 0.02 0.96 0.94]);

for i = 1:n_faults

    fault      = FAULT_TYPES(i);
    label_name = FAULT_LABELS(char(fault));
    folder     = fullfile(DATA_ROOT, fault);

    for ch = 1:n_channels

        file = fullfile(folder, CHANNEL_FILES(ch));

        %% ── Read ─────────────────────────────────────────────
        if ~isfile(file)
            warning("Missing: %s", file);
            continue;
        end

        raw = readmatrix(file, ...
            'FileType',       'text', ...
            'NumHeaderLines', SKIP_HEADER);
        raw = raw(:);
        raw(isnan(raw)) = [];

        if DOWNSAMPLE > 1
            raw = raw(1:DOWNSAMPLE:end);
        end
        if numel(raw) > MAX_SAMPLES
            raw = raw(1:MAX_SAMPLES);
        end

        %% ── Subplot position ─────────────────────────────────
        sp_idx = (i - 1) * n_channels + ch;
        ax = subplot(n_faults, n_channels, sp_idx);

        %% ── Call FFT_yang but override color ─────────────────
        FFT_yang(raw, fs_eff);
        ax.Children(end).Color = colors(i, :);   % recolor the line

        %% ── Labels & Title ───────────────────────────────────
        title(sprintf('%s — Ch%d', label_name, ch), ...
              'FontName', 'Times New Roman', ...
              'FontWeight', 'bold', ...
              'FontSize', 10);

        xlim([0, fs_eff/2]);   % 0 → Nyquist
        grid on;
        ax.GridAlpha    = 0.15;
        ax.FontName     = 'Times New Roman';
        ax.FontSize     = 9;

        %% ── Remove x-label on all but bottom row ─────────────
        if i < n_faults
            xlabel('');
        end
        %% ── Remove y-label on all but left column ─────────────
        if ch > 1
            ylabel('');
        end
    end
end

%% ─── Super-title ─────────────────────────────────────────────
sgtitle('FFT Magnitude Spectrum — All Fault Types (Both Channels)', ...
        'FontName',   'Times New Roman', ...
        'FontWeight', 'bold', ...
        'FontSize',   13);