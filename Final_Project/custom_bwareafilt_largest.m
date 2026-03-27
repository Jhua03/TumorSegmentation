function filtered_mask = custom_bwareafilt_largest(binary_mask, num_objects)
    % Ensure the input is binary
    binary_mask = logical(binary_mask);
    
    % Label connected components
    CC = bwconncomp(binary_mask);
    
    % Get the area of each component
    stats = regionprops(CC, 'Area');
    areas = [stats.Area];  % Extract areas as an array
    
    % Sort components by area in descending order
    [~, sortedIdx] = sort(areas, 'descend');
    
    % Keep only the largest `num_objects` components
    if length(sortedIdx) >= num_objects
        keepIdx = sortedIdx(1:num_objects);
    else
        keepIdx = sortedIdx;  % If fewer objects exist, keep all
    end
    
    % Create an empty mask
    filtered_mask = false(size(binary_mask));
    
    % Assign only the largest components to the new mask
    for i = 1:length(keepIdx)
        filtered_mask(CC.PixelIdxList{keepIdx(i)}) = true;
    end
end
