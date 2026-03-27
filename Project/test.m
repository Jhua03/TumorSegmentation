% devFramework.m
% Modular script for developing and testing your tumor segmentation pipeline

clc; clear all; close all; 
% Get all input images named like 'Test_Image_#.png'
imageFiles = dir('Test_Image_*.png');
numImages = length(imageFiles);

% Set up figure with 6 columns:
% 1) Original, 2) Preprocessed, 3) Final Mask (Otsu-based),
% 4) Ideal Mask, 5) Overlay (Otsu-based vs. Ideal), 6) Edge-based Mask
figure('Name', 'Tumor Segmentation');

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

    % ---------------- Load Ideal (Reference) Mask ----------------
    if isfile(idealName)
        idealMask = imread(idealName);
    else
        idealMask = zeros(size(finalMask));
        warning('Ideal mask not found: %s', idealName);
    end
    [finalMask,idealMask] = Project_function(img,idealMask);
        % ---------------- Ensure Binary (Logical) Masks ----------------
    finalMask = logical(finalMask);
    idealMask = logical(idealMask);
    score = jaccard(finalMask, idealMask);
   
    
    %% Subroutine: imshowmypair
    % Function to overlay ground truth and predicted segmentation



    % ---------------- Display Results in 6 Columns ----------------
    subplot(numImages, 4, 4*(i-1)+1);
    imshow(img); title(['Original: ' inputName], 'Interpreter', 'none');

    subplot(numImages, 4, 4*(i-1)+2);
    imshow(finalMask); title('Final Mask');

    subplot(numImages, 4, 4*(i-1)+3);
    imshow(idealMask); title('Ideal Mask');

    subplot(numImages, 4, 4*(i-1)+4);
    imshowmypair(finalMask, idealMask), title(['Comparison: ', num2str(score*100),'%']);

end

sgtitle('Tumor Segmentation');
%% Subroutine: imshowmypair
function imshowmypair(binary_mask, GTmask)
    overlay = cat(3, GTmask, binary_mask, zeros(size(GTmask))); % Green = GT, Red = Prediction
    imshow(overlay);
    title('Overlay of Ground Truth and Prediction');
end          