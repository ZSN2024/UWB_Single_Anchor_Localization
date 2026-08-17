
function [P,An] = fun_VIII(A,d,dphi,mode,wavelength,limit)

% 只有8还没有改三角形适配
%PCTOA_GDOA
%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    dm = mean(d);
    Pm = mean(A);
%     data = zeros(100000,12);
    

    if mode == 3
        ddd21 = -dphi(2)*wavelength/2/pi + d(1)-d(2);
        ddd31 = -dphi(3)*wavelength/2/pi + d(1)-d(3);
        e11 = d(1)+ 0;
        e21 = d(2)+ddd21;
        e31 = d(3)+ddd31;
        M = [-2*A,ones(3,1)];
        N = [e11 e21 e31]'.^2- sum((A.^2)')';
        % P = Pm + [0 0 dm];
        [P,~] = fun_V(A,d,dphi,mode,wavelength);
        P0 = P;
        X = [P; norm(P)^2];
        k = [1 1 1];
        f3 = k(1)*(N(1)-M(1,:)*X)^2 + k(2)*(N(2)-M(2,:)*X)^2 + k(3)*(N(3)-M(3,:)*X)^2;
        step = 1*[1 1 1]';
        i = 0;
        while f3 > limit(mode) && i < 1000 && step(1) > 0.01               
            dfdx = -2*k(1)*(N(1)-M(1,:)*X)* (M(1,1)+2*M(1,4)*X(1))  ...
                   -2*k(2)*(N(2)-M(2,:)*X)* (M(2,1)+2*M(2,4)*X(1))  ...
                   -2*k(3)*(N(3)-M(3,:)*X)* (M(3,1)+2*M(3,4)*X(1));
            dfdy = -2*k(1)*(N(1)-M(1,:)*X)* (M(1,2)+2*M(1,4)*X(2))  ...
                   -2*k(2)*(N(2)-M(2,:)*X)* (M(2,2)+2*M(2,4)*X(2))  ...
                   -2*k(3)*(N(3)-M(3,:)*X)* (M(3,2)+2*M(3,4)*X(2));
            dfdz = -2*k(1)*(N(1)-M(1,:)*X)* (M(1,3)+2*M(1,4)*X(3))  ...
                   -2*k(2)*(N(2)-M(2,:)*X)* (M(2,3)+2*M(2,4)*X(3))  ...
                   -2*k(3)*(N(3)-M(3,:)*X)* (M(3,3)+2*M(3,4)*X(3));
            df = [dfdx; dfdy; dfdz];
            X_new = X(1:3)-step.*df/norm(df);
            X_new = [X_new;norm(X_new)^2];
            f3_new = k(1)*(N(1)-M(1,:)*X_new)^2 + k(2)*(N(2)-M(2,:)*X_new)^2 + k(3)*(N(3)-M(3,:)*X_new)^2;
            if f3_new < f3
                X = X_new;
                f3 = f3_new;
            else
                step = step/2;
            end
            i = i+1;
%             display([j,i,X_new',step',f4] );
        end
        P = X(1:3)';
        % P(1:2) = P0(1:2);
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
        [P,~] = fun_V(A,d,dphi,mode,wavelength);
        X = [P; norm(P)^2];
        k = [1 1 1 1];
        f3 = k(1)*(N(1)-M(1,:)*X)^2 + k(2)*(N(2)-M(2,:)*X)^2 + k(3)*(N(3)-M(3,:)*X)^2 + k(4)*(N(4)-M(4,:)*X)^2;
        step = 1*[1 1 1]';
        i = 0;
        while f3 > limit(mode) && i < 1000 && step(1) > 0.01            
            dfdx = -2*k(1)*(N(1)-M(1,:)*X)* (M(1,1)+2*M(1,4)*X(1))  ...
                   -2*k(2)*(N(2)-M(2,:)*X)* (M(2,1)+2*M(2,4)*X(1))  ...
                   -2*k(3)*(N(3)-M(3,:)*X)* (M(3,1)+2*M(3,4)*X(1));
            dfdy = -2*k(1)*(N(1)-M(1,:)*X)* (M(1,2)+2*M(1,4)*X(2))  ...
                   -2*k(2)*(N(2)-M(2,:)*X)* (M(2,2)+2*M(2,4)*X(2))  ...
                   -2*k(3)*(N(3)-M(3,:)*X)* (M(3,2)+2*M(3,4)*X(2));
            dfdz = -2*k(1)*(N(1)-M(1,:)*X)* (M(1,3)+2*M(1,4)*X(3))  ...
                   -2*k(2)*(N(2)-M(2,:)*X)* (M(2,3)+2*M(2,4)*X(3))  ...
                   -2*k(3)*(N(3)-M(3,:)*X)* (M(3,3)+2*M(3,4)*X(3));
            df = [dfdx; dfdy; dfdz];
            X_new = X(1:3)-step.*df/norm(df);
            X_new = [X_new;norm(X_new)^2];
            f3_new = k(1)*(N(1)-M(1,:)*X_new)^2 + k(2)*(N(2)-M(2,:)*X_new)^2 + k(3)*(N(3)-M(3,:)*X_new)^2 + k(4)*(N(4)-M(4,:)*X_new)^2;
            if f3_new < f3
                X = X_new;
                f3 = f3_new;
            else
                step = step/2;
            end
            i = i+1;
%             display([j,i,X_new',step',f4] );
        end
        P = X(1:3)';
        
    end
    v = P-Pm;
    azimuth_deg = atan2d(v(2), v(1));  % 方位角（-180°~180°）
    elevation_deg = asind(v(3) / norm(v)); % 仰角（-90°~90°）
    An = [azimuth_deg,elevation_deg,norm(v)];


end


