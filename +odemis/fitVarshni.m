function fit = fitVarshni(temperatures, values)
fit = struct('e0', NaN, 'alpha', NaN, 'beta', NaN, 'rsquare', NaN, ...
    'x', [], 'y', [], 'fitted', [], 'valid', false);

x = double(temperatures(:));
y = double(values(:));

if numel(x) ~= numel(y) || numel(x) < 4
    return;
end

valid = isfinite(x) & isfinite(y);
x = x(valid);
y = y(valid);
if numel(x) < 4
    return;
end

xMax = max(x);
yMax = max(y);
yMin = min(y);

e0Guess = yMin + (yMax - yMin) * 0.9;
alphaGuess = max((yMax - yMin), 1e-6) / max(xMax, 1) * 2;
betaGuess = max(xMax * 0.5, 1);

params0 = [e0Guess, alphaGuess, betaGuess];

objective = @(p) sum((y - localModel(p, x)) .^ 2);

options = optimset('Display', 'off', 'MaxFunEvals', 4000, 'MaxIter', 2000, ...
    'TolFun', 1e-12, 'TolX', 1e-12);

try
    params = fminsearch(objective, params0, options);
catch
    return;
end

if any(~isfinite(params)) || params(3) <= 0
    return;
end

predicted = localModel(params, x);
residual = sum((y - predicted) .^ 2);
total = sum((y - mean(y)) .^ 2);
if total > 0
    fit.rsquare = 1 - residual / total;
end

fit.e0 = params(1);
fit.alpha = params(2);
fit.beta = params(3);
fit.x = x;
fit.y = y;
fit.fitted = predicted;
fit.valid = true;
end

function out = localModel(p, x)
e0 = p(1);
alpha = p(2);
beta = max(p(3), 1e-6);
out = e0 - alpha * x .^ 2 ./ (x + beta);
end
