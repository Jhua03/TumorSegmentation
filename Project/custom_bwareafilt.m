function filtered_mask = custom_bwareafilt(binary_mask, min_size)
    % Identify connected components
    CC = bwconncomp(binary_mask);
    
    % Get the area of each connected component
    stats = regionprops(CC, 'Area');
    area_values = [stats.Area];

    % Find components with area >= min_size
    valid_components = find(area_values >= min_size);

    % Create a new binary mask with only the valid components
    filtered_mask = ismember(labelmatrix(CC), valid_components);
end