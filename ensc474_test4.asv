clear all;
close all;

img = imread('parrot.pgm');  
img = double(img);  % Convert to double precision if needed

% Display original image
subplot(1,2,1);
imshow(img, []);
title('Original Image');

% Step 1: Convert image to frequency domain (without zero-padding)
frqimg = fft2(img);
frqimg_shifted = fftshift(frqimg);  % Center FFT for visualization

% Step 2: Remove phase (set phase to zero)
magnitude = abs(frqimg_shifted);  % Get magnitude
frqimg_no_phase = magnitude;  % No phase component

% Step 3: Compute inverse FFT
img_inv = abs(ifft2(ifftshift(frqimg_no_phase)));  % Restore image
subplot(1,2,2);
imshow(img_inv, []);
title('Processed Image (Phase Removed)');

% Low-pass filtering
[M, N] = size(img);
[u, v] = meshgrid(-N/2:N/2-1, -M/2:M/2-1);
D = sqrt(u.^2 + v.^2); % Compute distance from center

% Choose three different cutoff frequencies
cutoff_freqs = [30, 60, 100]; 

figure;
for i = 1:length(cutoff_freqs)
    cutoff = cutoff_freqs(i);
    H = double(D <= cutoff); % Low-pass filter mask
    
    F_filtered = frqimg_shifted .* H;  % Apply the filter
    img_filtered = abs(ifft2(ifftshift(F_filtered))); % Inverse FFT
    
    subplot(1, 3, i);
    imshow(img_filtered, []);
    title(['Cutoff = ', num2str(cutoff)]);
end

%% Subroutine: Centering_and_padding
function outputImage = applyMedianFilter(inputImage, filterDim)
    [rows, cols] = size(inputImage);
    padSize = floor(filterDim / 2); % Padding size for the filter
    outputImage = zeros(rows, cols); 
    
    % Manually pad the image by setting out-of-bounds pixels to 0
    paddedImage = zeros(rows + 2 * padSize, cols + 2 * padSize);
    paddedImage(padSize+1:end-padSize, padSize+1:end-padSize) = inputImage; % Copy image to the padded area
    for i = 1:rows
        for j = 1:cols
            region = paddedImage(i:i+filterDim-1, j:j+filterDim-1);
            outputImage(i, j) = median(region(:));
        end
    end
end