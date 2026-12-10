function y = savitzkyGolay(signal, windowLength, polyOrder)
signal = double(signal(:));
y = signal;

n = numel(signal);
if n < 3
    return;
end

if nargin < 2 || isempty(windowLength)
    windowLength = 11;
end
if nargin < 3 || isempty(polyOrder)
    polyOrder = 3;
end

windowLength = round(windowLength);
if mod(windowLength, 2) == 0
    windowLength = windowLength + 1;
end
windowLength = min(windowLength, n - 1 + mod(n, 2));
if mod(windowLength, 2) == 0
    windowLength = windowLength - 1;
end
if windowLength < 3
    return;
end

polyOrder = max(1, min(round(polyOrder), windowLength - 1));
half = (windowLength - 1) / 2;

if n >= windowLength
    offsets = (-half:half)';
    design = zeros(windowLength, polyOrder + 1);
    for k = 0:polyOrder
        design(:, k + 1) = offsets .^ k;
    end
    pseudoInverse = pinv(design);
    smoothCoef = pseudoInverse(1, :);
    y = conv(signal, flipud(smoothCoef(:)), 'same');
    y(1:half) = signal(1:half);
    y(end - half + 1:end) = signal(end - half + 1:end);
else
    y = odemis.smoothSpectrum(signal, windowLength);
end
end
