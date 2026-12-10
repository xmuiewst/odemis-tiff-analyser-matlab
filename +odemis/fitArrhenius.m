function fit = fitArrhenius(temperatures, intensities)
fit = struct('i0', NaN, 'c', NaN, 'activationEnergy_eV', NaN, 'rsquare', NaN, ...
    'x', [], 'y', [], 'fitted', [], 'valid', false);

kB = 8.617333262e-5;

x = double(temperatures(:));
y = double(intensities(:));

if numel(x) ~= numel(y) || numel(x) < 4
    return;
end

valid = isfinite(x) & isfinite(y) & x > 0;
x = x(valid);
y = y(valid);
if numel(x) < 4
    return;
end

i0Guess = max(y);
eaGuess = 0.1;
params0 = [i0Guess, 1e4, eaGuess];

objective = @(p) sum((y - localModel(p, x, kB)) .^ 2);

options = optimset('Display', 'off', 'MaxFunEvals', 5000, 'MaxIter', 2500, ...
    'TolFun', 1e-12, 'TolX', 1e-12);

try
    params = fminsearch(objective, params0, options);
catch
    return;
end

if any(~isfinite(params))
    return;
end

predicted = localModel(params, x, kB);
residual = sum((y - predicted) .^ 2);
total = sum((y - mean(y)) .^ 2);
if total > 0
    fit.rsquare = 1 - residual / total;
end

fit.i0 = params(1);
fit.c = params(2);
fit.activationEnergy_eV = abs(params(3));
fit.x = x;
fit.y = y;
fit.fitted = predicted;
fit.valid = true;
end

function out = localModel(p, x, kB)
i0 = p(1);
c = max(p(2), 0);
ea = p(3);
out = i0 ./ (1 + c * exp(-ea ./ (kB * x)));
end
