function mask = segmentTumorEdge(img)
    % Use Edge detection to help segmenting the image

    edgeMap = edge(img, 'canny');
    
    % Morphological manipulation of the image
    se1 = strel('disk', 2);  
    dilatedEdges = imdilate(edgeMap, se1);
    
    % Fill holes in the dilated edge map to form closed regions.
    filledRegions = imfill(dilatedEdges, 'holes');
    
    % Remove small noises from the filled regions.
    cleanedMask = bwareaopen(filledRegions, 100);
    se2 = strel('disk', 3);  
    mask = imclose(cleanedMask, se2);

    % Final clean up
    mask = ~mask; 
    mask = imclearborder(mask, 4); 
    mask = imerode(mask, strel('disk', 3)); 

    mask = imdilate(mask, strel('disk', 5)); % Dilate the tumor a bit as my approach has a tendency to shrink the tumor
    mask = bwareaopen(mask, 200);   % Remove tumors smaller than 200 pixels
end