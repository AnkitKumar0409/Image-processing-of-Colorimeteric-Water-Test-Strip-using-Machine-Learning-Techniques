% automaticStripDetector_manual.m
% Detect median RGB of 7 coloured patches on a vertical strip (manual crop)

clc; clear; close all;

%% 1) Load the image
I  = imread('cropped Tap water.jpg');   % change filename if needed

figure; imshow(I);
title('Draw a rectangle around the test strip, then double-click inside it');

% Manually crop the strip
ROI = imcrop(I);   % you drag a box around the vertical strip
close;

% Convert to HSV
ROIh = rgb2hsv(ROI);
S2 = ROIh(:,:,2); V2 = ROIh(:,:,3);

%% 2) Detect non-white rows (coloured pads)
whiteLike = (S2<0.12 & V2>0.75);
rowWhiteness = mean(whiteLike, 2);
isColoredRow = rowWhiteness < 0.60;
isColoredRow = imclose(isColoredRow, ones(9,1));

% Find contiguous runs of coloured rows
d = diff([0; isColoredRow; 0]);
starts = find(d==1);
ends   = find(d==-1) - 1;

% Merge close runs
mergedStarts = []; mergedEnds = [];
for k = 1:numel(starts)
    if isempty(mergedStarts)
        mergedStarts(end+1) = starts(k);
        mergedEnds(end+1)   = ends(k);
    else
        if starts(k) - mergedEnds(end) <= 20
            mergedEnds(end) = ends(k);
        else
            mergedStarts(end+1) = starts(k);
            mergedEnds(end+1)   = ends(k);
        end
    end
end
starts = mergedStarts; ends = mergedEnds;

% Remove tiny runs
lens = ends - starts + 1;
keep = lens > 30;
starts = starts(keep); ends = ends(keep); lens = lens(keep);

% Keep only top 7 pads if more detected
if numel(starts) > 7
    [~,ord] = maxk(lens, 7);
    starts = starts(ord); ends = ends(ord);
    [starts,ord2] = sort(starts); ends = ends(ord(ord2));
end

%% 3) Measure RGB for each pad
RGB = zeros(numel(starts),3);
for i = 1:numel(starts)
    r = starts(i):ends(i);
    seg  = ROI(r,:,:);
    segH = rgb2hsv(seg);
    mask = ~(segH(:,:,2)<0.12 & segH(:,:,3)>0.75) & segH(:,:,3)>0.20;
    for c = 1:3
        ch = double(seg(:,:,c));
        vals = ch(mask);
        if isempty(vals), vals = ch(:); end
        RGB(i,c) = median(vals);
    end
end
RGB = round(RGB);   % convert to integer 0–255

%% 4) Show result
figure; imshow(ROI); hold on;
yy = (starts + ends)/2;
for i = 1:numel(yy)
    text(5, yy(i), sprintf('%d: [%d %d %d]', i, RGB(i,1), RGB(i,2), RGB(i,3)), ...
        'Color','w','FontSize',10,'FontWeight','bold','BackgroundColor','k');
end

disp('Detected patch RGB values (0–255):');
disp(RGB);
