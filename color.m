clc; clear; close all;

% Load image (Convert to grayscale if needed)
img = imread('CircleSquare.pgm');
if size(img, 3) == 3
    img = rgb2gray(img);
end

% Preprocessing 
edges = edge(img, 'canny');
figure; imshow(img); title('Preprocessed Image');

%Custom Hough Transform for Circle Detection
[rows, cols] = size(edges);
r_min = 20;  % Minimum radius
r_max = 150; % Maximum radius
r_step = 1;  % Radius increment step
accumulator = zeros(rows, cols, (r_max - r_min)+1);
for r_idx = 1:size(accumulator, 3)
    radius = r_min + (r_idx - 1) * r_step;
    for x = 1:rows
        for y = 1:cols
            if edges(x, y) % Edge pixel found
                for theta = 0:360 
                    a = round(x - radius * cosd(theta));
                    b = round(y - radius * sind(theta));
                    if a > 1 && a < rows && b > 1 && b < cols
                        accumulator(a, b, r_idx) = accumulator(a, b, r_idx) + 1;
                    end
                end
            end
        end
    end
end
threshold = max(accumulator(:)) * 0.55; 
[circle_x, circle_y, circle_r] = ind2sub(size(accumulator), find(accumulator > threshold));
detected_radii = r_min + (circle_r - 1) * r_step;

valid = true(size(circle_x));
for i = 1:length(circle_x)
    for j = i+1:length(circle_x)
        if sqrt((circle_x(i) - circle_x(j))^2 + (circle_y(i) - circle_y(j))^2) < detected_radii(i) * 0.5
            valid(j) = false;
        end
    end
end
circle_x = circle_x(valid);
circle_y = circle_y(valid);
detected_radii = detected_radii(valid);

% Display Results
figure; imshow(img); hold on;
title('Detected Circles (Complete & Partial)');
for i = 1:length(circle_x)
    viscircles([circle_y(i), circle_x(i)], detected_radii(i), 'EdgeColor', 'g', 'LineWidth', 1.5);
end
hold off;

