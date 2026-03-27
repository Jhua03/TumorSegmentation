function out = refineMask(mask)

    %---------------Initial Morphological post-processing--------------------
    mask = imopen(mask, strel('disk', 7));
    mask = imclose(mask, strel('disk', 4));

    mask = imerode(mask, strel('disk', 3));

    mask = imfill(mask, 'holes');

    

     


    %---------------Last Morphological post-processing-----------------------
    mask = imclearborder(mask, 4); % Remove the region attached to the boundary 
    mask = bwareaopen(mask, 300);  % Remove smaller size tumors
    mask = imdilate(mask, strel('disk', 5)); % Dilate the tumor a bit as my approach has a tendency to shrink the tumor
    out = mask;
end