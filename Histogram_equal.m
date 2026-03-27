clear all;
close all;
% Step 1: Read the image
image = imread('bernieEnemy.pgm'); % Read the PGM image
if size(image, 3) == 3
    image = rgb2gray(image); % Convert to grayscale if necessary
end
image = double(image); % Convert to double for computation


% Step 2: Calculate the histogram manually
L = 256; % Gray levels (for 8-bit images)
histogram = zeros(1, L); % Initialize the histogram
[M, N] = size(image); % Image dimensions
tot_n = M * N;

for i = 1:M
    for j = 1:N
        pixelValue = image(i, j);
        histogram(pixelValue + 1) = histogram(pixelValue + 1) + 1;
    end
end

pdf = histogram/(tot_n);
cdf = zeros(1,256);
cdf(1) = pdf(1);
for i = 2:256
    cdf(i) = cdf(i-1) + pdf(i);
end
cdf = round(255*cdf);

ep= zeros(M,N);
for i = 1 : M
    for j = 1 : N
        t = (image(i,j)+1);
        ep(i,j) = cdf(t);
    end
end
histogram2 = zeros(1,256);
for i = 1:M
    for j = 1:N
        pixelValue2 = ep(i, j);
        histogram2(pixelValue2 + 1) = histogram2(pixelValue2 + 1) + 1;
    end
end

subplot(2, 2, 1); imshow(uint8(image)); title('Original Image');
subplot(2, 2, 2); imshow(uint8(ep)); title('Equalized Image');

subplot(2, 2, 3); 
plot(histogram);
subplot(2, 2, 4); 
plot(histogram2);
