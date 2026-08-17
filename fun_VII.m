
function [P,An] = fun_VII(A,h,dphi,mode,wavelength,limit)

%heght AGDOA
%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    Pm = mean(A);
    if mode == 1 || mode == 2 
        [~,~,angle]  = fun_II(A,h,dphi,mode,wavelength);
    else
        [~,~,angle]  = fun_IV(A,h,dphi,mode,wavelength);
    end
    angle = angle/180*pi;
    % limit = [35,30,0.01,1];
    % limit = [18.95,26.21,90,1];%真实实验时使用
    % limit = [18.95,26.21,120,1];%真实实验时使用
    if mode == 3
        P = Pm + [h*tan(angle(1)),h*tan(angle(2)),h];
        dphi12 = (norm(P-A(1,:))-norm(P-A(2,:)))/2/pi*wavelength;
        dphi13 = (norm(P-A(1,:))-norm(P-A(3,:)))/2/pi*wavelength;
        dphi23 = (norm(P-A(2,:))-norm(P-A(3,:)))/2/pi*wavelength;
        kjk = [1 1 1]*100;
        f3 = sum(kjk.*[dphi(2)-dphi12,dphi(3)-dphi13,(dphi(3)-dphi(2))-dphi23].^2);
        step = pi/180*0.1;
        i = 0;
        while f3 > limit(mode) && i < 1000
            dfda1 = sum(-4*pi*h/wavelength*kjk/(cos(angle(1))^2) .*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,(dphi(3)-dphi(2))-dphi23].*...
                    [(P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(2,1))/norm(P-A(2,:)),...
                     (P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(3,1))/norm(P-A(3,:)),...
                     (P(1)-A(2,1))/norm(P-A(2,:))-(P(1)-A(3,1))/norm(P-A(3,:))] );
            dfda2 = sum(-4*pi*h/wavelength*kjk/(cos(angle(2))^2) .*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,(dphi(3)-dphi(2))-dphi23].*...
                    [(P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(2,2))/norm(P-A(2,:)),...
                     (P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(3,2))/norm(P-A(3,:)),...
                     (P(2)-A(2,2))/norm(P-A(2,:))-(P(2)-A(3,2))/norm(P-A(3,:))] );
            df = [dfda1 dfda2];
            angle_new = angle-step*df/norm(df);
            P_new = Pm + [h*tan(angle_new(1)),h*tan(angle_new(2)),h];
            dphi12_new = (norm(P_new-A(1,:))-norm(P_new-A(2,:)))/2/pi*wavelength;
            dphi13_new = (norm(P_new-A(1,:))-norm(P_new-A(3,:)))/2/pi*wavelength;
            dphi23_new = (norm(P_new-A(2,:))-norm(P_new-A(3,:)))/2/pi*wavelength;
            f3_new = sum(kjk.*[dphi(2)-dphi12_new,dphi(3)-dphi13_new,(dphi(3)-dphi(2))-dphi23_new].^2);
            if f3_new < f3
                angle = angle_new;
                P = P_new;
                dphi12 = dphi12_new;
                dphi13 = dphi13_new;
                dphi23 = dphi23_new;
                f3 = f3_new;
            else
                step = step/2;
            end
            i = i+1;
