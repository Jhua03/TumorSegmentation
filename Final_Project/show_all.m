clc; clear; close all;

% Get list of images
ultrasound_imgs = dir('Images\Test_Image_*.png');
len = length(ultrasound_imgs);
average = 0;

for i = 1:len
    % Get the full path for the image
    inputName = fullfile('Images', ultrasound_imgs(i).name);
    
    % Read the current ultrasound image
    img = imread(inputName);

    % Get the corresponding mask file
    original_img = regexp(ultrasound_imgs(i).name, 'Test_Image_(\d+)\.png', 'tokens');
    indexStr = original_img{1}{1};
    maskName = fullfile('Images', ['mask_' indexStr '.png']);
    
    % Read the given mask
    givenMask = imread(maskName);

    % Call the segmentation function
    [finalMask, givenMask] = Project_function(img, givenMask);
    finalMask = logical(finalMask);
    givenMask = logical(givenMask);

    % Calculate the Jaccard score
    score = jaccard(finalMask, givenMask);
    average = score + average;

    % Save the final mask to a file
    imwrite(finalMask, fullfile('Images', ['Final_mask_' indexStr '.png']));
    
    % Plot the results
    subplot(len, 4, 4*(i-1)+1); imshow(img); title(['Original: ' ultrasound_imgs(i).name], 'Interpreter', 'none');
    subplot(len, 4, 4*(i-1)+2); imshow(finalMask); title('Final Mask');
    subplot(len, 4, 4*(i-1)+3); imshow(givenMask); title('Ideal Mask');
    subplot(len, 4, 4*(i-1)+4); imshowmypair(finalMask, givenMask); title(['Comparison: ', num2str(score*100),'%']);
end

% Display the average Jaccard index
average = average / len;
disp(['Average Overlay Percentage: ', num2str(average*100),'%']);
sgtitle('Tumor Segmentation');

% Subroutine: imshowmypair
function imshowmypair(binary_mask, GTmask)
    overlay = cat(3, GTmask, binary_mask, zeros(size(GTmask))); % Green = Algorithms, Red = GT
    imshow(overlay);
    title('Overlay of Ground Truth and Prediction');
end
