function fit = fitTrend(xValues, yValues, model)
if nargin < 3 || isempty(model)
    model = 'power';
end

fit = struct('model', model, 'params', [], 'rsquare', NaN, ...
    'x', [], 'y', [], 'fitted', [], 'valid', false, 'equation', '');

x = double(xValues(:));
y = double(yValues(:));

if numel(x) ~= numel(y) || numel(x) < 2
    return;
end

valid = isfinite(x) & isfinite(y);
x = x(valid);
y = y(valid);
if numel(x) < 2
    return;
end

[xs, order] = sort(x);
ys = y(order);

switch lower(model)
    case 'linear'
        p = polyfit(xs, ys, 1);
        fitted = polyval(p, xs);
        fit.params = p;
        fit.equation = sprintf('y = %.5g x + %.5g', p(1), p(2));

    case 'quadratic'
        if numel(xs) < 3
            return;
        end
        p = polyfit(xs, ys, 2);
        fitted = polyval(p, xs);
        fit.params = p;
        fit.equation = sprintf('y = %.5g x^2 + %.5g x + %.5g', p(1), p(2), p(3));

    otherwise
        if any(xs <= 0)
            p = polyfit(xs, ys, 1);
            fitted = polyval(p, xs);
            fit.params = p;
            fit.model = 'linear';
            fit.equation = sprintf('y = %.5g x + %.5g', p(1), p(2));
        else
            p = polyfit(log(xs), log(ys), 1);
            fitted = exp(polyval(p, log(xs)));
            fit.params = p;
            fit.equation = sprintf('y = %.5g x^{%.4g}', exp(p(2)), p(1));
        end
end

residual = sum((ys - fitted) .^ 2);
total = sum((ys - mean(ys)) .^ 2);
if total > 0
    fit.rsquare = 1 - residual / total;
end

fit.x = xs;
fit.y = ys;
fit.fitted = fitted;
fit.valid = true;
end
