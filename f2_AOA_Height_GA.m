
function [P,An] = f2_AOA_Height_GA(A,h,dphi,mode,wavelength)

%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    Pm = mean(A);

    if length(dphi)==3
        dphi = [dphi,dphi(3)-dphi(2)];
    else
        dphi = [dphi,dphi(3)-dphi(2),dphi(4)-dphi(2),dphi(4)-dphi(3)];
    end

    if mode==1 
        alpha1 = asin(dphi(2)*wavelength/2/pi/5);
        alpha2 = asin((dphi(4)-dphi(3))*wavelength/2/pi/5);
        alpha = (alpha1+alpha2)/2;
        beta1 = asin(dphi(3)*wavelength/2/pi/5);
        beta2 = asin((dphi(4)-dphi(2))*wavelength/2/pi/5);
        beta = (beta1+beta2)/2;
        P = Pm + [h*tan(alpha) h*tan(beta) h];
        An = [alpha,beta]*180/pi;
    elseif mode == 2
        alpha1 = asin(dphi(2)*wavelength/2/pi/5);
        alpha2 = asin((dphi(3)-dphi(2))*wavelength/2/pi/5);
        alpha = (alpha1+alpha2)/2;
        beta = asin(dphi(4)*wavelength/2/pi/5);
        P = Pm + [h*tan(alpha) h*tan(beta) h];
        An = [alpha,beta]*180/pi;
    elseif mode == 3
        theta = asin(dphi*wavelength/2/pi/5);
        theta = pi/2-theta;
        AA = [A(2,1:2)-A(1,1:2); A(3,1:2)-A(1,1:2); A(3,1:2)-A(2,1:2)];
        BB = [cos(theta(2))*norm(AA(1,:));cos(theta(3))*norm(AA(2,:));cos(theta(4))*norm(AA(3,:))];
        xx = inv(AA'*AA)*AA'*BB;
        alpha = asin(xx(1));
        beta = asin(xx(2));
        P = Pm + [h*tan(alpha) h*tan(beta) h];
        An = [alpha,beta]*180/pi;
    elseif mode == 4
        theta = asin(dphi*wavelength/2/pi/5);
        theta = pi/2-theta;
        AA = [A(2,1:2)-A(1,1:2); A(3,1:2)-A(1,1:2); A(4,1:2)-A(1,1:2)];
        BB = [cos(theta(2))*norm(AA(1,:));cos(theta(3))*norm(AA(2,:));cos(theta(4))*norm(AA(3,:))];
        xx = inv(AA'*AA)*AA'*BB;
        alpha = asin(xx(1));
        beta = asin(xx(2));
        P = Pm + [h*tan(alpha) h*tan(beta) h];
        An = [alpha,beta]*180/pi;
    end

end


