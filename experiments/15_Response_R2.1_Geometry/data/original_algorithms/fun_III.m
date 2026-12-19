
function [P,An,angle] = fun_III(A,d,dphi,mode,wavelength)

%mode: 1 rectangular 2x2; 2 right-angle; 3 equilateral triangle; 4 irregular quadrilateral

    dm = mean(d);
    Pm = mean(A);
    if length(dphi)==3
        dphi = [dphi,dphi(3)-dphi(2)];
    else
        dphi = [dphi,dphi(3)-dphi(2),dphi(4)-dphi(2),dphi(4)-dphi(3)];
    end

    if mode==1 
        t = dphi*wavelength/2/pi/5;
        t = min(max(t,-1),1);
        theta = asin(t);
        theta = pi/2-theta;
        AA = [A(2,1:2)-A(1,1:2); A(3,1:2)-A(1,1:2); A(4,1:2)-A(1,1:2)];
        BB = [cos(theta(2))*norm(AA(1,:));cos(theta(3))*norm(AA(2,:));cos(theta(4))*norm(AA(3,:))];
        xx = inv(AA'*AA)*AA'*BB;
        alpha = asin(xx(1));
        beta = asin(xx(2));
        P = [xx(1),xx(2),cos(alpha)*cos(beta)]*dm+Pm;  

    elseif mode == 2
        t = dphi*wavelength/2/pi/5;
        t = min(max(t,-1),1);
        theta = asin(t);
        theta = pi/2-theta;
        AA = [A(2,1:2)-A(1,1:2); A(3,1:2)-A(1,1:2); A(4,1:2)-A(1,1:2)];
        BB = [cos(theta(2))*norm(AA(1,:));cos(theta(3))*norm(AA(2,:));cos(theta(4))*norm(AA(3,:))];
        xx = inv(AA'*AA)*AA'*BB;
        alpha = asin(xx(1));
        beta = asin(xx(2));
        P = [xx(1),xx(2),cos(alpha)*cos(beta)]*dm+Pm;  


    elseif mode == 3
        t = dphi*wavelength/2/pi/5;
        t = min(max(t,-1),1);
        theta = asin(t);
        theta = pi/2-theta;
        AA = [A(2,1:2)-A(1,1:2); A(3,1:2)-A(1,1:2); A(3,1:2)-A(2,1:2)];
        BB = [cos(theta(2))*norm(AA(1,:));cos(theta(3))*norm(AA(2,:));cos(theta(4))*norm(AA(3,:))];
        xx = inv(AA'*AA)*AA'*BB;
        alpha = asin(xx(1));
        beta = asin(xx(2));
        P = [xx(1),xx(2),cos(alpha)*cos(beta)]*dm+Pm;  
        
    elseif mode == 4
        t = dphi*wavelength/2/pi/5;
        t = min(max(t,-1),1);
        theta = asin(t);
        theta = pi/2-theta;
%         AA = [A(2,1:2)-A(1,1:2); A(3,1:2)-A(1,1:2); A(4,1:2)-A(1,1:2); A(3,1:2)-A(2,1:2); A(4,1:2)-A(2,1:2); A(4,1:2)-A(3,1:2)];
%         BB = [cos(theta(2))*norm(AA(1,:));cos(theta(3))*norm(AA(2,:));cos(theta(4))*norm(AA(3,:));...
%               cos(theta(5))*norm(AA(4,:));cos(theta(6))*norm(AA(5,:));cos(theta(7))*norm(AA(6,:))];
        AA = [A(2,1:2)-A(1,1:2); A(3,1:2)-A(1,1:2); A(4,1:2)-A(1,1:2)];
        BB = [cos(theta(2))*norm(AA(1,:));cos(theta(3))*norm(AA(2,:));cos(theta(4))*norm(AA(3,:))];
        xx = inv(AA'*AA)*AA'*BB;
        alpha = asin(xx(1));
        beta = asin(xx(2));
        P = [xx(1),xx(2),cos(alpha)*cos(beta)]*dm+Pm;  

    end

    v = P-Pm;
    azimuth_deg = atan2d(v(2), v(1));  % Azimuth in degrees, [-180, 180]
    elevation_deg = asind(v(3) / norm(v)); % Elevation in degrees, [-90, 90]
    An = [azimuth_deg,elevation_deg,norm(v)];
    angle = [alpha,beta]*180/pi;
end


