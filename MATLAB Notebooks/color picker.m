% 7-Color Picker Tool with File Selector in MATLAB

% Clear environment
clc;
clear;
close all;

% Open file picker to select an image
[filename, pathname] = uigetfile( ...
    {'*.jpg;*.jpeg;*.png;*.bmp;*.tif;*.tiff', 'Image Files (*.jpg, *.png, *.bmp, *.tif)'}, ...
    'Select an Image');

if isequal(filename, 0)
    disp('Image selection canceled.');
    return;
end

% Load the image
img = imread(fullfile(pathname, filename));
figure('Name', 'Image Color Picker');
imshow(img);
title('Click on the image to pick 7 colors');
hold on;

% Preallocate storage for RGB values
num_colors = 7;
rgb_values = zeros(num_colors, 3, 'uint8');

% Pick 7 colors
for i = 1:num_colors
    [x, y, button] = ginput(1);

    % Handle cancel or wrong click
    if isempty(x) || button ~= 1
        disp('Color picking interrupted.');
        return;
    end

    % Convert and bound pixel location
    x = max(min(round(x), size(img,2)), 1);
    y = max(min(round(y), size(img,1)), 1);

    % Get RGB value at (x,y)
    color = squeeze(img(y, x, :));
    rgb_values(i, :) = color';

    % Show marker on image
    plot(x, y, 'ro', 'MarkerSize', 10, 'LineWidth', 2);

    % Display picked color
    fprintf('Color %d at (%d, %d): R=%d, G=%d, B=%d\n', ...
        i, x, y, color(1), color(2), color(3));
end

% Display all selected colors in a single figure
figure('Name', 'Selected Colors');
color_blocks = uint8(zeros(100, num_colors*100, 3));
for i = 1:num_colors
    for c = 1:3
        color_blocks(:, (i-1)*100+1:i*100, c) = rgb_values(i, c);
    end
end
imshow(color_blocks);
title('Selected Colors');

% Optional: Display RGB table
disp('--- Final RGB Values ---');
disp(array2table(rgb_values, 'VariableNames', {'R','G','B'}));