% Read the image
img = imread('newset_rowater1.jpg'); % <-- replace with your image file
figure, imshow(img);
title('Select 7 regions (use polygon tool), double-click to finish each region');

numRegions = 7; % number of regions to select
avgRGB = zeros(numRegions, 3); % to store mean RGB values
%% Polygon Selection tool
% 
% for k = 1:numRegions
%     % Let user draw polygon ROI
%     h = drawpolygon('LineWidth',1.5,'Color','r');
%     mask = createMask(h); % binary mask of selected region
% 
%     % Extract RGB channels
%     R = img(:,:,1);
%     G = img(:,:,2);
%     B = img(:,:,3);
% 
%     % Compute mean inside the mask
%     avgRGB(k,1) = mean(R(mask));
%     avgRGB(k,2) = mean(G(mask));
%     avgRGB(k,3) = mean(B(mask));
% 
%     fprintf('Region %d - Avg RGB = [%.2f, %.2f, %.2f]\n', ...
%         k, avgRGB(k,1), avgRGB(k,2), avgRGB(k,3));
% end
% 
% % Display all results
% disp('Average RGB values for each region:');
% disp(avgRGB);


%% Retangular selection tool

for k = 1:numRegions
    % Let user draw rectangle ROI
    h = drawrectangle('LineWidth',1.5,'Color','r');
    wait(h); % wait until user double-clicks inside the rectangle
    mask = createMask(h); % binary mask of selected rectangle
    
    % Extract RGB channels
    R = img(:,:,1);
    G = img(:,:,2);
    B = img(:,:,3);
    
    % Compute mean inside the mask
    avgRGB(k,1) = mean(R(mask));
    avgRGB(k,2) = mean(G(mask));
    avgRGB(k,3) = mean(B(mask));
    
    fprintf('Region %d - Avg RGB = [%.2f, %.2f, %.2f]\n', ...
        k, avgRGB(k,1), avgRGB(k,2), avgRGB(k,3));
end

% Display all results
disp('Average RGB values for each region:');
disp(avgRGB);