clc; clear; close all;

% Read the MRI image
img = imread('Test_Image_15.png'); % Update filename if needed

% Convert to grayscale if image is RGB
if size(img, 3) == 3
    gray_img = rgb2gray(img);
else
    gray_img = img;
end

% Apply adaptive histogram equalization to enhance contrast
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
[~, tumor_cluster] = min(centers); % Select the lowest intensity cluster
tumor_mask = segmented_img == tumor_cluster;

% Post-processing: Remove small noise regions
tumor_mask = bwareaopen(tumor_mask, 50); % Remove small objects

% Apply morphological operations
se = strel('disk', 3); % Structuring element
tumor_mask = imopen(tumor_mask, se); % Remove noise
tumor_mask = imfill(tumor_mask, 'holes'); % Fill enclosed regions

% Display results
figure;
subplot(1, 3, 1); imshow(gray_img); title('Original MRI Image');
subplot(1, 3, 2); imshow(segmented_img, []); title('K-Means Segmentation');
subplot(1, 3, 3); imshow(tumor_mask); title('Extracted Tumor Mask');

% Overlay tumor contour on the original image
figure; imshow(gray_img); hold on;
[B, L] = bwboundaries(tumor_mask, 'noholes');
for k = 1:length(B)
    boundary = B{k};
    plot(boundary(:,2), boundary(:,1), 'r', 'LineWidth', 2);
end
title('Tumor Contour Overlay');

% Save the tumor mask
imwrite(tumor_mask, 'Tumor_Mask.png');
