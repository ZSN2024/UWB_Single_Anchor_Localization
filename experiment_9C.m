
%矩形阵列实验

close all

%加载数据

clear
load measurement_simulation_data.mat
h = 250;
wavelength = 6;
A = A1;
mode = 1;

%数据预处理
d1(:,1) = pre_filter(d1(:,1),10e-7);
d1(:,2) = pre_filter(d1(:,2),10e-7);
d1(:,3) = pre_filter(d1(:,3),10e-7);
d1(:,4) = pre_filter(d1(:,4),10e-7);

dphi1(:,1) = pre_filter(dphi1(:,1),10e-7);
dphi1(:,2) = pre_filter(dphi1(:,2),10e-7);
dphi1(:,3) = pre_filter(dphi1(:,3),10e-7);
dphi1(:,4) = pre_filter(dphi1(:,4),10e-7);

%% 计算估计位置(一共6种算法)
% n = height(Pr)/5;
m = 1;
n = 500;
P = zeros(n,3*6); 
An = zeros(n,3*6); 
tic; % 启动计时器1
for i = m:n
%     disp([i]);
    d = d1(i,:);
    dphi = dphi1(i,:)*pi/180;
    [P(i,1:3),An(i,1:3)] = fun_I(A,d,dphi,mode,wavelength);
end
elapsedTime = toc; % 停止计时器并获取时间1

tic; % 启动计时器1
for i = m:n
%     disp([i]);
    d = d1(i,:);
    dphi = dphi1(i,:)*pi/180;
    [P(i,4:6),An(i,4:6)]  = fun_III(A,d,dphi,mode,wavelength);
end
elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1

for i = m:n
% %     disp([i]);
    d = d1(i,:);
    dphi = dphi1(i,:)*pi/180;
    [P(i,7:9),An(i,7:9)] = fun_V(A,d,dphi,mode,wavelength);
end
elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1

limit_VI = [1,1,1,1]*1;
tic; % 启动计时器1
for i = m:n
%     disp([i]);
    d = d1(i,:);
    dphi = dphi1(i,:)*pi/180;
    [P(i,10:12),An(i,10:12)]  = fun_VI(A,d,dphi,mode,wavelength,limit_VI);
end
elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1

limit_VIII = [1,1,1,1]*1.2*10e5;
tic; % 启动计时器1
for i = m:n
%     disp([i]);
    d = d1(i,:);
    dphi = dphi1(i,:)*pi/180;
    [P(i,13:15),An(i,13:15)]  = fun_VIII(A,d,dphi,mode,wavelength,limit_VIII);
end
elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1



%数据后处理
for i =1:15
    P(:,i) = pre_filter(P(:,i),10e-2);
end

%% 计算误差
Pr = Pr(m:n,:);
Pm = mean(A);
Ar = zeros(height(Pr),3);
for i = 1:height(Pr)
    vr = Pr(i,:)-Pm;
    azimuth_degr = atan2d(vr(2), vr(1));  % 方位角（-180°~180°）
    elevation_degr = asind(vr(3) / norm(vr)); % 仰角（-90°~90°）
    Ar(i,:) = [azimuth_degr,elevation_degr,norm(vr)];
end

t = 1:3;
[metrics1,e1,eA1] = caculate_metrics(P(m:n,t),Pr,An(m:n,t),Ar);
t=t+3;
[metrics2,e2,eA2] = caculate_metrics(P(m:n,t),Pr,An(m:n,t),Ar);
t=t+3;
[metrics3,e3,eA3] = caculate_metrics(P(m:n,t),Pr,An(m:n,t),Ar);
t=t+3;
[metrics4,e4,eA4] = caculate_metrics(P(m:n,t),Pr,An(m:n,t),Ar);
t=t+3;
[metrics5,e5,eA5] = caculate_metrics(P(m:n,t),Pr,An(m:n,t),Ar);
t=t+3;


%% 画图

% 常用的11种配色（RGB格式）
colors = [
    0.1216 0.4667 0.7059; % 深蓝
    1.0000 0.4980 0.0549; % 橙
    0.1725 0.6275 0.1725; % 绿
    0.7373 0.7412 0.1333; % 橄榄
    0.8392 0.1529 0.1569; % 红
    0.8902 0.4667 0.7608; % 粉
    0.4980 0.4980 0.4980; % 灰
    0.5490 0.3373 0.2941; % 棕
    0.5804 0.4039 0.7412; % 紫
    0.0902 0.7451 0.8118; % 青
    0 0 0                % 黑
];

