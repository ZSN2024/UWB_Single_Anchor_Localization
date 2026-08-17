
load Car_results.mat


close all
%% 画图
    
    % 常用的11种配色（RGB格式）
    colors = [
        0.1216 0.4667 0.7059; % 深蓝
        1.0000 0.4980 0.0549; % 橙
        0.1725 0.6275 0.1725; % 绿
        0.7373 0.7412 0.1333; % 橄榄
        0.8392 0.1529 0.1569; % 红
        0.0902 0.7451 0.8118; % 青
        0.5804 0.4039 0.7412; % 紫
        0.9902 0.4667 0.7608; % 粉
        0.5490 0.3373 0.2941; % 棕 
        0.4980 0.4980 0.4980; % 灰
        0 0 0                % 黑
    ];
    
    line_w = 1.5;
     
% 创建视频对象
writerObj = VideoWriter('movie_car.avi'); % 可以更改为其他格式
open(writerObj);


fig = figure('Position', [100, 100, 400, 400]);
ax1 = axes('Parent', fig);
plot3(A_car(:,1),A_car(:,2),A_car(:,3),"k.");hold on

m = 1;
n = 1;
plot3(P_car(m:n,4),P_car(m:n,5),P_car(m:n,6),"-", "LineWidth", line_w,Color=colors(7,:));hold on
plot3(P_car(m:n,7),P_car(m:n,8),P_car(m:n,9),"-", "LineWidth", line_w,Color=colors(8,:));hold on
plot3(Pr_car(m:n,1),Pr_car(m:n,2),Pr_car(m:n,3),"k-", "LineWidth", line_w);hold on
axis equal
axis(axis_choose)
xlabel("X [cm]");
ylabel("Y [cm]");
zlabel("Z [cm]");

title('Positioning trajectory');
grid on 
% axis equal
set(gca, 'ZDir', 'reverse');
set(gca, 'YDir', 'reverse');
view(0,90)

% legend('(IV)AOA/Height\_LA','Ground\_Truth','Anchor','Zoom-in area');



% 绘制帧并写入视频

for t = 1:999  % 假设你要生成 100 帧
    % 在这里更新你的图形，例如：
    axes(ax1); % 切换到ax1坐标区
    m = t;
    n = t+1;
    plot3(P_car(m:n,4),P_car(m:n,5),P_car(m:n,6),"-", "LineWidth", line_w,Color=colors(7,:));hold on
    plot3(P_car(m:n,7),P_car(m:n,8),P_car(m:n,9),"-", "LineWidth", line_w,Color=colors(8,:));hold on
    plot3(Pr_car(m:n,1),Pr_car(m:n,2),Pr_car(m:n,3),"k-", "LineWidth", line_w);hold on
    
    % 定义局部放大区域的范围
    Pm = mean(A_car);
    zoom_x = [Pm(1)-6, Pm(1)+6];    % X轴放大范围
    zoom_y = [Pm(2)-6, Pm(2)+6]; % Y轴放大范围
    % 在主图中标记放大区域（可选）
    rectangle('Position', [zoom_x(1), zoom_y(1), diff(zoom_x), diff(zoom_y)], ...
              'EdgeColor', 'r', 'LineWidth', 1, 'LineStyle', '--');

    % 创建放大图（小坐标轴）
    ax_zoom = axes('Position', anchor_pos); % [left, bottom, width, height]
    plot(A_car(:,1),A_car(:,2),"k.");
    xlim(ax_zoom, zoom_x);
    ylim(ax_zoom, zoom_y);
    title(ax_zoom, 'Zoomed View');
    grid(ax_zoom, 'on');
    set(gca, 'YDir', 'reverse');

    % 将当前帧写入视频
    frame = getframe(fig);
    writeVideo(writerObj, frame);
end

% 关闭视频对象
close(writerObj);

