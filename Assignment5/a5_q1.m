close all;
clear;

noisy_img = imread('NoisyImg-1.pgm');
if size(noisy_img, 3) == 3
    noisy_img = rgb2gray(noisy_img);
end

subplot(1,3,1);
imshow(noisy_img); title("Original Image"); %Show orignal image

med_filtered_img = applyMedianFilter(noisy_img,3); %Apply median filter
subplot(1,3,2);
imshow(med_filtered_img,[]); title("Median Filtered Image"); %Show image through medial filter
imwrite(med_filtered_img, 'median.pgm'); % Save the restored image

adapt_med_filtered = adaptiveMedianFilter(noisy_img, 5); %Apply adaptive median filter
subplot(1,3,3);
imshow(adapt_med_filtered,[]); title("Adaptive Median Filtered Image"); %Show image through adaptive medial filter
imwrite(adapt_med_filtered, 'AdaptiveMedian.pgm'); % Save the restored image

%% Subroutine: applyMedianFilter
function outputImage = applyMedianFilter(inputImage, S_xy)
    [rows, cols] = size(inputImage);
    padSize = floor(S_xy / 2); % Padding size for the filter
    outputImage = zeros(rows, cols); 
    
    % Manually pad the image by setting out-of-bounds pixels to 0
    paddedImage = zeros(rows + 2 * padSize, cols + 2 * padSize);
    paddedImage(padSize+1:end-padSize, padSize+1:end-padSize) = inputImage; % Copy image to the padded area
    for i = 1:rows
        for j = 1:cols
            region = paddedImage(i:i+S_xy-1, j:j+S_xy-1); % Get the region
            outputImage(i, j) = median(region(:));
        end
    end
end
%% Subroutine: adaptiveMedianFilter
function outputImage = adaptiveMedianFilter(inputImage, S_max)
    [rows, cols] = size(inputImage);
    outputImage = zeros(rows, cols);  % Initialize output image
    for i = 1:rows
        for j = 1:cols
            S_xy = 3; % Initial window size
            while S_xy <= S_max
                % Define the window region
                padSize = floor(S_xy / 2);
                paddedImage = zeros(rows + 2 * padSize, cols + 2 * padSize);
                paddedImage(padSize+1:end-padSize, padSize+1:end-padSize) = inputImage; % Copy image to the padded area
                region = paddedImage(i:i+S_xy-1, j:j+S_xy-1);
                
                % Compute statistics
                z_min = min(region(:));
                z_max = max(region(:));
                z_med = median(region(:));
                z_xy = inputImage(i, j);
                
                % Level A
                A1 = z_med - z_min;
                A2 = z_med - z_max;
                
                if A1 > 0 && A2 < 0
                    % Go to Level B
                    B1 = z_xy - z_min;
                    B2 = z_xy - z_max;
                    
                    if B1 > 0 && B2 < 0
                        outputImage(i, j) = z_xy; % Keep original pixel
                    else
                        outputImage(i, j) = z_med; % Replace with median
                    end
                    break; % Stop increasing the window
                else
                    % Increase the window size
                    S_xy = S_xy + 2;
                end
                
                % If maximum size is reached, output the median
                if S_xy > S_max
                    outputImage(i, j) = z_med;
                end
            end
        end
    end
end

% %% Subroutine: adaptiveMedianFilter
% function outputImage = adaptiveMedianFilter(inputImage, S_max)
%     [rows, cols] = size(inputImage);
%     outputImage = inputImage; % Initialize output image
%     for i = 1:rows
%         for j = 1:cols
%             S_xy = 3; % Initial window size
%             while S_xy <= S_max
%                 % Define the window region
%                 halfSize = floor(S_xy / 2);
%                 rMin = max(i - halfSize, 1);
%                 rMax = min(i + halfSize, rows);
%                 cMin = max(j - halfSize, 1);
%                 cMax = min(j + halfSize, cols);
% 
%                 % Extract the window
%                 window = inputImage(rMin:rMax, cMin:cMax);
% 
%                 % Compute statistics
%                 z_min = min(window(:));
%                 z_max = max(window(:));
%                 z_med = median(window(:));
%                 z_xy = inputImage(i, j);
% 
%                 % Level A
%                 A1 = z_med - z_min;
%                 A2 = z_med - z_max;
% 
%                 if A1 > 0 && A2 < 0
%                     % Go to Level B
%                     B1 = z_xy - z_min;
%                     B2 = z_xy - z_max;
% 
%                     if B1 > 0 && B2 < 0
%                         outputImage(i, j) = z_xy; % Keep original pixel
%                     else
%                         outputImage(i, j) = z_med; % Replace with median
%                     end
%                     break; % Stop increasing the window
%                 else
%                     % Increase the window size
%                     S_xy = S_xy + 2;
%                 end
% 
%                 % If maximum size is reached, output the median
%                 if S_xy > S_max
%                     outputImage(i, j) = z_med;
%                 end
%             end
%         end
%     end
% end
