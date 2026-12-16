function A = read_bands(file, bands, forest)
%READ_BANDS Read bands of a TSI file as index values, NaN outside FOREST.
%   FORCE stores the index multiplied by 10000, with -9999 as no data.

A = readgeoraster(file, 'Bands', bands(:)', 'OutputType', 'single');
A(A <= -9999) = NaN;

mask = single(forest);
mask(~forest) = NaN;
A = A ./ 10000 .* mask;

end