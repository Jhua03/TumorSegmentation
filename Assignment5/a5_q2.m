clear; close all; clc;

% Read the image
img = im2double(imread('license-2.pgm'));
if size(img, 3) == 3
    img = rgb2gray(img);
end
img = double(img);
[M, N] = size(img);

% Step 1: Center and pad the image
I_uv = Centering_and_padding(img);
I_uv = fft2(I_uv);

% Step 2: Define frequency domain grid
[u, v] = meshgrid(-N:N-1, -M:M-1);

% Step 3: Define degradation function H(u,v)
k = 0.0025;
H_uv = exp(-k * ((u.^2) + (v.^2)).^(5/6));

% Step 4: Apply degradation function to create blurred image
I_blurred_uv = I_uv .* H_uv;

% Step 5: Transform back to spatial domain
img_inv = abs(ifft2(I_blurred_uv));
blurred_img = abs(Undo_centering_and_padding(img_inv));
blurred_img = blurred_img(1:M,1:N);

% Display original and blurred images
figure;
subplot(2,3,1); imshow(img, []); title('Original Image');
subplot(2,3,2); imshow(blurred_img, []); title('Blurred Image');

% Step 6: Apply inverse filtering with different cut-off frequencies
cutoffs = [0, 40, 70, 85];

for c = 1:length(cutoffs)
    cutoff = cutoffs(c);
    
    % Create inverse filter
    H_inv = 1 ./ H_uv;
    
    % Apply cutoff frequency (band-limit)
    D = sqrt(u.^2 + v.^2);
    if cutoff ~= 0
        H_inv(D > cutoff) = 0;
    end
    
    % Apply inverse filtering
    I_restored_uv = I_blurred_uv .* H_inv;
    restored_img = abs(ifft2(I_restored_uv));
    restored_img = abs(Undo_centering_and_padding(restored_img));
    
    % Display results
    subplot(2,3,c+2)
    imshow(restored_img(1:M,1:N), []);
    title(['Restored Image with Cutoff = ', num2str(cutoff)]);
end

%% Function: Centering_and_padding
function new_img = Centering_and_padding(img)
    [row, col] = size(img);
    new_img = double(zeros(row * 2, col * 2));
    for indrow = 1:row
        for indcol = 1:col
            new_img(indrow, indcol) = img(indrow, indcol) * (-1)^(indrow + indcol - 2);
        end
    end
end

%% Function: Undo_centering_and_padding
function new_img = Undo_centering_and_padding(img)
    [row, col] = size(img);
    new_img = double(zeros(row, col));
    for indrow = 1:row
        for indcol = 1:col
            new_img(indrow, indcol) = img(indrow, indcol) * (-1)^(indrow + indcol - 2);
        end
    end
end
