
function [P,An,data] = f6_P(A,d,dphi,mode,wavelength)

%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    dm = mean(d);
    Pm = mean(A);

    data = zeros(100000,12);
    if mode == 3
        ddd21 = -dphi(2)*wavelength/2/pi + d(1)-d(2);
        ddd31 = -dphi(3)*wavelength/2/pi + d(1)-d(3);
        e11 = d(1)+ 0;
        e21 = d(2)+ddd21;
        e31 = d(3)+ddd31;
        AA = [-2*A,-2*[e11 e21 e31]',ones(3,1)];
        B = [e11 e21 e31]'.^2- sum((A.^2)')';
        P = Pm + [0 0 dm];
        X = [P'; 0; norm(P)^2-0^2];
        k = [1 1 1];
        f4 = k(1)*(B(1)-AA(1,:)*X)^2 + k(2)*(B(2)-AA(2,:)*X)^2 + k(3)*(B(3)-AA(3,:)*X)^2;
%         f4 = k(1)*(B(1)-AA(1,:)*X)^2;
        step = 1*[1 1 0.4 0.4]';
        i = 0;
        %静态参数   f4 > 10 && i < 100000 && step(1) > 0.0005
        %动态参数   f4 > 10 && i < 100000 && step(1) > 0.0005
        while f4 > 10 && i < 100000 && step(1) > 0.0005         
            dfdx = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,1)+2*AA(1,5)*X(1))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,1)+2*AA(2,5)*X(1))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,1)+2*AA(3,5)*X(1));
            dfdy = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,2)+2*AA(1,5)*X(2))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,2)+2*AA(2,5)*X(2))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,2)+2*AA(3,5)*X(2));
            dfdz = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,3)+2*AA(1,5)*X(3))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,3)+2*AA(2,5)*X(3))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,3)+2*AA(3,5)*X(3));
            dfdd = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,4)-2*AA(1,5)*X(4))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,4)-2*AA(2,5)*X(4))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,4)-2*AA(3,5)*X(4));
            df = [dfdx; dfdy; dfdz; dfdd];
            X_new = X(1:4)-step.*df/norm(df);
            X_new = [X_new;X_new(1:3)'*X_new(1:3)-X_new(4)^2];
            f4_new = k(1)*(B(1)-AA(1,:)*X_new)^2 + k(2)*(B(2)-AA(2,:)*X_new)^2 + k(3)*(B(3)-AA(3,:)*X_new)^2;
            if f4_new >= f4
                X_new = X(1:4)-step.*df/norm(df)*100;%增加迭代速度
                X_new = [X_new;X_new(1:3)'*X_new(1:3)-X_new(4)^2];
                f4_new = k(1)*(B(1)-AA(1,:)*X_new)^2 + k(2)*(B(2)-AA(2,:)*X_new)^2 + k(3)*(B(3)-AA(3,:)*X_new)^2;
                step = step/1.2;
            end
            X = X_new;
            f4 = f4_new;
            i = i+1;
%             display([j,i,X_new',step',f4] );
            data(i,:) = [j,i,X_new',step',f4];
        end
        P = X(1:3)';
        P1 = P-Pm;
        An = asin(P1(1)/norm(P1));
        An = [An,asin(P1(2)/norm(P1))]*180/pi;
    else
        ddd21 = -dphi(2)*wavelength/2/pi + d(1)-d(2);
        ddd31 = -dphi(3)*wavelength/2/pi + d(1)-d(3);
        ddd41 = -dphi(4)*wavelength/2/pi + d(1)-d(4);
        e11 = d(1)+ 0;
        e21 = d(2)+ddd21;
        e31 = d(3)+ddd31;
        e41 = d(4)+ddd41;
        AA = [-2*A,-2*[e11 e21 e31 e41]',ones(4,1)];
        B = [e11 e21 e31 e41]'.^2- sum((A.^2)')';
        P = Pm + [0 0 dm];
        X = [P'; 0; norm(P)^2-0^2];
        k = [1 1 1 1];
        f4 = k(1)*(B(1)-AA(1,:)*X)^2 + k(2)*(B(2)-AA(2,:)*X)^2 + k(3)*(B(3)-AA(3,:)*X)^2 + k(4)*(B(4)-AA(4,:)*X)^2;
%         f4 = k(1)*(B(1)-AA(1,:)*X)^2;
        step = 1*[1 1 0.4 0.4]';
        i = 0;
        while f4 > 10 && i < 100000 && step(1) > 0.0005            
            dfdx = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,1)+2*AA(1,5)*X(1))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,1)+2*AA(2,5)*X(1))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,1)+2*AA(3,5)*X(1))  ...
                   -2*k(4)*(B(4)-AA(4,:)*X)* (AA(4,1)+2*AA(4,5)*X(1));
            dfdy = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,2)+2*AA(1,5)*X(2))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,2)+2*AA(2,5)*X(2))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,2)+2*AA(3,5)*X(2))  ...
                   -2*k(4)*(B(4)-AA(4,:)*X)* (AA(4,2)+2*AA(4,5)*X(2));
            dfdz = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,3)+2*AA(1,5)*X(3))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,3)+2*AA(2,5)*X(3))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,3)+2*AA(3,5)*X(3))  ...
                   -2*k(4)*(B(4)-AA(4,:)*X)* (AA(4,3)+2*AA(4,5)*X(3));
            dfdd = -2*k(1)*(B(1)-AA(1,:)*X)* (AA(1,4)-2*AA(1,5)*X(4))  ...
                   -2*k(2)*(B(2)-AA(2,:)*X)* (AA(2,4)-2*AA(2,5)*X(4))  ...
                   -2*k(3)*(B(3)-AA(3,:)*X)* (AA(3,4)-2*AA(3,5)*X(4))  ...
                   -2*k(4)*(B(4)-AA(4,:)*X)* (AA(4,4)-2*AA(4,5)*X(4));
            df = [dfdx; dfdy; dfdz; dfdd];
            X_new = X(1:4)-step.*df/norm(df);
            X_new = [X_new;X_new(1:3)'*X_new(1:3)-X_new(4)^2];
            f4_new = k(1)*(B(1)-AA(1,:)*X_new)^2 + k(2)*(B(2)-AA(2,:)*X_new)^2 + k(3)*(B(3)-AA(3,:)*X_new)^2 + k(4)*(B(4)-AA(4,:)*X_new)^2;
            if f4_new >= f4
                X_new = X(1:4)-step.*df/norm(df)*100;%增加迭代速度
                X_new = [X_new;X_new(1:3)'*X_new(1:3)-X_new(4)^2];
                f4_new = k(1)*(B(1)-AA(1,:)*X_new)^2 + k(2)*(B(2)-AA(2,:)*X_new)^2 + k(3)*(B(3)-AA(3,:)*X_new)^2 + k(4)*(B(4)-AA(4,:)*X_new)^2;
                step = step/1.2;
            end
            X = X_new;
            f4 = f4_new;
            i = i+1;
%             display([j,i,X_new',step',f4] );
        end
        P = X(1:3)';
        P1 = P-Pm;
        An = asin(P1(1)/norm(P1));
        An = [An,asin(P1(2)/norm(P1))]*180/pi;
    end


    


end


