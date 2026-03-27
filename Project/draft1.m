clc; clear; close all;

% Load the ultrasound image
ultrasound_img = imread('Test_Image_3.png'); % Change filename accordingly

% Convert to grayscale if needed
if size(ultrasound_img, 3) == 3
    ultrasound_img = rgb2gray(ultrasound_img);
end

% Preprocessing

ultrasound_img = imadjust(ultrasound_img);
ultrasound_img = imgaussfilt(ultrasound_img, 0.5); % Stronger smoothing to reduce noise



gradient_img = ultrasound_img;



level = graythresh(gradient_img) *0.8; % Adjust sensitivity
binary_mask = imbinarize(gradient_img, level);
binary_mask = edge(binary_mask,'sobel',level);

binary_mask = bwareaopen(binary_mask, 120);
binary_mask = imdilate(binary_mask,strel('rectangle',[2 4]));

binary_mask = imfill(binary_mask,'holes');

binary_mask = bwareafilt(binary_mask,1);


% Display results
figure;
subplot(1,3,1), imshow(ultrasound_img) , title('Original Image');
subplot(1,3,2), imshow(gradient_img), title('Gradient Image');
subplot(1,3,3), imshow(binary_mask), title('Segmented Tumor');
