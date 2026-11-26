%% ============================================================
%  XJTU Bearing Dataset Loader — Simple & Clean
%  Data starts at line 15 | FS = 20480 Hz (read from header)
% ============================================================

clear; clc;

%% ─── CONFIG ─────────────────────────────────────────────────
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

SKIP_HEADER = 14;       % lines 1–14 are metadata; data starts line 15
DOWNSAMPLE  = 10;       % set 1 for full 20480 Hz resolution
MAX_SAMPLES = 200000;   % cap per channel (~9.77 s at 2048 Hz effective)

%% ─── SHARED TIME VECTOR ─────────────────────────────────────
%  FS is stored in header line 6, col 1 — but we already know it's 20480
FS     = 20480;
fs_eff = FS / DOWNSAMPLE;
dt     = seconds(1 / fs_eff);
t_vec  = (0 : MAX_SAMPLES-1)' * dt;    % common axis for all signals

%% ─── LOAD ───────────────────────────────────────────────────
allTT        = {};
signal_count = 0;

fprintf("Loading XJTU Gearbox Bearing Dataset\n");
fprintf("Effective Fs : %.0f Hz  |  Samples/ch : %d\n\n", fs_eff, MAX_SAMPLES);

for i = 1:numel(FAULT_TYPES)

    fault      = FAULT_TYPES(i);
    label_name = FAULT_LABELS(char(fault));
    folder     = fullfile(DATA_ROOT, fault);

    if ~isfolder(folder)
        warning("Folder not found: %s — skipping.", fault);
        continue;
    end

    for ch = 1:numel(CHANNEL_FILES)

        file = fullfile(folder, CHANNEL_FILES(ch));

        if ~isfile(file)
            warning("File not found: %s — skipping.", CHANNEL_FILES(ch));
            continue;
        end

        %% ── Read raw data ────────────────────────────────────
        raw = readmatrix(file, ...
            'FileType',       'text', ...
            'NumHeaderLines', SKIP_HEADER);   % skip 14 metadata lines

        raw = raw(:);            % ensure column vector
        raw(isnan(raw)) = [];    % remove any NaN rows

        %% ── Downsample ───────────────────────────────────────
        if DOWNSAMPLE > 1
            raw = raw(1:DOWNSAMPLE:end);
        end

        %% ── Pad / trim to MAX_SAMPLES ────────────────────────
        if numel(raw) >= MAX_SAMPLES
            raw = raw(1:MAX_SAMPLES);
        else
            raw(end+1:MAX_SAMPLES) = 0;      % zero-pad short files
        end

        %% ── Build timetable ──────────────────────────────────
        sig_name = matlab.lang.makeValidName(sprintf("%s_Ch%d", label_name, ch));
        tt       = timetable(t_vec, raw);
        tt.Properties.VariableNames{1} = char(sig_name);

        allTT{end+1} = tt;   %#ok<AGROW>
        signal_count = signal_count + 1;

        fprintf("  %-22s  %d samples\n", sig_name, numel(raw));
    end
end

%% ─── MERGE ───────────────────────────────────────────────────
if signal_count == 0
    error("No signals loaded — check DATA_ROOT path.");
end

fprintf("\nMerging %d signals into one timetable...\n", signal_count);
TT = allTT{1};
for k = 2:numel(allTT)
    TT = synchronize(TT, allTT{k}, 'intersection');
end

fprintf("Final timetable: %d rows x %d columns\n\n", height(TT), width(TT));

%% ─── QUICK FEATURE CHECK ─────────────────────────────────────
fprintf("%-22s  %8s  %10s  %8s\n", "Signal", "RMS", "Kurtosis", "Peak");
fprintf("%s\n", repmat('-', 1, 52));

for i = 1:width(TT)
    x = double(TT.(i));
    x(isnan(x)) = 0;
    fprintf("%-22s  %8.4f  %10.4f  %8.4f\n", ...
        TT.Properties.VariableNames{i}, rms(x), kurtosis(x), max(abs(x)));
end

%% ─── OPEN IN SIGNAL ANALYZER ─────────────────────────────────
signalAnalyzer(TT);
