function [imageData] = PGM_read_and_write(inputFile,outputFile)
    fprintf('Reading PGM file: %s\n', inputFile);
    fileID = fopen(inputFile, 'rb');
    if fileID == -1
        error('Failed to open the input file.');
    end
    
    % Read the magic number
    magicNumber = fread(fileID, 2, 'char=>char')';
    if ~strcmp(magicNumber, 'P5')
        fclose(fileID);
        error('Not a valid binary PGM file.');
    end
    fscanf(fileID, '\n'); % Skip whitespace
    
    % Read image dimensions and maximum gray value
    [width, count] = fscanf(fileID, '%d', 1);
    [height, count] = fscanf(fileID, '%d', 1);
    [maxVal, count] = fscanf(fileID, '%d', 1);
    
    % Skip a single whitespace character after maxVal
    fscanf(fileID, '\n');
    
    % Determine the number of bytes per pixel
    bytesPerPixel = 1;
    if maxVal > 255
        bytesPerPixel = 2;
    end

    % Read the image data
    imageData = fread(fileID, [width, height], sprintf('uint%d=>uint%d', bytesPerPixel * 8, bytesPerPixel * 8));
    fclose(fileID);
    imageData = imageData';
    
    % Display the image
    fileID = fopen(outputFile, 'wb');
    if fileID == -1
        error('Failed to open the output file.');
    end
    
    % Write the image data
    fwrite(fileID, imageData', sprintf('uint%d', bytesPerPixel * 8));
    fclose(fileID);
    
    fprintf('PGM file written successfully: %s\n', outputFile);
end