%             display([i,angle_new,P_new,step,f3]);
            
        end
        
    else
        P = Pm + [h*tan(angle(1)),h*tan(angle(2)),h];
        dphi12 = (norm(P-A(1,:))-norm(P-A(2,:)))/2/pi*wavelength;
        dphi13 = (norm(P-A(1,:))-norm(P-A(3,:)))/2/pi*wavelength;
        dphi14 = (norm(P-A(1,:))-norm(P-A(4,:)))/2/pi*wavelength;
        dphi23 = (norm(P-A(2,:))-norm(P-A(3,:)))/2/pi*wavelength;
        dphi24 = (norm(P-A(2,:))-norm(P-A(4,:)))/2/pi*wavelength;
        dphi34 = (norm(P-A(3,:))-norm(P-A(4,:)))/2/pi*wavelength;
        kjk = [1 1 1 1 1 1]*100;
        f3 = sum(kjk.*[dphi(2)-dphi12,dphi(3)-dphi13,dphi(4)-dphi14,(dphi(3)-dphi(2))-dphi23,(dphi(4)-dphi(2))-dphi24,(dphi(4)-dphi(3))-dphi34].^2);
        step = pi/180*0.1;
        i = 0;
        while f3 > limit(mode) && i < 1000
            dfda1 = sum(-4*pi*h/wavelength*kjk/(cos(angle(1))^2) .*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,dphi(4)-dphi14,(dphi(3)-dphi(2))-dphi23,(dphi(4)-dphi(2))-dphi24,(dphi(4)-dphi(3))-dphi34].*...
                    [(P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(2,1))/norm(P-A(2,:)),...
                     (P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(3,1))/norm(P-A(3,:)),...
                     (P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(4,1))/norm(P-A(4,:)),...
                     (P(1)-A(2,1))/norm(P-A(2,:))-(P(1)-A(3,1))/norm(P-A(3,:)),...
                     (P(1)-A(2,1))/norm(P-A(2,:))-(P(1)-A(4,1))/norm(P-A(4,:)),...
                     (P(1)-A(3,1))/norm(P-A(3,:))-(P(1)-A(4,1))/norm(P-A(4,:))] );
            dfda2 = sum(-4*pi*h/wavelength*kjk/(cos(angle(2))^2) .*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,dphi(4)-dphi14,(dphi(3)-dphi(2))-dphi23,(dphi(4)-dphi(2))-dphi24,(dphi(4)-dphi(3))-dphi34].*...
                    [(P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(2,2))/norm(P-A(2,:)),...
                     (P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(3,2))/norm(P-A(3,:)),...
                     (P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(4,2))/norm(P-A(4,:)),...
                     (P(2)-A(2,2))/norm(P-A(2,:))-(P(2)-A(3,2))/norm(P-A(3,:)),...
                     (P(2)-A(2,2))/norm(P-A(2,:))-(P(2)-A(4,2))/norm(P-A(4,:)),...
                     (P(2)-A(3,2))/norm(P-A(3,:))-(P(2)-A(4,2))/norm(P-A(4,:))] );
            df = [dfda1 dfda2];
            angle_new = angle-step*df/norm(df);
            P_new = Pm + [h*tan(angle_new(1)),h*tan(angle_new(2)),h];
            dphi12_new = (norm(P_new-A(1,:))-norm(P_new-A(2,:)))/2/pi*wavelength;
            dphi13_new = (norm(P_new-A(1,:))-norm(P_new-A(3,:)))/2/pi*wavelength;
            dphi14_new = (norm(P_new-A(1,:))-norm(P_new-A(4,:)))/2/pi*wavelength;
            dphi23_new = (norm(P_new-A(2,:))-norm(P_new-A(3,:)))/2/pi*wavelength;
            dphi24_new = (norm(P_new-A(2,:))-norm(P_new-A(4,:)))/2/pi*wavelength;
            dphi34_new = (norm(P_new-A(3,:))-norm(P_new-A(4,:)))/2/pi*wavelength;
            f3_new = sum(kjk.*[dphi(2)-dphi12_new,dphi(3)-dphi13_new,dphi(4)-dphi14_new,(dphi(3)-dphi(2))-dphi23_new,(dphi(4)-dphi(2))-dphi24_new,(dphi(4)-dphi(3))-dphi34_new].^2);
            if f3_new < f3
                angle = angle_new;
                P = P_new;
                dphi12 = dphi12_new;
                dphi13 = dphi13_new;
                dphi14 = dphi14_new;
                dphi23 = dphi23_new;
                dphi24 = dphi24_new;
                dphi34 = dphi34_new;
                f3 = f3_new;
            else
                step = step/2;
            end
            i = i+1;
%             display([i,angle_new,P_new,step,f3]);
            
        end

    end

    v = P-Pm;
    azimuth_deg = atan2d(v(2), v(1));  % 方位角（-180°~180°）
    elevation_deg = asind(v(3) / norm(v)); % 仰角（-90°~90°）
    An = [azimuth_deg,elevation_deg,norm(v)];

end


