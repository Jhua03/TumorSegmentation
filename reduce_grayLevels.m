clear all;
close all;
inputImage = PGM_read_and_write('Bernie1.pgm','Bernie1_out.pgm');
fprintf('reduce the number of gray levels by factors of 2 and 4, 8, 16 and 32: \n');
figure;
subplot(2,3,1);
imshow(inputImage);
title('Original Image');

factors = [2, 4, 8, 16, 32];

for i = 1:length(factors)
    factor = factors(i);
    
    % Reduce the gray levels by dividing by the factor and multiplying by the factor
    reducedImage = floor(double(inputImage) / (256 / factor)) * (256 / factor);
    reducedImage = uint8(reducedImage);
    
    % Display the reduced gray level image
    subplot(2, 3, i+1);
    imshow(reducedImage);
    title([num2str(factor)]);
end
fprintf('\n COMMENT: The number of gray levels decreases, the image becomes more susceptible to banding, where smooth color transitions appear as distinct steps rather than smooth gradients.The higher the factor, the more abstract and less detailed the image becomes.');