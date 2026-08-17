function x_est = pre_filter(x1,Q)

%     x1 = IMU_honor1(:,1);
    
    % 参数设置
    dt = 1;  % 时间步长
    A = 1;  % 状态转移矩阵
    B = 0;  % 控制输入矩阵
    H = 1;  % 观测矩阵
%     Q = 1e-7;  % 过程噪声协方差
    R = 1e-4;  % 观测噪声协方差
    
    % 初始值
    x = x1(1);  % 初始状态
    P = 1;  % 初始协方差
    
    % 模拟观测数据（实际状态为常值，但观测带有噪声）
    % true_value = 0.5;  % 实际状态值
    num_steps = length(x1);
    z = x1;  % 带噪声的观测值
    
    % 卡尔曼滤波
    x_est = zeros(num_steps,1);  % 用于存储估计值
    for k = 1:num_steps
        % 预测
        x_pred = A * x + B * 0;
        P_pred = A * P * A' + Q;
    
        % 更新
        K = P_pred * H' / (H * P_pred * H' + R);
        x = x_pred + K * (z(k) - H * x_pred);
        P = (1 - K * H) * P_pred;
    
        % 保存估计值
        x_est(k) = x;
    end
    

% limit = 2*10^(-5);  
limit = 0;
for i = 1:num_steps
   if abs(x_est(i)) < limit
       x_est(i) = 0;
   end
end
   

    % 绘图
    % figure;
    % plot(1:num_steps, z, 'r-+', 1:num_steps, x_est, 'b-', 'LineWidth', 1);
    % legend('观测值', '估计值');
    % title('卡尔曼滤波');
    % xlabel('时间步');
    % ylabel('状态值');



end
