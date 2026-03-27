clear all; 
close all;

%Reading Image
imageName = input('Enter the input image filename (e.g., image1.png): ', 's');
inputImage = imread(imageName);


if size(inputImage, 3) == 3
    inputImage = rgb2gray(inputImage);
end

%Getting filter dimension
filterDim = input('Enter the filter dimensions: '); 
filterDim = [filterDim filterDim];
%Getting filter value
med_option = input('Apply median filter, yes or no?: ', 's');
if strcmp(med_option, 'no')
    valueOption = input('Same or different value for each pixel?: ', 's');
        if strcmpi(valueOption, 'same')
            filterValues = input('Enter the value: ');
            filterValues = ones(filterDim).*filterValues;
        else
        filterValues = input(['Enter the ' num2str(prod(filterDim)) ...
                ' filter values in row-major order (e.g., [1 2 1 0 0 0 -1 -2 -1]): ']);
        end
    filter = reshape(filterValues, filterDim); %For entered values
    filter = filter ./ sum(sum(filter)); %normalize
    
    fprintf('Applying Filter...\n');
    tic;
    filteredImage = applyFilter(inputImage, filter);
    elapsedTime = toc;
    fprintf('Filtering completed in %.4f seconds.\n', elapsedTime);
else
    fprintf('Applying Median Filter...\n');
    tic;
    filteredImage = applyMedianFilter(inputImage, filterDim(1));
    elapsedTime = toc;
    fprintf('Filtering completed in %.4f seconds.\n', elapsedTime);
end
filteredImage = scaleImage(filteredImage);
subplot(1,2,1),imshow(inputImage);title('Original image')
if strcmp(med_option, 'no')
    subplot(1,2,2),imshow(filteredImage);title(['Filtered image by ',num2str(filterDim(1)),'x',num2str(filterDim(1)),' in ',num2str(elapsedTime),' s']);
else
    subplot(1,2,2),imshow(filteredImage);title(['Median Filtered image by ',num2str(filterDim(1)),'x',num2str(filterDim(1)),' in ',num2str(elapsedTime),' s']);

end
outputName = sprintf('%s_filtered.png', imageName(1:end-4));
imwrite(uint8(filteredImage), outputName);

%% Subroutine: applyFilter
function outputImage = applyFilter(inputImage, filter)
    
    [rows, cols] = size(inputImage);
    [filterRows, filterCols] = size(filter);
    padRows = floor(filterRows / 2);
    padCols = floor(filterCols / 2);
    outputImage = zeros(rows, cols);
    for i = 1:rows
        for j = 1:cols
            % Extract the region of interest
            if i >rows - padRows || i < 1+padRows || j < 1 +padCols || j > cols-padCols
                 outputImage(i, j) = 0;
            else
                region = inputImage(i-padRows:i+padRows, j-padCols:j+padCols);

            % Apply the filter
                outputImage(i, j) = sum(sum(double(region) .* filter));
            end
        end
    end
end

%% Subroutine: applyMedianFilter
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

%% Subroutine: scaleImage
function scaledImage = scaleImage(image)
    minVal = min(image(:)); 
    image = image - minVal;  
    maxVal = max(image(:)); 
    if maxVal ~= 0
        scaledImage = image * (255 / maxVal);
    else
        scaledImage = image; 
    end
    scaledImage = uint8(scaledImage);
end