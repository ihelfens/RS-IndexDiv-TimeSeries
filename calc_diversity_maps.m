%CALC_DIVERSITY_MAPS Maps of the index-based diversity metrics.
%   Normalize indices to 0 to 1 with their 0.1 and 99.9 percentiles across 
%   all forested pixels and composites, calculate richness, divergence, 
%   and the neighborhood mean of each normalized index for every forested 
%   pixel, fill pixels without a value, smooth richness and divergence, 
%   and restrict the maps to the forest mask.
%   Save one file per composite to results/. Existing files are skipped.

%% Settings (paths relative to the repository folder, parameters used in the article)
addpath('functions');
tsiFiles = fullfile('data', 'force_tsi', "2017-2021_001-365_HL_TSA_SEN2L_" + ["CCI" "CRE" "NDM"] + "_TSI.tif");  % CCI, CIre, NDMI
maskFile = fullfile('data', 'forest_mask.tif');
compFile = fullfile('data', 'composites.csv');
outDir = 'results';
percentiles = [0.1 99.9]; % normalization
radiusPx = 6; % calculation neighborhood, 60 m at 10 m pixels
minPoints = 28; % minimum number of unique points

if ~isfolder(outDir), mkdir(outDir), end
comp = readtable(compFile, 'TextType', 'string', 'DatetimeType', 'text');
comp = comp(comp.used == 1, :);
forest = readgeoraster(maskFile) == 1;

%% Normalization percentiles across all forested pixels and composites
low = zeros(3, 1, 'single');
high = zeros(3, 1, 'single');
for j = 1:3
    A = read_bands(tsiFiles(j), comp.tsi_band, forest);
    low(j) = prctile(A(~isnan(A)), percentiles(1));
    high(j) = prctile(A(~isnan(A)), percentiles(2));
end

clear A

%% Diversity maps per composite (replace for by parfor to run in parallel)
for k = 1:height(comp)
    outFile = fullfile(outDir, "metrics_" + comp.date(k) + ".mat");
    if isfile(outFile), continue, end

    idx = zeros([size(forest), 3]);
    for j = 1:3
        a = read_bands(tsiFiles(j), comp.tsi_band(k), forest);
        idx(:, :, j) = rescale(a, 0, 1, 'InputMin', low(j), 'InputMax', high(j));
    end
    [richness, divergence, idxMean] = calc_diversity_metrics(idx, radiusPx, minPoints);

    out.richness = fill_and_smooth(richness, forest, radiusPx, true);
    out.divergence = fill_and_smooth(divergence, forest, radiusPx, true);
    names = {'cci_mean', 'cire_mean', 'ndmi_mean'};
    for j = 1:3
        out.(names{j}) = fill_and_smooth(idxMean(:, :, j), forest, radiusPx, false);
    end
    save(outFile, '-struct', 'out');
    fprintf('%s done\n', comp.date(k));
end