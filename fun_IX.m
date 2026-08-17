
function [P,An] = fun_IX(A,d1,dphi1,mode,wavelength)

%TOA/AOA_FCNN
%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形


    % 计算输入
    Pm = mean(A);
    n = height(d1);
    angle = zeros(n,2+3);
    for i = 1:n
        d = d1(i,:);
        dphi = dphi1(i,:)*pi/180;
        angle(i,1:2) = caculate_FCNN_input(A,d,dphi,mode,wavelength)*180/pi;
        angle(i,3:5) = Pm;
    end
    input = [mean(d')',angle]';
    load("FCNN_9C_TOA_AOA.mat");
    P = FCNN_9C_TOA_AOA(input);
    v = P-Pm;
    azimuth_deg = atan2d(v(2), v(1));  % 方位角（-180°~180°）
    elevation_deg = asind(v(3) / norm(v)); % 仰角（-90°~90°）
    An = [azimuth_deg,elevation_deg,norm(v)];


end


