% devPreview.m
% For input files named like Test_Image_1.png
% and ideal masks named like mask_1.png
clc; clear all; close all

% Get all PNG files starting with 'Test_Image_'
imageFiles = dir('Test_Image_*.png');
numImages = length(imageFiles);

% Create display window
figure('Name', 'Tumor Segmentation: Original | Your Mask | Ideal Mask');

for i = 1:numImages
    % ---- Load Original Image ----
    inputName = imageFiles(i).name;
    img = imread(inputName);

    % ---- Run Your Segmentation ----
    binaryMask = extractTumorMask(img);  % <- Your segmentation logic

    % ---- Extract index from filename ----
    % e.g., from 'Test_Image_9.png' extract '9'
    tokens = regexp(inputName, 'Test_Image_(\d+)\.png', 'tokens');
    indexStr = tokens{1}{1};  % Extract the matched index as a string
    idealName = ['mask_' indexStr '.png'];

    % ---- Load Ideal Mask ----
    if isfile(idealName)
        idealMask = imread(idealName);
    else
        idealMask = zeros(size(binaryMask));
        warning('Ideal mask not found for: %s', idealName);
    end

    % ---- Display All Three Images ----
    subplot(numImages, 3, 3*(i-1)+1);
    imshow(img); title(['Original: ' inputName], 'Interpreter', 'none');

    subplot(numImages, 3, 3*(i-1)+2);
    imshow(binaryMask); title('Your Result');

    subplot(numImages, 3, 3*(i-1)+3);
    imshow(idealMask); title(['Ideal: ' idealName], 'Interpreter', 'none');
end

sgtitle('Original Image vs Your Segmentation vs Ideal Result');
