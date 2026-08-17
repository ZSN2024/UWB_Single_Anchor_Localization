
%计算指标函数
function  [metrics,e1,eA] = caculate_metrics(P,Pr,An,Ar)
    
        %计算位置误差
        e = P - Pr;
        e1 = e'.^2;
        e1 = sqrt(sum(e1));

        %计算角度误差
        eA = An - Ar;
        eA1 = eA(:,1).^2;
        eA1 = sqrt((eA1));
        eA1(eA1>300) = 360 - eA1(eA1>300);
        eA1(eA1>100) = 180 - eA1(eA1>100);
        eA1 = abs(eA1);
        eA2 = eA(:,2).^2;
        eA2 = sqrt((eA2));
        eA2(eA2>300) = 360 - eA2(eA2>300);
        eA2(eA2>100) = 180 - eA2(eA2>100);
        eA2 = abs(eA2);
        eA3 = eA(:,3).^2;
        eA3 = sqrt((eA3));
        eA3(eA3>300) = 360 - eA3(eA3>300);
        eA3(eA3>100) = 180 - eA3(eA3>100);
        eA3 = abs(eA3);
        eA = [eA1,eA2,eA3];

        % RMSE 
        RMSE = mean(e1);
        RMSE_A1 = mean(eA1);
        RMSE_A2 = mean(eA2);
        RMSE_A3 = mean(eA3);
        
        % MAE 
        MAE = mean(mean(abs(e)));
        MAE_A1 = mean(mean(abs(eA1)));
        MAE_A2 = mean(mean(abs(eA2)));
        MAE_A3 = mean(mean(abs(eA3)));

        % STD
        STD = sqrt(mean((e1-RMSE).^2));
        STD_A1 = sqrt(mean((eA1-RMSE_A1).^2));
        STD_A2 = sqrt(mean((eA2-RMSE_A2).^2));
        STD_A3 = sqrt(mean((eA3-RMSE_A3).^2));

        % MAX 
        MAX = max(e1);
        MAX_A1 = max(eA1);
        MAX_A2 = max(eA2);
        MAX_A3 = max(eA3);
        
        %位置，距离，方位角，仰角
        metrics = [RMSE,MAE,STD,MAX, RMSE_A3,MAE_A3,STD_A3,MAX_A3, RMSE_A1,MAE_A1,STD_A1,MAX_A1, RMSE_A2,MAE_A2,STD_A2,MAX_A2];
end
