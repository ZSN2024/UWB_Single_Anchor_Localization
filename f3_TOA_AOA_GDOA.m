
function P = f3_TOA_AOA_GDOA(A,d,dphi,mode,wavelength)

%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    dm = mean(d);
    Pm = mean(A);

    if mode == 3
        theta12 = asin(dphi(2)*wavelength/2/pi/5);
        theta13 = asin(dphi(3)*wavelength/2/pi/5);
        theta23 = asin((dphi(3)-dphi(2))*wavelength/2/pi/5);
        theta = [theta12 theta13 theta23];
        P = Pm + [0 0 dm];
        ki = [1 1 1];
        kjk = [1 1 1]*100;
        [dd, a, b, d_theta, f1] = caculate_f1(P,A,d,ki,kjk,theta,mode);
        step = 1;
        i = 0;
        while f1 > 25 && i < 10000
            dtheta12 = dtheta(a(1,:),b(1,:));
            dtheta13 = dtheta(a(2,:),b(2,:));
            dtheta23 = dtheta(a(3,:),b(3,:));
            dfdx = sum(2*ki.*dd.*[(P(1)-A(1,1))/norm(P-A(1,:)) (P(1)-A(2,1))/norm(P-A(2,:)) (P(1)-A(3,1))/norm(P-A(3,:))]) + ...
                   sum(2*kjk.*d_theta.*[dtheta12(1) dtheta13(1) dtheta23(1)]);
            dfdy = sum(2*ki.*dd.*[(P(2)-A(1,3))/norm(P-A(1,:)) (P(2)-A(2,2))/norm(P-A(2,:)) (P(2)-A(3,2))/norm(P-A(3,:))]) + ...
                   sum(2*kjk.*d_theta.*[dtheta12(2) dtheta13(2) dtheta23(2)]);
            dfdz = sum(2*ki.*dd.*[(P(3)-A(1,3))/norm(P-A(1,:)) (P(3)-A(2,3))/norm(P-A(2,:)) (P(3)-A(3,3))/norm(P-A(3,:))]) + ...
                   sum(2*kjk.*d_theta.*[dtheta12(3) dtheta13(3) dtheta23(3)]);
            df = [dfdx dfdy dfdz];
            P_new = P-step*df/norm(df);
            [dd, a, b, d_theta, f1_new] = caculate_f1(P_new,A,d,ki,kjk,theta,mode);
            if f1_new < f1
                P = P_new;
                f1 = f1_new;
            else
                step = step/2;
            end
            i = i+1;
%             display([i,P_new,step,f1]);
            P1 = P-Pm;
            An = asin(P1(1)/norm(P1));
            An = [An,asin(P1(2)/norm(P1))]*180/pi;
        end
    else
        theta12 = asin(dphi(2)*wavelength/2/pi/5);
        theta13 = asin(dphi(3)*wavelength/2/pi/5);
        theta23 = asin((dphi(3)-dphi(2))*wavelength/2/pi/5);
        theta14 = asin(dphi(4)*wavelength/2/pi/5);
        theta24 = asin((dphi(4)-dphi(2))*wavelength/2/pi/5);
        theta34 = asin((dphi(4)-dphi(3))*wavelength/2/pi/5);
        theta = [theta12 theta13 theta23 theta14 theta24 theta34];
        P = Pm + [0 0 dm];
        ki = [1 1 1 1];
        kjk = [1 1 1 1 1 1]*100;
        [dd, a, b, d_theta, f1] = caculate_f1(P,A,d,ki,kjk,theta,mode);
        step = 1;
        i = 0;
        while f1 > 0.07 && i < 10000
            dtheta12 = dtheta(a(1,:),b(1,:));
            dtheta13 = dtheta(a(2,:),b(2,:));
            dtheta14 = dtheta(a(3,:),b(3,:));
            dtheta23 = dtheta(a(4,:),b(4,:));
            dtheta24 = dtheta(a(5,:),b(5,:));
            dtheta34 = dtheta(a(6,:),b(6,:));

            dfdx = sum(2*ki.*dd.*[(P(1)-A(1,1))/norm(P-A(1,:)) (P(1)-A(2,1))/norm(P-A(2,:)) (P(1)-A(3,1))/norm(P-A(3,:)) (P(1)-A(4,1))/norm(P-A(4,:))]) + ...
                   sum(2*kjk.*d_theta.*[dtheta12(1) dtheta13(1) dtheta14(1) dtheta23(1) dtheta24(1) dtheta34(1)]);
            dfdy = sum(2*ki.*dd.*[(P(2)-A(1,3))/norm(P-A(1,:)) (P(2)-A(2,2))/norm(P-A(2,:)) (P(2)-A(3,2))/norm(P-A(3,:)) (P(2)-A(4,2))/norm(P-A(4,:))]) + ...
                   sum(2*kjk.*d_theta.*[dtheta12(2) dtheta13(2) dtheta14(2) dtheta23(2) dtheta24(2) dtheta34(2)]);
            dfdz = sum(2*ki.*dd.*[(P(3)-A(1,3))/norm(P-A(1,:)) (P(3)-A(2,3))/norm(P-A(2,:)) (P(3)-A(3,3))/norm(P-A(3,:)) (P(3)-A(4,3))/norm(P-A(4,:))]) + ...
                   sum(2*kjk.*d_theta.*[dtheta12(3) dtheta13(3) dtheta14(3) dtheta23(3) dtheta24(3) dtheta34(3)]);
            df = [dfdx dfdy dfdz];
            P_new = P-step*df/norm(df);
            [dd, a, b, d_theta, f1_new] = caculate_f1(P_new,A,d,ki,kjk,theta,mode);
            if f1_new < f1
                P = P_new;
                f1 = f1_new;
            else
                step = step/2;
            end
            i = i+1;
%             disp([i,',',P_new,',',step]);
            P1 = P-Pm;
            An = asin(P1(1)/norm(P1));
            An = [An,asin(P1(2)/norm(P1))]*180/pi;
        end
    end


    


end
