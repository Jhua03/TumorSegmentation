function out = preprocessImage(img)
    
    % Gaussian filter
    out = imgaussfilt(img, 1); % The next 4 lines is the same
    % sigma = 1;  
    % filterSize = 5;  
    % gaussianFilter = fspecial('gaussian', filterSize, sigma);
    % out = imfilter(img, gaussianFilter, 'symmetric');

    % Adaptive histogram equalization
    out = adapthisteq(img); % Give result of almost everything but excluding the tumor

    % Morphological to clean up the noisy string
    se = strel('arbitrary', 3);     
    out = imerode(img, se);
    %out = imclose(img, se)
    

end