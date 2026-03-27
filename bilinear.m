% Clear workspace and close all figures
clear all;
close all;

% Read the input image
inputImage = PGM_read_and_write('Harbor1.pgm', 'Harbor1_out.pgm');

% Display initial message
fprintf('Reduce the resolution of an image by a factor of 1.5 using a bilinear interpolation scheme: \n');

% Get original image dimensions
[origHeight, origWidth] = size(inputImage);

% Define the scale factor
scaleFactor = 1.5;

% Calculate the new dimensions
newHeight = round(origHeight / scaleFactor);
newWidth = round(origWidth / scaleFactor);

% Initialize the output image
outputImage = zeros(newHeight, newWidth);

% Perform bilinear interpolation
for i = 1:newHeight
    for j = 1:newWidth
        % Map output pixel (i, j) to input image coordinates
        origX = (j - 1) * scaleFactor + 1;
        origY = (i - 1) * scaleFactor + 1;
        
        % Get the coordinates of the four nearest neighbors
        x1 = max(1, floor(origX));
        x2 = min(origWidth, ceil(origX));
        y1 = max(1, floor(origY));
        y2 = min(origHeight, ceil(origY));
        
        % Compute interpolation weights
        weightX1 = x2 - origX;
        weightX2 = origX - x1;
        weightY1 = y2 - origY;
        weightY2 = origY - y1;
        
        % Retrieve pixel values for the four neighbors
        topLeft = double(inputImage(y1, x1));
        topRight = double(inputImage(y1, x2));
        bottomLeft = double(inputImage(y2, x1));
        bottomRight = double(inputImage(y2, x2));
        
        % Perform bilinear interpolation
        value = weightX1 * weightY1 * topLeft + ...
                weightX2 * weightY1 * topRight + ...
                weightX1 * weightY2 * bottomLeft + ...
                weightX2 * weightY2 * bottomRight;
        
        % Assign the calculated value to the output image
        outputImage(i, j) = round(value);
    end
end
% Convert the output image to uint8 format
outputImage = uint8(outputImage);

% Plot the original and the downsampled images
figure;
subplot(1, 2, 1);
imshow(inputImage);
title('Original Image');

subplot(1, 2, 2);
imshow(outputImage);
title('Downsampled by 1.5 using Bilinear Interpolation');

% Display comment in the command window
fprintf('\nCOMMENT: The resolution of the image is reduced by a factor of 1.5. The image will appear slightly downscaled but with smooth transitions due to the bilinear interpolation.\n');
