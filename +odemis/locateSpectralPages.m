function pages = locateSpectralPages(imageTypes)
pages = struct();
pages.preview = 0;
pages.survey = 0;
pages.concurrent = 0;
pages.extraMaps = [];
pages.spectrumStart = 0;
pages.spectrumCount = 0;
pages.confident = false;
pages.isAngleResolved = false;

if isempty(imageTypes)
    return;
end

lowered = lower(imageTypes);

nonSpectralNames = {'composited image', 'secondary electrons survey', ...
    'secondary electrons concurrent', 'cl intensity', 'panchromatic', ...
    'cl image', 'survey', 'concurrent'};

anglePages = find(contains(lowered, 'angle-resolved') | contains(lowered, 'angle resolved'));

for k = 1:numel(lowered)
    name = lowered{k};
    if pages.preview == 0 && contains(name, 'composited image')
        pages.preview = k;
    end
    if pages.survey == 0 && contains(name, 'secondary electrons survey')
        pages.survey = k;
    end
    if pages.concurrent == 0 && contains(name, 'secondary electrons concurrent')
        pages.concurrent = k;
    end
end

if ~isempty(anglePages)
    spectrumPages = anglePages;
    pages.confident = true;
    pages.isAngleResolved = true;
else
    spectrumPages = find(contains(lowered, 'spectrum with spectrometer'));
    if isempty(spectrumPages)
        spectrumPages = find(contains(lowered, 'spectrum') | contains(lowered, 'spectral'));
    end
    pages.isAngleResolved = false;
end

if ~isempty(spectrumPages)
    pages.confident = true;
else
    reserved = [pages.preview, pages.survey, pages.concurrent];
    candidate = setdiff(1:numel(lowered), reserved);
    candidate = localDropNonSpectral(candidate, lowered, nonSpectralNames);
    if ~isempty(candidate)
        spectrumPages = candidate;
    end
end

if ~isempty(spectrumPages)
    spectrumPages = sort(spectrumPages(:))';
    pages.spectrumStart = spectrumPages(1);
    pages.spectrumCount = numel(spectrumPages);
end

reserved = [pages.preview, pages.survey, pages.concurrent];
pages.extraMaps = setdiff(1:numel(lowered), [reserved, spectrumPages]);
end

function keep = localDropNonSpectral(candidate, lowered, nonSpectralNames)
keep = [];
for k = 1:numel(candidate)
    name = lowered{candidate(k)};
    isNonSpectral = false;
    for m = 1:numel(nonSpectralNames)
        if strcmp(strtrim(name), nonSpectralNames{m})
            isNonSpectral = true;
            break;
        end
    end
    if ~isNonSpectral
        keep(end + 1) = candidate(k);
    end
end
end
