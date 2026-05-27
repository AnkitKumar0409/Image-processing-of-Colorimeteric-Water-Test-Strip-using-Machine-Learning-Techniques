clc;
clear;

% Step 1: Load the image
[filename, pathname] = uigetfile({'*.jpg;*.png;*.bmp'}, 'Select the color test strip image');
if isequal(filename, 0)
    disp('No image selected. Exiting...');
    return;
end
img = imread(fullfile(pathname, filename));
imshow(img);
title('Select 7 color squares from Carbonates to Nitrites');

% Define parameter names
parameters = {'Carbonates', 'pH', 'Hardness', 'Total Chlorine', ...
              'Free Chlorine', 'Nitrates', 'Nitrites'};

% Define reference values (ppm or pH)
referenceValues = {
    [0, 40, 80, 120, 180, 300];       
    [6.2, 6.8, 7.2, 7.6, 7.8, 8.4];   
    [0, 50, 100, 250, 500, 1000];     
    [0, 0.5, 1, 3, 5, 10];            
    [0, 1, 3, 5, 10, 20];             
    [0, 10, 25, 50, 100, 250];        
    [0, 1, 5, 10];                    
};

% Define corresponding RGB reference values
referenceRGBs = {
    [186.89 171.35 83.87; 165.20 172.60 108.89; 129.55 150.09 86.47;
     96.35 128.06 77.22; 52.97 87.72 59.22; 30.61 52.81 39.98];
    
    [164, 138, 54; 204, 172, 97; 193, 152, 86;
     180, 122, 85; 151, 83, 60; 135, 63, 51];
    
    [52.88 82.79 114.62; 83.80 111.79 159.63; 98.85 120.76 170.24;
     85.64 87.86 135.17; 66.54 58.11 101.58; 61.40 45.07 76.17];
    
    [178.19 187.54 164.68; 187.31 204.77 189.76; 191.46 214.76 197.11;
     146.04 180.16 162.51; 89.06 129.32 120.26; 59.45 99.68 98.70];
    
    [179.05 186.28 194.11; 166.75 193.49 201.30; 153.33 190.51 202.94;
     128.13 171.03 186.95; 76.32 123.15 144.34; 54.55 96.33 115.14];
    
    [122.26 157.01 171.31; 127.18 147.71 172.78; 131.36 131.14 164.94;
     144.37 115.22 155.17; 153.20 103.82 153.35; 154.95 81.81 138.06];
    
    [120.86 157.09 168.21; 126.44 146.58 170.07; 134.16 119.73 155.98;
     144.31 99.11 143.07];
};

% Step 2: Select 7 square regions
numParams = length(parameters);
avgRGBs = zeros(numParams, 3);

disp('Please select 7 rectangular regions, one for each parameter in order.');
for i = 1:numParams
    fprintf('Select region for %s...\n', parameters{i});
    rect = getrect; % [x, y, width, height]
    
    % Crop and get average RGB of selected region
    subImg = imcrop(img, rect);
    avgRGB = mean(reshape(double(subImg), [], 3), 1);
    avgRGBs(i, :) = avgRGB;
end

% Step 3: Match average RGBs with reference RGBs
matchedValues = zeros(1, numParams);
matchedIndices = zeros(1, numParams);
minDistances = zeros(1, numParams);

for i = 1:numParams
    refRGB = double(referenceRGBs{i});     
    givenRGB = avgRGBs(i, :);             
    
    dists = sqrt(sum((refRGB - givenRGB).^2, 2)); 
    [minDist, idx] = min(dists);
    
    matchedIndices(i) = idx;
    matchedValues(i) = referenceValues{i}(idx);
    minDistances(i) = minDist;
end

% Step 4: Display Results
fprintf('\nMatched Parameter Values from Image Selections:\n');
fprintf('-----------------------------------------------------\n');
for i = 1:numParams
    fprintf('%-15s: %6.2f (Index: %d, Distance: %.2f)\n', ...
        parameters{i}, matchedValues(i), matchedIndices(i), minDistances(i));
end