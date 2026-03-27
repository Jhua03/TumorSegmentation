function mask = segmentTumor(img)

    % --- Step 1: Otsu's Thresholding ---
    numPixels = numel(img);
    histogramVals = imhist(img);
    normalizedHist = histogramVals / numPixels;

    cumulativeSum = cumsum(normalizedHist);
    cumulativeMean = cumsum((0:255)'.*normalizedHist);
    globalMean = sum((0:255)'.*normalizedHist);

    betweenClassVariance = ((globalMean * cumulativeSum - cumulativeMean) .^ 2) ...
                           ./ (cumulativeSum .* (1 - cumulativeSum));
    betweenClassVariance(cumulativeSum == 0 | cumulativeSum == 1) = 0;

    [~, threshold] = max(betweenClassVariance);

    % --- Step 2: Thresholding ---
    mask = img < threshold;

end