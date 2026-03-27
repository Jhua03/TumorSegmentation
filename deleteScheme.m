% Convert to grayscale if the image is not already (for simplicity)
clear all;
close all;
inputImage = PGM_read_and_write('Bernie1.pgm','Bernie1_out.pgm');
fprintf('reduce the resolution using deleting scheme by factors of 2 and 4, 8, 16 and 32: \n');
% Plot original image
figure;
subplot(2,3,1);
imshow(inputImage);
title('Original Image');

% Downsampling factors
factors = [2, 4, 8, 16, 32];

for i = 1:length(factors)
    factor = factors(i);
    % Apply the deleting scheme (keep every 'factor'th row and column)
    downsampledImage = inputImage(1:factor:end, 1:factor:end);
    % Display the downsampled image
    subplot(2, 3, i+1);
    imshow(downsampledImage);
    title(['Downsampled by ' num2str(factor)]);
end
fprintf('\n COMMENT: The resolution of the image is reduced by discarding every nth pixel. As the downsampling factor increases, the loss of fine details becomes more pronounced. Small features, text, and intricate textures are lost, and the image becomes increasingly blurred.');