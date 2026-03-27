clc; clear; close all;

% Load the ultrasound img
ultrasound_img = imread('Test_image_15.png'); % Change filename accordingly
GTmask = imread('mask_5.png');
original_img = ultrasound_img;
% Convert to grayscale if needed
if size(ultrasound_img, 3) == 3
    ultrasound_img = rgb2gray(ultrasound_img);
end
if size(GTmask, 3) == 3
    GTmask = rgb2gray(GTmask);
end
% Preprocessing
ultrasound_img = imadjust(ultrasound_img);
% ultrasound_img = adapthisteq(ultrasound_img);
unfiltered_img = ultrasound_img;
% original_img = adapthisteq(original_img);
% filtered_img = medfilt2(ultrasound_img , [3,3]);
filtered_img= imgaussfilt(ultrasound_img , 2); % Stronger smoothing to reduce noise
% ultrasound_img = imadjust(filtered_img);
% filtered_img = filtered_img .^2;



level = graythresh(filtered_img)*0.7; % Adjust sensitivity
level2 = graythresh(filtered_img)*0.1;

binary_mask = imbinarize(filtered_img, level);
binary_mask = edge(binary_mask,'sobel');

binary_mask2 = edge(filtered_img,'sobel',level2);
binary_mask = imdilate(binary_mask,strel('diamond',1));
% binary_mask = bwmorph(binary_mask,'bridge');
% binary_mask = imerode(binary_mask,strel('line',2,90));
% binary_mask = imclose(binary_mask,strel('diamond',3));

binary_mask = binary_mask | binary_mask2;

original_mask = imbinarize(unfiltered_img, level);
original_mask = edge(original_mask ,'sobel' );

% original_mask = edge(unfiltered_img,'sobel',level);
test = binary_mask;
% binary_mask = imclearborder(binary_mask,8);
% original_mask = imclearborder(original_mask,8);


mask = binary_mask ;
binary_mask = imfill(binary_mask ,'holes');

binary_mask = bwareafilt(binary_mask,[25,inf]);
% binary_mask = imdilate(binary_mask,strel('rectangle',[3 3]));
binary_mask = imdilate(binary_mask,strel('line',3,0));
binary_mask = imdilate(binary_mask,strel('line',3,90));


binary_mask = xor(binary_mask, original_mask) - original_mask;
% binary_mask = imclose(binary_mask,strel('diamond',3));


GTmask = logical(GTmask);
% Ensure binary_mask is logical as well
binary_mask = logical(binary_mask);
score = jaccard(binary_mask, GTmask);
disp(['Jaccard Index: ', num2str(score)]);

% Display overlay of segmented mask and ground truth
imshowmypair(binary_mask, GTmask);
% % Display results
figure;
subplot(2,3,1), imshow(original_img) , title('Original img');
subplot(2,3,2), imshow(filtered_img), title('filtered_img');
subplot(2,3,3), imshow(original_mask) , title('original_mask');
subplot(2,3,4), imshow(mask), title('mask');
subplot(2,3,5), imshow(test), title('test');
subplot(2,3,6), imshow(binary_mask), title('Segmented Tumor');

%% Subroutine: imshowmypair
function imshowmypair(binary_mask, GTmask)
    overlay = cat(3, GTmask, binary_mask, zeros(size(GTmask))); % Green = GT, Red = Prediction
    figure, imshow(overlay);
    title('Overlay of Ground Truth and Prediction');
end