
function [P,An] = fun_V(A,d,dphi,mode,wavelength)

%PCTOA算法

%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    dm = mean(d);
    Pm = mean(A);

    if mode == 3
        ddd21 = -dphi(2)*wavelength/2/pi + d(1)-d(2);
        ddd31 = -dphi(3)*wavelength/2/pi + d(1)-d(3);
        e11 = d(1)+ 0;
        e21 = d(2)+ddd21;
        e31 = d(3)+ddd31;
        M = [-2*A,ones(3,1)];
        N = [e11 e21 e31]'.^2- sum((A.^2)')';
        % X = (M'*M)\M'*N;
        X = pinv(M'*M)*M'*N;
        P = X(1:3);
        [p,~] = fun_III(A,d,dphi,mode,wavelength);
        P(3) = p(3);
        
    else
        ddd21 = -dphi(2)*wavelength/2/pi + d(1)-d(2);
        ddd31 = -dphi(3)*wavelength/2/pi + d(1)-d(3);
        ddd41 = -dphi(4)*wavelength/2/pi + d(1)-d(4);
        e11 = d(1)+ 0;
        e21 = d(2)+ddd21;
        e31 = d(3)+ddd31;
        e41 = d(4)+ddd41;

        M = [-2*A,ones(4,1)]; 
        N = [e11 e21 e31 e41]'.^2- sum((A.^2)')';
%         X = (M'*M)\M'*N;
        X = pinv(M'*M)*M'*N;
        P = X(1:3);
        if mode == 4
            [p,~] = fun_III(A,d,dphi,mode,wavelength);
        else
            [p,~] = fun_I(A,d,dphi,mode,wavelength);
        end
        P(3) = p(3);
    end
    v = P'-Pm;
    azimuth_deg = atan2d(v(2), v(1));  % 方位角（-180°~180°）
    elevation_deg = asind(v(3) / norm(v)); % 仰角（-90°~90°）
    An = [azimuth_deg,elevation_deg,norm(v)];


end


