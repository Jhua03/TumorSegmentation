function [final_mask,ideal_mask] = Project_function(ultrasound_img,GTmask)
    %% Load and Preprocess the Images
    % Load the ultrasound image and ground truth mask
    % ultrasound_img = imread('Test_image_3.png'); % Change filename accordingly
    % GTmask = imread('mask_3.png'); % Change filename accordingly
    ideal_mask = GTmask;
    % Convert images to grayscale if needed
    if size(ultrasound_img, 3) == 3
        ultrasound_img = rgb2gray(ultrasound_img);
    end
    if size(GTmask, 3) == 3
        GTmask = rgb2gray(GTmask);
    end
    
    %% Image Enhancement and Filtering
    unfiltered_img = ultrasound_img;
    enhanced_img = adapthisteq(ultrasound_img); % Contrast-limited adaptive histogram equalization
    enhanced_img = imgaussfilt(enhanced_img, 2.5); % Apply Gaussian filtering
    filtered_img = imgaussfilt(ultrasound_img, 2.5);
    
    %% Edge Detection and Thresholding
    level = graythresh(filtered_img); % Compute Otsu's threshold
    threshold_mask = imbinarize(filtered_img, level * 0.61);
    threshold_mask = edge(threshold_mask, 'canny');
    final_mask = edge(filtered_img, 'canny', level * 2);
    original_mask = edge(unfiltered_img, 'canny');
    enhanced_mask = imbinarize(enhanced_img, level);
    enhanced_mask = edge(enhanced_mask, 'canny');
    
    % Combine detected edges
    final_mask = final_mask | threshold_mask | enhanced_mask;
    
    %% Morphological Processing
    final_mask = bwmorph(final_mask, 'spur', Inf); % Remove spurious pixels
    original_mask = bwmorph(original_mask, 'hbreak', Inf);
    final_mask = imclearborder(final_mask); % Remove objects touching the border
    final_mask = imfill(final_mask, 'holes'); % Fill holes inside detected objects
    final_mask = imopen(final_mask, strel('disk', 3)); % Morphological opening
    final_mask = bwareafilt(final_mask, [50, inf]); % Keep only objects above 50 pixels
    final_mask = logical(final_mask);
    
    %% Solidity-Based Filtering
    stats = regionprops(final_mask, 'Area', 'Solidity', 'PixelIdxList');
    min_area = 50;  % Minimum area size
    min_solidity = 0.85; % Minimum solidity (1 = perfect solid object)
    
    % Initialize an empty mask for filtered regions
    filtered_mask = false(size(final_mask));
    for k = 1:length(stats)
        if stats(k).Area >= min_area && stats(k).Solidity >= min_solidity
            filtered_mask(stats(k).PixelIdxList) = true;
        end
    end
    final_mask = filtered_mask; % Update the mask
    
    % Final Processing Steps
    final_mask = bwareafilt(final_mask, 1); % Keep only the largest connected component
    final_mask = imdilate(final_mask, strel('disk', 2)); % Dilate the mask slightly
    

    % end

end

