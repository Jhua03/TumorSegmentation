% Assignment 6 - Use Hough Transform to detect the circles
% ENSC 474 - Spring 2025 Semester
% Tony Nguyen, 301 465 030
% Date: Mar 27th, 2025

clc; clear all; close all;

% Read and extract the edges in the image
image = imread('CircleSquare.pgm');
if size(image, 3) == 3
    image = rgb2gray(image);
end
edges = edge(image, 'canny');

% Set the threshold for the parameters
[rows, cols] = size(edges);
radius_min = 15;
radius_max = 100;
accumulator = zeros(rows, cols, radius_max - radius_min + 1);

% Edge points
[y_indices, x_indices] = find(edges);

% Counting the intersection
for k = 1:length(x_indices)
    x_edge = x_indices(k);
    y_edge = y_indices(k);
    
    for r = radius_min:radius_max
        for theta = 0:359
            a = round(x_edge - r * cosd(theta));
            b = round(y_edge - r * sind(theta));
            
            if a > 0 && a <= cols && b > 0 && b <= rows
                accumulator(b, a, r - radius_min + 1) = accumulator(b, a, r - radius_min + 1) + 1;
            end
        end
    end
end

% Adaptive threshold based on max accumulator value
threshold = 0.6 * max(accumulator(:));

% Extract circle centers and radii from accumulator
[yc, xc, rc] = ind2sub(size(accumulator), find(accumulator >= threshold));
radii_detected = rc + radius_min - 1;

% Plot detected circles
figure;
imshow(image);
hold on;
for i = 1:length(xc)
    viscircles([xc(i), yc(i)], radii_detected(i), 'EdgeColor', 'r');
end
title('Circles Detected using Custom Hough Transform');
hold off;
