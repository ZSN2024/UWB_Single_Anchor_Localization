

theta = -pi/2:0.01:pi/2;

dphi = mod(2*pi*sin(theta)*4+pi,2*pi)-pi;

Dphi = dphi+2*pi*(-1);

theta1 = asin(Dphi/8/pi);

theta = rad2deg(theta);
dphi = rad2deg(dphi);
theta1 = rad2deg(theta1);

plot(theta, dphi,'r');
grid on 

hold on
plot(theta1,dphi,'b')

