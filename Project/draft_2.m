clc; clear; close all;

% Load the ultrasound img
ultrasound_img = imread('Test_image_18.png'); % Change filename accordingly
GTmask = imread('mask_3.png');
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
enhanced_img = adapthisteq(ultrasound_img);
enhanced_img = imgaussfilt(enhanced_img ,2.5);
filtered_img = imgaussfilt(ultrasound_img ,2.5);


level = graythresh(filtered_img) ; % Adjust sensitivity
threshold_mask = imbinarize(filtered_img, level* 0.62);
threshold_mask = edge(threshold_mask, 'canny');
binary_mask = edge(filtered_img, 'canny',level*2);
original_mask = edge(unfiltered_img, 'canny');
enhanced_mask= imbinarize(enhanced_img, level);
enhanced_mask = edge(enhanced_mask,'canny');
% enhanced_mask = imclose(enhanced_mask,strel('diamond',3));


binary_mask = binary_mask | threshold_mask |enhanced_mask;

mask = threshold_mask ;

% Fill holes and filter by size
binary_mask = bwmorph(binary_mask,'spur',Inf);


% original_mask = bwmorph(original_mask,'thicken',8);
% binary_mask = bwpropfilt(binary_mask, 'Solidity');
original_mask = bwmorph(original_mask,'bridge',Inf);
original_mask = imclearborder(original_mask);
original_mask= imdilate(original_mask, strel('disk', 2));
% original_mask = bwmorph(original_mask,'bothat');
binary_mask = imclearborder(binary_mask);

binary_mask = imfill(binary_mask, 'holes');
test = binary_mask;


binary_mask = imopen(binary_mask,strel('disk',3));
binary_mask = bwareafilt(binary_mask, [50, inf]);




% Apply morphological dilation
% binary_mask = imdilate(binary_mask, strel('line', 3, 0));
% binary_mask = imdilate(binary_mask, strel('line', 3, 90));

% binary_mask = (binary_mask|original_mask) &~ original_mask;
% Ensure binary_mask is logical
binary_mask = logical(binary_mask);

%% Apply Approach 1: Eccentricity-Based Filtering
% stats = regionprops(binary_mask, 'Area', 'Eccentricity', 'PixelIdxList');
% min_area = 50;  % Minimum area size
% max_eccentricity = 0.85; % Keep only round objects (lower values = rounder)
% 
% filtered_mask = false(size(binary_mask)); % Initialize empty mask
% 
% for k = 1:length(stats)
%     if stats(k).Area >= min_area && stats(k).Eccentricity <= max_eccentricity
%         filtered_mask(stats(k).PixelIdxList) = true;
%     end
% end

stats = regionprops(binary_mask, 'Area', 'Solidity', 'PixelIdxList');
min_area = 50;  % Minimum area size
min_solidity = 0.85; % Keep only solid objects (closer to 1 means more solid)

filtered_mask = false(size(binary_mask)); % Initialize empty mask

for k = 1:length(stats)
    if stats(k).Area >= min_area && stats(k).Solidity >= min_solidity
        filtered_mask(stats(k).PixelIdxList) = true;
    end
end

binary_mask = filtered_mask; % Update the mask

binary_mask = bwareafilt(binary_mask, 1);
binary_mask = imdilate(binary_mask, strel('disk', 2));
% binary_mask = (binary_mask|original_mask) &~ original_mask;
% binary_mask = imerode(binary_mask, strel('disk', 2));
% binary_mask = imfill(binary_mask, 'holes');
% binary_mask = imdilate(binary_mask, strel('disk', 3));
% % inverted_mask = ~binary_mask;
% inner_edges = edge(inverted_mask, 'canny');
% 
% % Combine detected edges with the original boundary
% new_boundary = binary_mask | inner_edges;  
% 
% % Fill the enclosed region to get a solid tumor mask
% filled_tumor = imfill(new_boundary, 'holes'); 



% Compute Jaccard Index
GTmask = logical(GTmask);
score = jaccard(binary_mask, GTmask);
disp(['Jaccard Index: ', num2str(score)]);

% Display overlay of segmented mask and ground truth
imshowmypair(binary_mask, GTmask);

% Display results
figure;
subplot(2,3,1), imshow(original_img), title('Original img');
subplot(2,3,2), imshow(enhanced_mask), title('enhanced_mask');
subplot(2,3,3), imshow(original_mask), title('Original Mask');
subplot(2,3,4), imshow(test), title('test Binary Mask');
subplot(2,3,5), imshow(mask), title('test Binary Mask 2');
subplot(2,3,6), imshow(binary_mask), title('Segmented Tumor');

%% Subroutine: imshowmypair
function imshowmypair(binary_mask, GTmask)
    overlay = cat(3, GTmask, binary_mask, zeros(size(GTmask))); % Green = GT, Red = Prediction
    figure, imshow(overlay);
    title('Overlay of Ground Truth and Prediction');
end
