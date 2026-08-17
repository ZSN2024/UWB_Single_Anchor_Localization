
function [P,An] = fun_VI(A,d,dphi,mode,wavelength,limit)
%TOA\AOA_AGDOA
%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形

    dm = mean(d);
    Pm = mean(A);
    if mode == 1 || mode == 2 
        [~,~,angle]  = fun_I(A,d,dphi,mode,wavelength);
    else
        [~,~,angle]  = fun_III(A,d,dphi,mode,wavelength);
    end
    angle = angle/180*pi;
    % limit = [10,10,10,10];

    if mode == 3
        % angle = [0,0]; 
        P = Pm + [dm*sin(angle(1)),dm*sin(angle(2)),dm*cos(angle(1))*cos(angle(2))];
        dphi12 = (norm(P-A(1,:))-norm(P-A(2,:)))/2/pi*wavelength;
        dphi13 = (norm(P-A(1,:))-norm(P-A(3,:)))/2/pi*wavelength;
        dphi23 = (norm(P-A(2,:))-norm(P-A(3,:)))/2/pi*wavelength;
        kjk = [1 1 1]*100;
        f3 = sum(kjk.*[dphi(2)-dphi12,dphi(3)-dphi13,(dphi(3)-dphi(2))-dphi23].^2);
        step = pi/180*0.1;
        i = 0;
        while f3 > limit(mode) && i < 10000
            dfda1 = sum(-4*pi/wavelength*kjk.*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,(dphi(3)-dphi(2))-dphi23].*...
                    [((P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(2,1))/norm(P-A(2,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(2,3))/norm(P-A(2,:)))*(-dm)*sin(angle(1))*cos(angle(2)),...
                     ((P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(3,1))/norm(P-A(3,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*sin(angle(1))*cos(angle(2)),...
                     ((P(1)-A(2,1))/norm(P-A(2,:))-(P(1)-A(3,1))/norm(P-A(3,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(2,3))/norm(P-A(2,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*sin(angle(1))*cos(angle(2))] );
            dfda2 = sum(-4*pi/wavelength*kjk.*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,(dphi(3)-dphi(2))-dphi23].*...
                    [((P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(2,2))/norm(P-A(2,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(2,3))/norm(P-A(2,:)))*(-dm)*cos(angle(1))*sin(angle(2)),...
                     ((P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(3,2))/norm(P-A(3,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*cos(angle(1))*sin(angle(2)),...
                     ((P(2)-A(2,2))/norm(P-A(2,:))-(P(2)-A(3,2))/norm(P-A(3,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(2,3))/norm(P-A(2,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*cos(angle(1))*sin(angle(2))] );
            df = [dfda1 dfda2];
            angle_new = angle-step*df/norm(df);
            P_new = Pm + [dm*sin(angle_new(1)),dm*sin(angle_new(2)),dm*cos(angle_new(1))*cos(angle_new(2))];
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
        % angle = [0,0]; 
        P = Pm + [dm*sin(angle(1)),dm*sin(angle(2)),dm*cos(angle(1))*cos(angle(2))];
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
        while f3 > limit(mode) && i < 10000
            dfda1 = sum(-4*pi/wavelength*kjk.*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,dphi(4)-dphi14,(dphi(3)-dphi(2))-dphi23,(dphi(4)-dphi(2))-dphi24,(dphi(4)-dphi(3))-dphi34].*...
                    [((P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(2,1))/norm(P-A(2,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(2,3))/norm(P-A(2,:)))*(-dm)*sin(angle(1))*cos(angle(2)),...
                     ((P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(3,1))/norm(P-A(3,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*sin(angle(1))*cos(angle(2)),...
                     ((P(1)-A(1,1))/norm(P-A(1,:))-(P(1)-A(4,1))/norm(P-A(4,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(4,3))/norm(P-A(4,:)))*(-dm)*sin(angle(1))*cos(angle(2)),...
                     ((P(1)-A(2,1))/norm(P-A(2,:))-(P(1)-A(3,1))/norm(P-A(3,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(2,3))/norm(P-A(2,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*sin(angle(1))*cos(angle(2)),...
                     ((P(1)-A(2,1))/norm(P-A(2,:))-(P(1)-A(4,1))/norm(P-A(4,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(2,3))/norm(P-A(2,:))-(P(3)-A(4,3))/norm(P-A(4,:)))*(-dm)*sin(angle(1))*cos(angle(2)),...
                     ((P(1)-A(3,1))/norm(P-A(3,:))-(P(1)-A(4,1))/norm(P-A(4,:)))*dm*cos(angle(1)) +...
                     ((P(3)-A(3,3))/norm(P-A(3,:))-(P(3)-A(4,3))/norm(P-A(4,:)))*(-dm)*sin(angle(1))*cos(angle(2))]);
            dfda2 = sum(-4*pi/wavelength*kjk.*...
                    [dphi(2)-dphi12,dphi(3)-dphi13,dphi(4)-dphi14,(dphi(3)-dphi(2))-dphi23,(dphi(4)-dphi(2))-dphi24,(dphi(4)-dphi(3))-dphi34].*...
                    [((P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(2,2))/norm(P-A(2,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(2,3))/norm(P-A(2,:)))*(-dm)*cos(angle(1))*sin(angle(2)),...
                     ((P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(3,2))/norm(P-A(3,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*cos(angle(1))*sin(angle(2)),...
                     ((P(2)-A(1,2))/norm(P-A(1,:))-(P(2)-A(4,2))/norm(P-A(4,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(1,3))/norm(P-A(1,:))-(P(3)-A(4,3))/norm(P-A(4,:)))*(-dm)*cos(angle(1))*sin(angle(2)),...
                     ((P(2)-A(2,2))/norm(P-A(2,:))-(P(2)-A(3,2))/norm(P-A(3,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(2,3))/norm(P-A(2,:))-(P(3)-A(3,3))/norm(P-A(3,:)))*(-dm)*cos(angle(1))*sin(angle(2)),...
                     ((P(2)-A(2,2))/norm(P-A(2,:))-(P(2)-A(4,2))/norm(P-A(4,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(2,3))/norm(P-A(2,:))-(P(3)-A(4,3))/norm(P-A(4,:)))*(-dm)*cos(angle(1))*sin(angle(2)),...
                     ((P(2)-A(3,2))/norm(P-A(3,:))-(P(2)-A(4,2))/norm(P-A(4,:)))*dm*cos(angle(2)) +...
                     ((P(3)-A(3,3))/norm(P-A(3,:))-(P(3)-A(4,3))/norm(P-A(4,:)))*(-dm)*cos(angle(1))*sin(angle(2))] );
            df = [dfda1 dfda2];
            angle_new = angle-step*df/norm(df);
            P_new = Pm + [dm*sin(angle_new(1)),dm*sin(angle_new(2)),dm*cos(angle_new(1))*cos(angle_new(2))];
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
