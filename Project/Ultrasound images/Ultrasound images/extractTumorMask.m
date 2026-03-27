function mask = extractTumorMask(img)
    % Example: simple grayscale + thresholding pipeline

    % Convert to grayscale if necessary
    if size(img, 3) == 3
        img = rgb2gray(img);
    end

    % Gaussian smoothing
    imgFiltered = imgaussfilt(img, 1);

    % Otsu's Thresholding
    level = graythresh(imgFiltered);
    mask = imbinarize(imgFiltered, level);

    % Morphological cleaning
    mask = imopen(mask, strel('disk', 2));
    mask = imclose(mask, strel('disk', 4));
    mask = imfill(mask, 'holes');
end
