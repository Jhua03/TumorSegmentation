clc; 
clear; 
close all;

% Load the ultrasound image
ultrasound_img = imread('Test_image_1.png'); % Change filename accordingly
original_img = ultrasound_img;

% Convert to grayscale if needed
if size(ultrasound_img, 3) == 3
    ultrasound_img = rgb2gray(ultrasound_img);
end

% Preprocessing
ultrasound_img = imadjust(ultrasound_img);
unfiltered_img = ultrasound_img;
filtered_img = imgaussfilt(ultrasound_img, 2); % Stronger smoothing to reduce noise

% Adaptive thresholding using Otsu’s method
blockSize = 8; % Block size for local Otsu thresholding
[rows, cols] = size(filtered_img);
adaptive_thresh = zeros(rows, cols);

for i = 1:blockSize:rows
    for j = 1:blockSize:cols
        % Define block region
        rowEnd = min(i + blockSize - 1, rows);
        colEnd = min(j + blockSize - 1, cols);
        block = filtered_img(i:rowEnd, j:colEnd);

        % Compute Otsu's threshold for the block
        level = graythresh(block);
        threshold = level * 255; % Convert to 8-bit scale

        % Apply threshold
        adaptive_thresh(i:rowEnd, j:colEnd) = block > threshold;
    end
end

binary_mask = edge(adaptive_thresh, 'sobel');
original_mask = edge(imbinarize(unfiltered_img, graythresh(unfiltered_img) * 0.7), 'canny');

% Post-processing
binary_mask = imfill(binary_mask, 'holes');
binary_mask = bwareafilt(binary_mask, 1);
binary_mask = imdilate(binary_mask, strel('rectangle', [3, 3]));
binary_mask = xor(binary_mask, original_mask) - original_mask;
binary_mask = imclose(binary_mask, strel('diamond', 3));

% Display results
figure;
subplot(2,3,1), imshow(original_img), title('Original Image');
subplot(2,3,2), imshow(ultrasound_img), title('Filtered Image');
subplot(2,3,3), imshow(original_mask), title('Original Mask');
subplot(2,3,4), imshow(adaptive_thresh), title('Adaptive Otsu Threshold');
subplot(2,3,5), imshow(binary_mask), title('Final Segmentation');
