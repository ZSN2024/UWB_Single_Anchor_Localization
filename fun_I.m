
function [P,An,angle] = fun_I(A,d,dphi,mode,wavelength)

%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    dm = mean(d);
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
        P = Pm + [dm*sin(alpha) dm*sin(beta) dm*cos(alpha)*cos(beta)];

    elseif mode == 2
        alpha1 = asin(dphi(2)*wavelength/2/pi/5);
        alpha2 = asin((dphi(3)-dphi(2))*wavelength/2/pi/5);
        alpha = (alpha1+alpha2)/2;
        beta = asin(dphi(4)*wavelength/2/pi/5);
        P = Pm + [dm*sin(alpha) dm*sin(beta) dm*cos(alpha)*cos(beta)];

    end

    v = P-Pm;
    azimuth_deg = atan2d(v(2), v(1));  % 方位角（-180°~180°）
    elevation_deg = asind(v(3) / norm(v)); % 仰角（-90°~90°）
    An = [azimuth_deg,elevation_deg,norm(v)];
    angle = [alpha,beta]*180/pi;
end


