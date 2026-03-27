% clc; clear; close all;
I = imread("Test_Image_20.png");

% 
% Convert to grayscale if needed
if size(I, 3) == 3
    I= rgb2gray(I);
end
I = imadjust(I);
I = imgradient(I);

mask = edge(I,"canny");
imshow(mask);
% gmag = imgradient(I);
% figure;
% imshow(gmag,[]);
% L = watershed(gmag);
% Lrgb = label2rgb(L);
% se = strel("disk",20);
% Io = imopen(I,se);
% figure
% imshow(Io)
% title("Opening")
% 
% Io = imopen(I,se);
% Ie = imerode(I,se);
% Iobr = imreconstruct(Ie,I);
% Ioc = imclose(Io,se);
% figure 
% imshow(Ioc)
% title("Opening-Closing")
% 
% Iobrd = imdilate(Iobr,se);
% Iobrcbr = imreconstruct(imcomplement(Iobrd),imcomplement(Iobr));
% Iobrcbr = imcomplement(Iobrcbr);
% figure
% imshow(Iobrcbr)
% title("Opening-Closing by Reconstruction")
% 
% fgm = imregionalmax(Iobrcbr);
% figure
% imshow(fgm)
% title("Regional Maxima of Opening-Closing by Reconstruction")
