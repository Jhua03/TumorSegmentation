clc; clear; close all;

%% Load and Preprocess the Images
% Load the ultrasound image and ground truth mask
ultrasound_img = imread('Test_image_1.png'); % Change filename accordingly
GTmask = imread('mask_1.png'); % Change filename accordingly
original_img = ultrasound_img;

% Convert images to grayscale if needed
if size(ultrasound_img, 3) == 3
    ultrasound_img = rgb2gray(ultrasound_img);
end
if size(GTmask, 3) == 3
    GTmask = rgb2gray(GTmask);
end

%% Image Enhancement and Filtering
unfiltered_img = ultrasound_img;
enhanced_img = adapthisteq(ultrasound_img); % Contrast-limited adaptive histogram equalization
test_img = imadjust(original_img);
% test_img = imgaussfilt(test_img,1);
enhanced_img = imgaussfilt(enhanced_img, 2.5); % Apply Gaussian filtering
filtered_img = imgaussfilt(ultrasound_img, 2.5);

%% Edge Detection and Thresholding
level = graythresh(filtered_img); % Compute Otsu's threshold
threshold_mask = imbinarize(filtered_img, level * 0.61);
threshold_mask = edge(threshold_mask, 'canny');
binary_mask = edge(filtered_img, 'canny', level * 2);
enhanced_mask = imbinarize(enhanced_img, level);
enhanced_mask = edge(enhanced_mask, 'canny');
% original_mask = imbinarize(original_img, level*0.7);
% original_mask = edge(original_img, 'canny',level*1.2);
% test_mask = imbinarize(test_img, level*0.8);
test_mask = edge(test_img, 'canny',level*1.2);


% Combine detected edges
binary_mask = binary_mask | threshold_mask | enhanced_mask;
% test_mask = binary_mask;
%% Morphological Processing
% test_mask = bwmorph(test_mask,'bridge',Inf);
binary_mask = bwmorph(binary_mask, 'spur', Inf); % Remove spurious pixels
binary_mask = bwmorph(binary_mask, 'hbreak', Inf);
binary_mask = imfill(binary_mask, 'holes'); % Fill holes inside detected objects
binary_mask = imopen(binary_mask, strel('disk', 3)); % Morphological opening
binary_mask = custom_bwareafilt(binary_mask, 50); % Keep only objects above 50 pixels
binary_mask = logical(binary_mask);

%% Solidity-Based Filtering
stats = regionprops(binary_mask, 'Area', 'Solidity', 'PixelIdxList');
min_area = 50;  % Minimum area size
min_solidity = 0.85; % Minimum solidity (1 = perfect solid object)

% Initialize an empty mask for filtered regions
filtered_mask = false(size(binary_mask));
for k = 1:length(stats)
    if stats(k).Area >= min_area && stats(k).Solidity >= min_solidity
        filtered_mask(stats(k).PixelIdxList) = true;
    end
end
binary_mask = filtered_mask; % Update the mask

% Final Processing Steps
binary_mask = bwareafilt(binary_mask, 1); % Keep only the largest connected component
binary_mask = imdilate(binary_mask, strel('diamond', 2)); % Dilate the mask slightly
% Compute properties

center = regionprops(binary_mask, 'Centroid');

% Get centroid coordinates
centroid = center.Centroid;
test_mask = Filling(test_mask, round(centroid(2)), round(centroid(1)));
test_mask = binary_mask & test_mask;


%% Compute Jaccard Index (Intersection over Union)
GTmask = logical(GTmask);
score = jaccard(binary_mask, GTmask);
disp(['Jaccard Index: ', num2str(score)]);

%% Display Results
figure;
subplot(1,4,1), imshow(original_img), title('Original Image');
subplot(1,4,2), imshow(binary_mask), title('Segmented Tumor Mask');
hold on;
plot(centroid(1), centroid(2), 'r+', 'MarkerSize', 12, 'LineWidth', 2);
hold off;
subplot(1,4,3), imshowmypair(binary_mask, GTmask), title(['Comparison: Jaccard = ', num2str(score*100),'%']);
subplot(1,4,4),imshow(test_mask), title('test_mask');
%% Subroutine: imshowmypair
% Function to overlay ground truth and predicted segmentation
function imshowmypair(binary_mask, GTmask)
    overlay = cat(3, GTmask, binary_mask, zeros(size(GTmask))); % Green = GT, Red = Prediction
    imshow(overlay);
    title('Overlay of Ground Truth and Prediction');
end