figure
line_w = 1.5;
subplot(1,3,1)
plot3(P(m:n,1),P(m:n,2),P(m:n,3),"-", "LineWidth", line_w,Color=colors(1,:));hold on
plot3(P(m:n,4),P(m:n,5),P(m:n,6),"-", "LineWidth", line_w,Color=colors(2,:));hold on
plot3(P(m:n,7),P(m:n,8),P(m:n,9),"-", "LineWidth", line_w,Color=colors(3,:));hold on
plot3(P(m:n,10),P(m:n,11),P(m:n,12),"-", "LineWidth", line_w,Color=colors(4,:));hold on
plot3(P(m:n,13),P(m:n,14),P(m:n,15),"-", "LineWidth", line_w,Color=colors(5,:));hold on
plot3(Pr(m:n,1),Pr(m:n,2),Pr(m:n,3),"k-", "LineWidth", line_w);hold on
plot3(A(:,1),A(:,2),A(:,3),"k.");
axis([-50 150 -50 250 -50 1100])
xlabel("X [cm]");
ylabel("Y [cm]");
zlabel("Z [cm]");
legend("(I)TOA/AOA\_RGA",'(III)TOA/AOA\_LA','(V)PCTOA',"(VI)TOA/AOA\_AGDOA","(VIII)PCTOA\_GDOA",'Ground\_Truth','Anchor');
title('Positioning trajectory');
grid on 
% axis equal
set(gca, 'ZDir', 'reverse');
set(gca, 'YDir', 'reverse');
view(20,30)

subplot(1,3,2)
% 准备数据（假设这些变量已存在）
data = [e1', e2', e3', e4', e5'];

% 使用短标签占位
shortLabels = {'1','2','3','4','5'};
boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');

% 定义要显示的长标签
longLabels = {
    "(I)",'(III)','(V)',"(VI)","(VIII)"
};

% 隐藏原始标签
set(gca, 'XTickLabel', {});

% 添加自定义标签（自动换行显示）
ax = gca;
yl = ylim;
labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置

len = [8,8,8,8,8,8];
for i = 1:length(longLabels)
    % 自动换行处理（每行最多20个字符）
    wrappedText = textwrap({longLabels{i}}, len(i));
    
    % 绘制多行文本
    text(i, labelYPos, wrappedText, ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', ...
        'FontSize', 10, ...
        'Interpreter', 'none');
end

% 美化图形
ylabel('RMSE [m]', 'FontSize', 10, 'FontWeight','normal');
grid on;
title("Box Plot of Errors");

% 设置箱线图颜色（使用不同颜色区分）
h = findobj(gca, 'Tag', 'Box');
for i = 1:length(h)
    patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+1,:), 'FaceAlpha', 0.5);
end

% 修改中位线颜色（例如黑色）
hline = findobj(gca, 'Tag', 'Median');
set(hline, 'Color', 'k', 'LineWidth', 2);


