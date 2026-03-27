clc; clear; close all;

% Load the ultrasound img
ultrasound_img = imread('Test_image_5.png'); % Change filename accordingly
GTmask = imread('mask_1.png');
original_img = ultrasound_img;

% Convert to grayscale if needed
if size(ultrasound_img, 3) == 3
    ultrasound_img = rgb2gray(ultrasound_img);
end
if size(GTmask, 3) == 3
    GTmask = rgb2gray(GTmask);
end

% Preprocessing
unfiltered_img = ultrasound_img;
filtered_img = imgaussfilt(ultrasound_img, 2); % Stronger smoothing to reduce noise

level = graythresh(filtered_img) * 0.7; % Adjust sensitivity
binary_mask2 = imbinarize(filtered_img, level);
binary_mask2 = edge(binary_mask2, 'canny');
binary_mask = edge(filtered_img, 'canny');
original_mask = edge(unfiltered_img, 'canny');
binary_mask = binary_mask | binary_mask2;

% Fill holes and filter by size
binary_mask = imfill(binary_mask, 'holes');
binary_mask = bwareafilt(binary_mask, [50, inf]);

% Apply morphological dilation
binary_mask = imdilate(binary_mask, strel('line', 3, 0));
binary_mask = imdilate(binary_mask, strel('line', 3, 90));

% XOR with original mask
% binary_mask = xor(binary_mask, original_mask) - original_mask;

% Ensure binary_mask is logical
binary_mask = logical(binary_mask);

%% Apply Approach 1: Eccentricity-Based Filtering
stats = regionprops(binary_mask, 'Area', 'Eccentricity', 'PixelIdxList');
min_area = 50;  % Minimum area size
max_eccentricity = 0.85; % Keep only round objects (lower values = rounder)

filtered_mask = false(size(binary_mask)); % Initialize empty mask

for k = 1:length(stats)
    if stats(k).Area >= min_area && stats(k).Eccentricity <= max_eccentricity
        filtered_mask(stats(k).PixelIdxList) = true;
    end
end

binary_mask = filtered_mask; % Update the mask

% Compute Jaccard Index
GTmask = logical(GTmask);
score = jaccard(binary_mask, GTmask);
disp(['Jaccard Index: ', num2str(score)]);

% Display overlay of segmented mask and ground truth
imshowmypair(binary_mask, GTmask);

% Display results
figure;
subplot(2,3,1), imshow(original_img), title('Original img');
subplot(2,3,2), imshow(filtered_img), title('Filtered img');
subplot(2,3,3), imshow(original_mask), title('Original Mask');
subplot(2,3,4), imshow(binary_mask2), title('Binary Mask 2');
subplot(2,3,5), imshow(binary_mask), title('Segmented Tumor');

%% Subroutine: imshowmypair
function imshowmypair(binary_mask, GTmask)
    overlay = cat(3, GTmask, binary_mask, zeros(size(GTmask))); % Green = GT, Red = Prediction
    figure, imshow(overlay);
    title('Overlay of Ground Truth and Prediction');
end
