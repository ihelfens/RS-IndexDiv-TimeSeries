function [richness, divergence, idxMean] = calc_diversity_metrics(idx, radiusPx, minPoints)
%CALC_DIVERSITY_METRICS Index-based richness and divergence in a moving window.
%   IDX is a rows x cols x 3 array of the normalized indices (CCI, CIre,
%   NDMI) with NaN outside the forest mask. For every forested pixel, the
%   calculation neighborhood is fspecial('disk', RADIUSPX) > 0 (137 pixels
%   for 60 m at 10 m). The metrics are calculated if it contains at least
%   MINPOINTS unique points.
%   RICHNESS volume of the alpha shape of the unique points
%   DIVERGENCE dG / (mean(abs(dG_i - dG)) + dG), with dG_i the distance of
%              point i to the center of gravity and dG the mean of dG_i
%   IDXMEAN mean of each normalized index in the neighborhood
%
%   Based on code by F.D. Schneider (2018), adapted by I. Helfenstein.

disk = fspecial('disk', radiusPx) > 0;
[nRows, nCols, ~] = size(idx);
richness = zeros(nRows, nCols);
divergence = zeros(nRows, nCols);
idxMean = zeros(nRows, nCols, 3);

for col = 1 + radiusPx : nCols - radiusPx
    for row = 1 + radiusPx : nRows - radiusPx
        if isnan(idx(row, col, 1)) % only forested pixels are centers
            continue
        end

        % Valid points of the calculation neighborhood in index space
        X = reshape(idx(row - radiusPx : row + radiusPx, col - radiusPx : col + radiusPx, :), [], 3);
        X = X(disk(:), :);
        X(any(isnan(X), 2), :) = [];
        U = unique(X, 'rows');
        S = size(U, 1);
        if S < minPoints
            continue
        end

        richness(row, col) = volume(alphaShape(U));
        g = mean(X, 1);
        dG = sqrt(sum((X - g) .^ 2, 2));
        divergence(row, col) = mean(dG) / (mean(abs(dG - mean(dG))) + mean(dG));
        idxMean(row, col, :) = g;
    end
end
end