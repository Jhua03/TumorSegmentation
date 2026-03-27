clear all;
close all;
inputImage = PGM_read_and_write('Bernie1.pgm','Bernie1_out.pgm');
fprintf('reduce the resolution using mean value substitution by factors of 2 and 4, 8, 16 and 32: \n');
figure;
subplot(2,3,1);
imshow(inputImage);
title('Original Image');

% Downsampling factors
factors = [2, 4, 8, 16, 32];

for i = 1:length(factors)
    factor = factors(i);
    
    % Calculate the new dimensions of the image
    newHeight = floor(size(inputImage, 1) / factor);
    newWidth = floor(size(inputImage, 2) / factor);
    
    % Initialize the downsampled image
    downsampledImage = zeros(newHeight, newWidth);
    
    % Loop over each block
    for row = 1:newHeight
        for col = 1:newWidth
            block = inputImage((row-1)*factor + 1:row*factor, ...
                               (col-1)*factor + 1:col*factor);
            
            % Compute the mean of the block
            downsampledImage(row, col) = mean(block(:));
        end
    end
    downsampledImage = uint8(downsampledImage);
        
    % Display the downsampled image
    subplot(2, 3, i+1);
    imshow(downsampledImage);
    title(['Downsampled by ' num2str(factor)]);
end
fprintf('\n COMMENT: The value of each pixel in the reduced-resolution image is replaced with the average value of its surrounding pixels in the original image. This method smooths out the image and reduces the amount of high-frequency information (fine details, sharp edges, etc.). The level of smoothing increases with the downsampling factor.');