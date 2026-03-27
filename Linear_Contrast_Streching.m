function Img_Out = Linear_Contrast_Streching(r1, s1, r2, s2, Image_In) 
%% 
%% 


Img=imread(Image_In, 'tif');


figure(1);
imshow(Img);
 %impixelinfo;

L=256;
alpha=s1/r1;
beta=(s2-s1)/(r2-r1);
gamma=(L-1-s2)/(L-1-r2);

[row,col]=size(Img);
Img_Out=zeros(row, col, 'uint8');

for i=1:row,
    for j=1:col,
        if Img(i,j) <= r1
            Img_Out(i,j)=alpha*Img(i,j);
        elseif Img(i,j) <= r2 & Img(i,j) > r1 
             Img_Out(i,j)=beta*Img(i,j) + s1 - beta*r1;
        else
             Img_Out(i,j)=gamma*Img(i,j) + s2 - gamma*r2;
        end
    end;
end;


figure(2);
imshow(Img_Out, []);

pause();
return
