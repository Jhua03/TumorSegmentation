clear; close all; clc;

% Read the image
img = im2double(imread('license-2.pgm'));
[M, N] = size(img);

% Compute Fourier Transform of the image
I_uv = Centering_and_padding(img);
I_uv = fft2(I_uv);

% Define grid for frequency domain
[u, v] = meshgrid(-N/2:N/2-1, -M/2:M/2-1);

% Define blurring function H(u,v)
k = 0.0025;
H_uv = exp(-k * ((u.^2) + (v.^2)).^(5/6)); % Given degradation function

% Apply blur (Multiplication in Fourier Domain)
I_blurred_uv = I_uv .* H_uv;

% Transform back to spatial domain
img_inv = abs(ifft2(ifftshift(I_blurred_uv))); % Apply ifftshift before inverse FFT
blurred_img = Undo_centering_and_padding(img_inv);

% Display original and blurred images
figure;
subplot(1,2,1); imshow(img, []); title('Original Image');
subplot(1,2,2); imshow(blurred_img, []); title('Blurred Image');

% Define cut-off frequencies
cutoffs = [0, 40, 70, 85];

% Inverse Filtering with different cut-offs
for c = 1:length(cutoffs)
    cutoff = cutoffs(c);
    
    % Create band-limited inverse filter
    H_inv = zeros(size(H_uv));  % Initialize with zeros
    valid_indices = abs(H_uv) > 1e-5; % Avoid division by small numbers
    H_inv(valid_indices) = 1 ./ H_uv(valid_indices);
    
    % Apply cutoff frequency (low-pass filter)
    D = sqrt(u.^2 + v.^2); % Distance in frequency domain
    H_inv(D > cutoff) = 0;
    
    % Apply inverse filtering
    I_restored_uv = I_blurred_uv .* H_inv;
    restored_img = real(ifft2(ifftshift(I_restored_uv))); % Apply ifftshift

    % Display results
    figure;
    imshow(restored_img, []); 
    title(['Restored Image with Cutoff = ', num2str(cutoff)]);
end

%% Subroutine: Centering_and_padding
function new_img = Centering_and_padding(img)
    [row, col] = size(img);
    new_img = img .* ((-1).^( (1:row)' + (1:col) ));
end

%% Subroutine: Undo_centering_and_padding
function new_img = Undo_centering_and_padding(img)
    [row, col] = size(img);
    new_img = img .* ((-1).^( (1:row)' + (1:col) ));
end
