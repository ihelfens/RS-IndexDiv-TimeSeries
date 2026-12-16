function out = fill_and_smooth(map, forest, radiusPx, smooth)
%FILL_AND_SMOOTH Fill, smooth, and mask the map of one composite.
%   Pixels without a value (0 or NaN) are filled with the nearest calculated
%   value. If SMOOTH is true, the map is smoothed with fspecial('disk', RADIUSPX).
%   OUT is restricted to the logical mask FOREST and returned as single.

missing = isnan(map) | map == 0;
[r, c] = find(~missing);
F = scatteredInterpolant(c, r, map(~missing), 'nearest');
[rq, cq] = find(missing);
map(missing) = F(cq, rq);

if smooth
    map = imfilter(map, fspecial('disk', radiusPx), 'replicate');
end

map(~forest) = NaN;
out = single(map);
end
