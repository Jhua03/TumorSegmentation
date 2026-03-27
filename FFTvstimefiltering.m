% Start timing the process
%tic;

% Load the cat image (grayscale for simplicity)
catImage = imread('cat.jpg');  
if size(catImage, 3) == 3
    catImage = rgb2gray(catImage); % Convert to grayscale if it's a color image
end

% Display original image
figure;
imshow(catImage, []);
title('Original Image');
[row, col]=size(catImage);
 newCatImage=double(zeros(row*2, col*2));

% Step 1: Convert image to frequency domain with zero-padding
for indrow=1:row
    for indcol = 1:col
        newCatImage(indrow, indcol) = double(catImage(indrow, indcol))* (-1)^(indrow + indcol-2); % Centering
    end
end

% Display zero-padded image
figure;
imshow((newCatImage), []);
title('Zero-Padded Image (Top-Left)');

% Compute the FFT of the padded image
frqCatImage = fft2(newCatImage);

% Create a low-pass filter
filterSize = 7; % Example filter size (3x3)
myFilter = zeros(filterSize, filterSize);
myFilter(1:filterSize, 1:filterSize) = 1 / (filterSize^2);

%Zero pad the filter
newFilter=zeros(row*2, col*2);
newFilter(1:filterSize, 1:filterSize) = myFilter;

for indrow=1:filterSize
    for indcol=1:filterSize
        newFilter(indrow, indcol) = newFilter(indrow, indcol)* (-1)^(indrow + indcol-2); % Centering
    end;
end;
% Transform the filter into the frequency domain
frqFilter = fft2(newFilter);

% Apply the filter in the frequency domain
G = frqCatImage .*(frqFilter);

% Convert back to the spatial domain
g = real(ifft2(G));

% Undo the centering operation
newG = zeros(2 * row, 2 * col);
for indrow = 1:2 * row
    for indcol = 1:2 * col
        newG(indrow, indcol) = g(indrow, indcol)* ((-1)^(indrow +indcol-2));
    end
end

figure;
imshow((newG),[]);

% 
processedImage = (newG(1:row, 1:col)); % Extract the original size
figure;
imshow(processedImage, []);
title('Processed Image');








