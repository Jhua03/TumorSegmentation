% devFramework.m
% Modular script for developing and testing your tumor segmentation pipeline

clc; clear all; close all; 
% Get all input images named like 'Test_Image_#.png'
imageFiles = dir('Test_Image_*.png');
numImages = length(imageFiles);

% Set up figure with 6 columns:
% 1) Original, 2) Preprocessed, 3) Final Mask (Otsu-based),
% 4) Ideal Mask, 5) Overlay (Otsu-based vs. Ideal), 6) Edge-based Mask
figure('Name', 'Tumor Segmentation: Otsu vs. Edge-based Approaches');

for i = 1:numImages
    % ---------------- Load Original Image ----------------
    inputName = imageFiles(i).name;
    img = imread(inputName);
    if size(img, 3) == 3
        img = rgb2gray(img);
    end

    % ---------------- Determine Ideal Mask Filename ----------------
    tokens = regexp(inputName, 'Test_Image_(\d+)\.png', 'tokens');
    indexStr = tokens{1}{1};
    idealName = ['mask_' indexStr '.png'];

    % ---------------- Preprocessing ----------------
    preprocessed = preprocessImage(img);
    rawMask = segmentTumor(preprocessed);
    finalMask = refineMask(rawMask);


    % --- Run Otsu-based segmentation ---
    rawMaskOtsu = segmentTumor(preprocessed);
    maskOtsu = refineMask(rawMaskOtsu);
    
    % --- Run Edge-based segmentation ---
    maskEdge = segmentTumorEdge(preprocessed);
    
    % --- Choose the mask with the larger tumor region ---
    areaOtsu = sum(maskOtsu(:));
    areaEdge = sum(maskEdge(:));
    
    if areaEdge > areaOtsu
        finalMask = maskEdge;
        methodUsed = 'Edge';
    else
        finalMask = maskOtsu;
        methodUsed = 'Otsu';
    end

    % ---------------- Load Ideal (Reference) Mask ----------------
    if isfile(idealName)
        idealMask = imread(idealName);
    else
        idealMask = zeros(size(finalMask));
        warning('Ideal mask not found: %s', idealName);
    end

    % ---------------- Ensure Binary (Logical) Masks ----------------
    finalMask = logical(finalMask);
    idealMask = logical(idealMask);

    % ---------------- Compute Similarity (Pixel-by-pixel Comparison) ----------------
    [rows, cols] = size(finalMask);
    matchingPixels = 0;
    totalPixels = rows * cols;
    for r = 1:rows
        for c = 1:cols
            if finalMask(r, c) == idealMask(r, c)
                matchingPixels = matchingPixels + 1;
            end
        end
    end
    similarity = (matchingPixels / totalPixels) * 100;
    fprintf('Image %s → Similarity (Otsu vs. Ideal): %.2f%%\n', inputName, similarity);

    % ---------------- Create Overlay (Color-coded Comparison of Otsu-based Mask and Ideal Mask) ----------------
    overlay = zeros([size(finalMask), 3], 'uint8');
    % Red for false positives (in finalMask but not in ideal)
    overlay(:,:,1) = uint8(finalMask & ~idealMask) * 255;
    % Green for true positives (match between finalMask and ideal)
    overlay(:,:,2) = uint8(finalMask & idealMask) * 255;
    % Blue for false negatives (in ideal but missing in finalMask)
    overlay(:,:,3) = uint8(~finalMask & idealMask) * 255;

    % ---------------- Display Results in 6 Columns ----------------
    subplot(numImages, 6, 6*(i-1)+1);
    imshow(img); title(['Original: ' inputName], 'Interpreter', 'none');

    subplot(numImages, 6, 6*(i-1)+2);
    imshow(preprocessed, []); title('Preprocessed');

    subplot(numImages, 6, 6*(i-1)+3);
    imshow(finalMask); title('Final Mask (Otsu)');

    subplot(numImages, 6, 6*(i-1)+4);
    imshow(idealMask); title('Ideal Mask');

    subplot(numImages, 6, 6*(i-1)+5);
    imshow(overlay); title('Overlay (Otsu vs. Ideal)');

    subplot(numImages, 6, 6*(i-1)+6);
    imshow(maskEdge); title('Edge-based Mask');
end

sgtitle('Tumor Segmentation: Otsu-based vs. Edge-based Approaches');
