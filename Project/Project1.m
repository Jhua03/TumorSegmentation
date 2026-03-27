clc; clear; close all;

% Load the ultrasound img
ultrasound_img = imread('Test_image_15.png'); % Change filename accordingly
original_img = ultrasound_img;
% Convert to grayscale if needed
if size(ultrasound_img, 3) == 3
    ultrasound_img = rgb2gray(ultrasound_img);
end

% Preprocessing
% ultrasound_img = imadjust(ultrasound_img);
unfiltered_img = ultrasound_img;
filtered_img= imgaussfilt(ultrasound_img , 2); % Stronger smoothing to reduce noise


level = graythresh(filtered_img)*0.7; % Adjust sensitivity
binary_mask = imbinarize(filtered_img, level);
binary_mask = edge(binary_mask,'sobel');
original_mask = imbinarize(unfiltered_img, level);
original_mask = edge(original_mask,'sobel',level);
test = binary_mask;
mask = binary_mask ;

binary_mask = imfill(binary_mask ,'holes');
binary_mask = bwareafilt(binary_mask,1,8);
binary_mask = imdilate(binary_mask,strel('rectangle',[3 3]));
binary_mask = xor(binary_mask, original_mask) - original_mask;
binary_mask = imclose(binary_mask,strel('diamond',3));

% % Display results
figure;
subplot(2,3,1), imshow(original_img) , title('Original img');
subplot(2,3,2), imshow(filtered_img), title('filtered_img');
subplot(2,3,3), imshow(original_mask) , title('original_mask');
subplot(2,3,4), imshow(mask), title('mask');
subplot(2,3,5), imshow(test), title('test');
subplot(2,3,6), imshow(binary_mask), title('Segmented Tumor');
