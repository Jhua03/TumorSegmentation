clc; clear; close all;

% Load the ultrasound image
ultrasound_img = imread('Test_image_1.png'); % Change filename accordingly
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
filtered_img = imgaussfilt(ultrasound_img, 2.4); % Smoothing to reduce noise

%% Apply Fuzzy C-Means (FCM) Clustering
num_clusters = 3; % Number of clusters
data = double(filtered_img(:)); % Convert image to 1D array for clustering
[centers, U] = fcm(data, num_clusters); % FCM clustering

% Assign each pixel to the cluster with the highest membership
[~, cluster_labels] = max(U);

% Reshape to the original image size
clustered_img = reshape(cluster_labels, size(filtered_img));

% Select the tumor cluster (usually the brightest one)
[~, tumor_cluster] = max(centers);
binary_mask = clustered_img == tumor_cluster;

%% Post-processing to refine the segmented region
binary_mask = imfill(binary_mask, 'holes'); % Fill holes
binary_mask = bwareafilt(binary_mask, [50, inf]); % Remove small objects
binary_mask = imdilate(binary_mask, strel('disk', 3)); % Morphological dilation

% Ensure binary_mask is logical
binary_mask = logical(binary_mask);

%% Compute Jaccard Index
GTmask = logical(GTmask);
score = jaccard(binary_mask, GTmask);
disp(['Jaccard Index: ', num2str(score)]);

% Display overlay of segmented mask and ground truth
imshowmypair(binary_mask, GTmask);

% Display results
figure;
subplot(2,3,1), imshow(original_img), title('Original Image');
subplot(2,3,2), imshow(filtered_img), title('Filtered Image');
subplot(2,3,3), imshow(clustered_img, []), title('FCM Clustered Image');
subplot(2,3,4), imshow(binary_mask), title('Segmented Tumor');

%% Subroutine: imshowmypair
function imshowmypair(binary_mask, GTmask)
    overlay = cat(3, GTmask, binary_mask, zeros(size(GTmask))); % Green = GT, Red = Prediction
    figure, imshow(overlay);
    title('Overlay of Ground Truth and Prediction');
end
