clc; clear; close all;

% Load the ultrasound img
ultrasound_img = imread('Test_image_3.png'); % Change filename accordingly
original_img = ultrasound_img;
% Convert to grayscale if needed
if size(ultrasound_img, 3) == 3
    ultrasound_img = rgb2gray(ultrasound_img);
end

% Preprocessing

ultrasound_img = imadjust(ultrasound_img);
unfiltered_img = ultrasound_img;
ultrasound_img = imgaussfilt(ultrasound_img,2.5); % Stronger smoothing to reduce noise


% [Gx, Gy] = imgradientxy(ultrasound_img , 'sobel'); % Compute gradients in x and y directions
% gradient_img = sqrt(Gx.^2 + Gy.^2); % Compute gradient magnitude
% % 
% % % Normalize gradient for better visualization
% gradient_img = mat2gray(gradient_img);

gradient_img = ultrasound_img;


% boundary = bwperim(gradient_img);

level = graythresh(gradient_img) *0.7; % Adjust sensitivity
binary_mask = imbinarize(gradient_img, level);
binary_mask = edge(binary_mask,'sobel',level);
original_mask = imbinarize(unfiltered_img, level);
original_mask = edge(original_mask,'sobel',level);


% block_size = 15  % Define local window size
% fun = @(block_struct) imbinarize(block_struct.data, graythresh(block_struct.data));  % Extract `.data`
% binary_mask = blockproc(ultrasound_img, [block_size block_size], fun);
% binary_mask = bwareaopen(binary_mask, 100);
% binary_mask = imdilate(binary_mask,strel('rectangle',[4 4]));
% binary_mask = imdilate(binary_mask,strel('line',5,0));
% binary_mask = imdilate(binary_mask,strel('line',5,90));

% [B, L] = bwboundaries(binary_mask, 'noholes'); % Find object boundaries
% boundary_points = B{2};  % Get the first object's boundary
% 
% binary_mask  = convhull(boundary_points(:,1), boundary_points(:,2)); % Compute convex hull
% convex_hull_points = boundary_points(binary_mask, :);
% % Plot results
% imshow(binary_mask); hold on;
% plot(convex_hull_points(:,2), convex_hull_points(:,1), 'r-', 'LineWidth', 2);
% hold off;


binary_mask = imclearborder(binary_mask, 8);
binary_mask = imfill(binary_mask,'holes');

% binary_mask = imopen(binary_mask,strel('diamond',1));
binary_mask = bwareafilt(binary_mask,1);
% binary_mask = imdilate(binary_mask,strel('diamond',1));
binary_mask = xor(binary_mask, original_mask) - original_mask;
% binary_mask = imerode(binary_mask,strel('diamond', 1));
% binary_mask = imerode(binary_mask,strel('diamond', 1));
% % binary_mask = imdilate(binary_mask,strel('diamond', 1));
% % 
% binary_mask = imopen(binary_mask,strel('disk',1));
binary_mask = imclose(binary_mask,strel('disk',3));
% binary_mask = imfill(binary_mask,'holes');
% % Display results
figure;
subplot(1,3,1), imshow(original_img) , title('Original img');
subplot(1,3,2), imshow(original_mask), title('unfiltered_img');
subplot(1,3,3), imshow(binary_mask), title('Segmented Tumor');
