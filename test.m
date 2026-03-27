% Script: pgm_io.m
% This script reads and writes binary PGM images (P5 format).
clear all;
close all;
% Specify file names
inputFile = 'Bernie1.pgm';
outputFile = 'Bernie1_out.pgm';

% Reading the PGM file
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
if count ~= 1, error('Invalid width value.'); end
[height, count] = fscanf(fileID, '%d', 1);
if count ~= 1, error('Invalid height value.'); end
[maxVal, count] = fscanf(fileID, '%d', 1);
if count ~= 1 || maxVal < 1 || maxVal > 65535
    error('Invalid Maxval value.');
end

% Skip a single whitespace character after maxVal
fscanf(fileID, '\n');

% Determine the number of bytes per pixel
bytesPerPixel = 1;
if maxVal > 255
    bytesPerPixel = 2;
end

% Read the image data
fprintf('Image dimensions: %d x %d, Maxval: %d\n', width, height, maxVal);
imageData = fread(fileID, [width, height], sprintf('uint%d=>uint%d', bytesPerPixel * 8, bytesPerPixel * 8));
fclose(fileID);

% Transpose the image data to match MATLAB's row-major format
imageData = imageData';

% Display the image
figure;
imshow(imageData, [0 maxVal]);
title('PGM Image');

% Writing the PGM file
fprintf('Writing PGM file: %s\n', outputFile);
fileID = fopen(outputFile, 'wb');
if fileID == -1
    error('Failed to open the output file.');
end

% Write the magic number
fprintf(fileID, 'P5\n');

% Write the width, height, and maxVal
fprintf(fileID, '%d %d\n', width, height);
fprintf(fileID, '%d\n', maxVal);

% Write the image data
fwrite(fileID, imageData', sprintf('uint%d', bytesPerPixel * 8));
fclose(fileID);

fprintf('PGM file written successfully: %s\n', outputFile);
