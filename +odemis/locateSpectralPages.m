function pages = locateSpectralPages(imageTypes)
pages = struct();
pages.preview = 0;
pages.survey = 0;
pages.concurrent = 0;
pages.spectrumStart = 0;
pages.spectrumCount = 0;

if isempty(imageTypes)
    return;
end

lowered = lower(imageTypes);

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

spectrumPages = find(contains(lowered, 'spectrum with spectrometer'));
if isempty(spectrumPages)
    spectrumPages = find(contains(lowered, 'spectrum') | contains(lowered, 'spectral'));
end

if isempty(spectrumPages)
    candidate = setdiff(1:numel(lowered), ...
        [pages.preview, pages.survey, pages.concurrent]);
    if ~isempty(candidate)
        spectrumPages = candidate;
    end
end

if ~isempty(spectrumPages)
    spectrumPages = sort(spectrumPages(:))';
    pages.spectrumStart = spectrumPages(1);
    pages.spectrumCount = numel(spectrumPages);
end
end
