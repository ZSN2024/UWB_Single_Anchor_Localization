
function [P,An] = f4_AOA_Height_GDOA(A,dphi,mode,wavelength,h)

%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    Pm = mean(A);

    if mode == 3
        theta12 = asin(dphi(2)*wavelength/2/pi/5);
        theta13 = asin(dphi(3)*wavelength/2/pi/5);
        theta23 = asin((dphi(3)-dphi(2))*wavelength/2/pi/5);
        theta = [theta12 theta13 theta23];
        P = Pm + [0 0 h];
        kjk = [1 1 1]*100;
        [a, b, d_theta, f2] = caculate_f2(P,A,kjk,theta,mode);
        step = 1;
        i = 0;
        while f2 > 0.1 && i < 10000
            dtheta12 = dtheta(a(1,:),b(1,:));
            dtheta13 = dtheta(a(2,:),b(2,:));
            dtheta23 = dtheta(a(3,:),b(3,:));
            dfdx = sum(2*kjk.*d_theta.*[dtheta12(1) dtheta13(1) dtheta23(1)]);
            dfdy = sum(2*kjk.*d_theta.*[dtheta12(2) dtheta13(2) dtheta23(2)]);
            dfdz = sum(2*kjk.*d_theta.*[dtheta12(3) dtheta13(3) dtheta23(3)]);
            df = [dfdx dfdy 0];
            P_new = P-step*df/norm(df);
            [a, b, d_theta, f2_new] = caculate_f2(P_new,A,kjk,theta,mode);
            if f2_new < f2
                P = P_new;
                f2 = f2_new;
            else
                step = step/2;
            end
            i = i+1;
%             display([i,P_new,step,f2]);
        end
        P1 = P-Pm;
        An = asin(P1(1)/norm(P1));
        An = [An,asin(P1(2)/norm(P1))]*180/pi;
    else
        theta12 = asin(dphi(2)*wavelength/2/pi/5);
        theta13 = asin(dphi(3)*wavelength/2/pi/5);
        theta14 = asin(dphi(4)*wavelength/2/pi/5);
        theta23 = asin((dphi(3)-dphi(2))*wavelength/2/pi/5);
        theta24 = asin((dphi(4)-dphi(2))*wavelength/2/pi/5);
        theta34 = asin((dphi(4)-dphi(3))*wavelength/2/pi/5);
        theta = [theta12 theta13 theta14 theta23 theta24 theta34];
        P = Pm + [0 0 h];
        kjk = [1 1 1 1 1 1]*100;
        [a, b, d_theta, f2] = caculate_f2(P,A,kjk,theta,mode);
        step = 1;
        i = 0;
        if mode==1
            limit = 40;
        elseif mode == 2
            limit = 100;
            elseif mode == 4
            limit = 100;
        end
        while f2 > limit && i < 10000
            dtheta12 = dtheta(a(1,:),b(1,:));
            dtheta13 = dtheta(a(2,:),b(2,:));
            dtheta14 = dtheta(a(3,:),b(3,:));
            dtheta23 = dtheta(a(4,:),b(4,:));
            dtheta24 = dtheta(a(5,:),b(5,:));
            dtheta34 = dtheta(a(6,:),b(6,:));
            dfdx = sum(2*kjk.*d_theta.*[dtheta12(1) dtheta13(1) dtheta14(1) dtheta23(1) dtheta24(1) dtheta34(1)]);
            dfdy = sum(2*kjk.*d_theta.*[dtheta12(2) dtheta13(2) dtheta14(2) dtheta23(2) dtheta24(2) dtheta34(2)]);
            dfdz = sum(2*kjk.*d_theta.*[dtheta12(3) dtheta13(3) dtheta14(3) dtheta23(3) dtheta24(3) dtheta34(3)]);
            df = [dfdx dfdy 0];
            P_new = P-step*df/norm(df);
            [a, b, d_theta, f2_new] = caculate_f2(P_new,A,kjk,theta,mode);
            if f2_new < f2
                P = P_new;
                f2 = f2_new;
            else
                step = step/2;
            end
            i = i+1;
%             display([i,P_new,step,f2]);
        end
        P1 = P-Pm;
        An = asin(P1(1)/norm(P1));
        An = [An,asin(P1(2)/norm(P1))]*180/pi;
    end
    
  

end