subplot(1,3,3)
dmr = sqrt(sum((Pr-Pm)'.^2));
plot(dmr,e1,"-", "LineWidth", line_w,Color=colors(1,:));hold on
plot(dmr,e2,"-", "LineWidth", line_w,Color=colors(2,:));hold on
plot(dmr,e3,"-", "LineWidth", line_w,Color=colors(3,:));hold on
plot(dmr,e4,"-", "LineWidth", line_w,Color=colors(4,:));hold on
plot(dmr,e5,"-", "LineWidth", line_w,Color=colors(5,:));hold on
xlabel("distance [cm]");
ylabel("error [cm]");
% legend("(I)TOA/AOA\_RGA",'(III)TOA/AOA\_LA','(V)PCTOA',"(VI)TOA/AOA\_AGDOA","(VIII)PCTOA\_GDOA");
title('Positioning error versus distance variation');
grid on 












figure 

plot3(P(m:n,1),P(m:n,2),P(m:n,3),"-", "LineWidth", line_w,Color=colors(1,:));hold on
plot3(P(m:n,4),P(m:n,5),P(m:n,6),"-", "LineWidth", line_w,Color=colors(2,:));hold on
plot3(P(m:n,7),P(m:n,8),P(m:n,9),"-", "LineWidth", line_w,Color=colors(3,:));hold on
plot3(P(m:n,10),P(m:n,11),P(m:n,12),"-", "LineWidth", line_w,Color=colors(4,:));hold on
plot3(P(m:n,13),P(m:n,14),P(m:n,15),"-", "LineWidth", line_w,Color=colors(5,:));hold on
plot3(Pr(m:n,1),Pr(m:n,2),Pr(m:n,3),"k-", "LineWidth", line_w);hold on
plot3(A(:,1),A(:,2),A(:,3),"k.");
axis([-50 150 -50 250 -50 1100])
xlabel("X [cm]");
ylabel("Y [cm]");
zlabel("Z [cm]");
legend("(I)TOA/AOA\_RGA",'(III)TOA/AOA\_LA','(V)PCTOA',"(VI)TOA/AOA\_AGDOA","(VIII)PCTOA\_GDOA",'Ground\_Truth','Anchor');
title('Positioning trajectory');
grid on 
% axis equal
set(gca, 'ZDir', 'reverse');
set(gca, 'YDir', 'reverse');
view(20,30)

% 箱线图绘制
figure('Position', [100, 100, 800, 500]); % 调整图形大小

% 准备数据（假设这些变量已存在）
data = [e1', e2', e3', e4', e5'];

% 使用短标签占位
shortLabels = {'1','2','3','4','5'};
boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');

% 定义要显示的长标签
longLabels = {
    "(I)",'(III)','(V)',"(VI)","(VIII)"
};

% 隐藏原始标签
set(gca, 'XTickLabel', {});

% 添加自定义标签（自动换行显示）
ax = gca;
yl = ylim;
labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置

len = [8,8,8,8,8,8];
for i = 1:length(longLabels)
    % 自动换行处理（每行最多20个字符）
    wrappedText = textwrap({longLabels{i}}, len(i));
    
    % 绘制多行文本
    text(i, labelYPos, wrappedText, ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'top', ...
        'FontSize', 10, ...
        'Interpreter', 'none');
end

% 美化图形
ylabel('RMSE [m]', 'FontSize', 10, 'FontWeight','normal');
grid on;
title("Box Plot of Errors");

% 设置箱线图颜色（使用不同颜色区分）
h = findobj(gca, 'Tag', 'Box');
for i = 1:length(h)
    patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+1,:), 'FaceAlpha', 0.5);
end

% 修改中位线颜色（例如黑色）
hline = findobj(gca, 'Tag', 'Median');
set(hline, 'Color', 'k', 'LineWidth', 2);
% 修改边框颜色（例如红色）
hBox = findobj(gca, 'Tag', 'Box');
for i = 1:length(hBox)
    set(hBox(i), 'Color', 'k', 'LineWidth', 1); % 红色，线宽2
end

% 调整坐标轴边距
% ax.Position(2) = 0.1; % 增加底部空间
% ax.Position(4) = 0.7; % 调整图形高度


EE = [metrics1;metrics2;metrics3;metrics4;metrics5];
EE = [EE,elapsedTime'/height(Pr)*1000];

%误差与距离的变化图

figure 
dmr = sqrt(sum((Pr-Pm)'.^2));
plot(dmr,e1,"-", "LineWidth", line_w,Color=colors(1,:));hold on
plot(dmr,e2,"-", "LineWidth", line_w,Color=colors(2,:));hold on
plot(dmr,e3,"-", "LineWidth", line_w,Color=colors(3,:));hold on
plot(dmr,e4,"-", "LineWidth", line_w,Color=colors(4,:));hold on
plot(dmr,e5,"-", "LineWidth", line_w,Color=colors(5,:));hold on
xlabel("distance [cm]");
ylabel("error [cm]");
% legend("(I)TOA/AOA\_RGA",'(III)TOA/AOA\_LA','(V)PCTOA',"(VI)TOA/AOA\_AGDOA","(VIII)PCTOA\_GDOA");
title('Positioning error versus distance variation');
grid on 

