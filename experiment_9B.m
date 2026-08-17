
close all

%生成纯噪声特性

m = 1000;
n = 1;
dr = zeros(m,n);
Angle = zeros(m,n);

d = dr + normrnd(3, 10, m, n);%加高斯噪声
d = d + raylrnd(8, m, n)-3;%加重尾噪声
d = d + (90-Angle)/90*3;%加角度关联噪声
cup = rand(m,n);
cup(cup<=0.9) = 0;
cup(cup>0) = 1;
cup = normrnd(10, 30, m, n).*cup;
d = d + cup;%加NLOS噪声

%相位测量
dphir = zeros(m,n);%
dphi = dphir + normrnd(0, 6, m, n);%加高斯噪声
cup = rand(m,n);
cup(cup<=0.9) = 0;
cup(cup>0) = 1;
cup = normrnd(0, 18, m, n).*cup;
dphi = dphi + cup;%加大噪声


plot(1:m,dr,1:m,d);



figure
plot(1:m,dphir,1:m,dphi);


