


clear all
close all


% 圆锥参数设置
h = 3;          % 圆锥高度（沿z轴负方向）
r = h * tand(60); % 底部半径（60度锥角）
steps = 50;      % 网格精度

% 生成圆锥网格
[x, y, z] = cylinder([0 r], steps); % 创建圆锥侧面
z = -z * h + 3;                     % 调整z坐标：(1)反向 (2)设置原点在(0,0,3)

% 绘制圆锥面
figure('Color','white')
surf(x, y, z, ...
    'FaceColor', [0.2 0.6 0.9], ... % RGB三元组（取值范围0-1）
    'FaceAlpha', 0.2, ...
    'EdgeColor', 'none');
hold on
% plot3(0, 0, 3, 'ro', 'MarkerSize',5, 'MarkerFaceColor','r') % 标记原点
% quiver3(0,0,3, 0,0,-1, 1, 'r', 'LineWidth',2) % 绘制z轴负方向向量

% 图形美化
% axis equal
xlabel('X'); ylabel('Y'); zlabel('Z')



%画矩形
a = h*sqrt(2)*sqrt(3)/2;
plot_buildings([-a,-a,0], 2*a, 2*a, 0.0001, 'r', 0.1);
hold on 


plot3([0,0],[0,0],[0,3],'k');hold on;
text(0.3, 0.3, 1.5, 'h', ...
    'FontName', 'Times New Roman', ...
    'FontAngle', 'italic', ...
    'FontSize', 16); % 可调整字号
plot3([0,a],[0,a],[0,0],'k');hold on;
text(a/2+0.5,a/2+0,0.1,'r', ...
    'FontName', 'Times New Roman', ...
    'FontAngle', 'italic', ...
    'FontSize', 16); % 可调整字号
plot3([-a,a],[-a,a],[0,0],'k');hold on;
text(0,a/2+0.3,0+0.1,'a', ...
    'FontName', 'Times New Roman', ...
    'FontAngle', 'italic', ...
    'FontSize', 16); % 可调整字号

axis off

%画天线
p0 = [-0.5,-0.5,3];
plot_antenna(p0);


%画多个圆锥

% 圆锥参数设置
h = 3;          % 圆锥高度（沿z轴负方向）
r = h * tand(60); % 底部半径（60度锥角）
steps = 50;      % 网格精度

% 生成圆锥网格
[x, y, z] = cylinder([0 r], steps); % 创建圆锥侧面
z = -z * h + 3;                     % 调整z坐标：(1)反向 (2)设置原点在(0,0,3)
x = x+2*a;

% 绘制圆锥面
% figure('Color','white')
surf(x, y, z, ...
    'FaceColor', [0.2 0.6 0.9], ... % RGB三元组（取值范围0-1）
    'FaceAlpha', 0.2, ...
    'EdgeColor', 'none');
hold on

y = y+2*a;
hold on 
surf(x, y, z, ...
    'FaceColor', [0.2 0.6 0.9], ... % RGB三元组（取值范围0-1）
    'FaceAlpha', 0.2, ...
    'EdgeColor', 'none');
hold on

x = x-2*a;
hold on 
surf(x, y, z, ...
    'FaceColor', [0.2 0.6 0.9], ... % RGB三元组（取值范围0-1）
    'FaceAlpha', 0.2, ...
    'EdgeColor', 'none');
hold on


%画天线
p0 = [-0.5+2*a,-0.5,3];
plot_antenna(p0);

%画天线
p0 = [-0.5,-0.5+2*a,3];
plot_antenna(p0);

%画天线
p0 = [-0.5+2*a,-0.5+2*a,3];
plot_antenna(p0);


plot_buildings([-a+2*a,-a,0], 2*a, 2*a, 0.0001, 'r', 0.1);
hold on 

plot_buildings([-a,-a+2*a,0], 2*a, 2*a, 0.0001, 'r', 0.1);
hold on 

plot_buildings([-a+2*a,-a+2*a,0], 2*a, 2*a, 0.0001, 'r', 0.1);
hold on 