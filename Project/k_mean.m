clc; clear; close all;

% Read the MRI image
img = imread('Test_Image_3.png'); % Update filename if needed

% Convert to grayscale if image is RGB
if size(img, 3) == 3
    gray_img = rgb2gray(img);
else
    gray_img = img;
end

% Enhance contrast for better segmentation
enhanced_img = adapthisteq(gray_img);

% Apply median filter to reduce noise
filtered_img = medfilt2(enhanced_img, [5 5]);

% Reshape image into a 2D feature vector
pixels = double(filtered_img(:));

% Apply K-means clustering
K = 3; % Choose 3 clusters (background, brain tissue, tumor)
[idx, centers] = kmeans(pixels, K, 'Replicates', 5);

% Reshape idx to image dimensions
segmented_img = reshape(idx, size(filtered_img));

% Identify tumor cluster (assuming tumor is the darkest region)
[~, tumor_cluster] = min(centers);
tumor_mask = segmented_img == tumor_cluster;

% Remove small objects
tumor_mask = bwareaopen(tumor_mask, 50);

% **Keep Only the Largest Connected Component**
CC = bwconncomp(tumor_mask);
numPixels = cellfun(@numel, CC.PixelIdxList);
[~, largest_idx] = max(numPixels); % Find largest region
tumor_mask_filtered = false(size(tumor_mask));
tumor_mask_filtered(CC.PixelIdxList{largest_idx}) = true; % Keep only largest

% Fill holes and refine mask
tumor_mask_filtered = imfill(tumor_mask_filtered, 'holes');
se = strel('disk', 3);
tumor_mask_filtered = imopen(tumor_mask_filtered, se);

% Display results
figure;
subplot(1, 3, 1); imshow(gray_img); title('Original MRI Image');
subplot(1, 3, 2); imshow(segmented_img, []); title('K-Means Segmentation');
subplot(1, 3, 3); imshow(tumor_mask_filtered); title('Final Tumor Mask');

% Overlay tumor contour on the original image
figure; imshow(gray_img); hold on;
[B, L] = bwboundaries(tumor_mask_filtered, 'noholes');
for k = 1:length(B)
    boundary = B{k};
    plot(boundary(:,2), boundary(:,1), 'r', 'LineWidth', 2);
end
title('Tumor Contour Overlay');

% Save the final tumor mask
imwrite(tumor_mask_filtered, 'Filtered_Tumor_Mask.png');
