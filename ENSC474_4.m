clear all;
close all;

% Step 1: Read and preprocess image
img = imread('parrot.pgm');  
img = double(img);  % Convert to double precision
[row, col] = size(img);

% Step 2: Create zero-padded image (2x size) with centering
new_img = Centering_and_padding(img);

% Step 3: Compute FFT of the padded and centered image
frqimg = fft2(new_img);

% Step 4: Remove phase (keep only magnitude)
frqimg_no_phase = abs(frqimg);  

% Step 5: Compute inverse FFT
img_inv = abs(ifft2(frqimg_no_phase));

% Step 6: Undo centering operation
new_img_inv = abs(Undo_centering_and_padding(img_inv));

% Extract the original size
processedImage = new_img_inv(1:row, 1:col);

% Step 7: Display Original & Processed Image
figure;
subplot(1, 2, 1);
imshow(img, []);
title('Original Image');

subplot(1, 2, 2);
imshow(processedImage, []);
title('Processed Image (Phase Removed)');

% Step 8: Create frequency domain filtering
[M, N] = size(new_img);
u = -M/2:M/2-1;  
v = -N/2:N/2-1;
[U, V] = meshgrid(v, u);
D = sqrt(U.^2 + V.^2); % Compute distance from center

% Choose three different cutoff frequencies
cutoff_freqs = [75, 150, 250];

figure;
for i = 1:length(cutoff_freqs)
    cutoff = cutoff_freqs(i);
    H = double(D <= cutoff); % Low-pass filter mask
    
    F_lp = frqimg .* H;  % Apply the filter
    img_lp = abs(ifft2(F_lp)); % Inverse FFT
    new_img_lp = abs(Undo_centering_and_padding(img_lp));
    subplot(1, 3, i);
    imshow(new_img_lp(1:row, 1:col), []);
    title(['Cutoff = ', num2str(cutoff)]);
end

% Step 9: Create Laplacian filter in frequency domain
H_lap = -4 * pi^2 * (U.^2 + V.^2);  % Laplacian filter
H_lap = H_lap / max(abs(H_lap(:)));  % Normalize

% Step 10: Apply Laplacian for high-pass filtering
F_hp = H_lap .* F_lp;
img_hp = abs(ifft2(F_hp));
img_hp = abs(Undo_centering_and_padding(img_hp));
% Step 11: High-boost filtering
A = 1.5;  % Boost factor (adjust for clarity)
H_hb = (A - 1) + H_lap;
F_hb = H_hb .* frqimg;
img_hb = abs(ifft2(F_hb));
img_hb = abs(Undo_centering_and_padding(img_hb));

% Step 12: Display High-pass and High-boost Images
figure;
subplot(1, 2, 1);
imshow(img_hp(1:row, 1:col), []);
title('High-pass (Laplacian)');

subplot(1, 2, 2);
imshow(img_hb(1:row, 1:col), []);
title('High-Boost Filtered Image');

%% Subroutine: Centering_and_padding
function new_img = Centering_and_padding(img)
    [row, col] = size(img);
    new_img = double(zeros(row * 2, col * 2));
    for indrow = 1:row
        for indcol = 1:col
            new_img(indrow, indcol) = img(indrow, indcol) * (-1)^(indrow + indcol - 2);
        end
    end
end

%% Subroutine: Undo_centering_and_padding
function new_img = Undo_centering_and_padding(img)
    [row, col] = size(img);
    new_img = double(zeros(2 * row, 2 * col));
    for indrow = 1:row
        for indcol = 1:col
            new_img(indrow, indcol) = img(indrow, indcol) * (-1)^(indrow + indcol - 2);
        end
    end
end