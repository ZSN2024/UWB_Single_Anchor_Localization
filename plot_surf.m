

function plot_surf(p0,d_axis,d_cone,ha,cor)

% 定义交点
% p0 = [0, 0, 1];  % 交点坐标
% 
% % 定义轴线的方向向量
% d_axis = [1, 3, 1];  % 轴线方向
% 
% % 定义另一条直线的方向向量
% d_cone = [1, 5, 1];  % 示例方向
% close

% 计算夹角
cos_theta = dot(d_axis, d_cone) / (norm(d_axis) * norm(d_cone));
theta = acos(cos_theta);  % 夹角（单位为弧度）

% 创建圆锥的网格
t = linspace(0, 2*pi, 50);     % 角度
h = linspace(0, ha, 10);         % 高度
[T, H] = meshgrid(t, h);
X = H * tan(theta) .* cos(T);
Y = H * tan(theta) .* sin(T);
Z = H;

% 计算旋转矩阵，使 z 轴对齐到 d_axis
d_axis = d_axis / norm(d_axis);  % 归一化
z_axis = [0, 0, 1];
v = cross(z_axis, d_axis);        % 旋转轴
s = norm(v);                      % 旋转轴的长度
c = dot(z_axis, d_axis);          % 旋转角的余弦值
vx = [0 -v(3) v(2); v(3) 0 -v(1); -v(2) v(1) 0];  % 叉乘矩阵
R = eye(3) + vx + vx^2 * ((1 - c) / s^2);         % 旋转矩阵

% 应用旋转矩阵
cone_points = R * [X(:)'; Y(:)'; Z(:)'];
X_rot = reshape(cone_points(1, :), size(X)) + p0(1);
Y_rot = reshape(cone_points(2, :), size(Y)) + p0(2);
Z_rot = reshape(cone_points(3, :), size(Z)) + p0(3);

% 绘制直线
p = [d_axis + p0; p0; d_cone + p0];
plot3(p(:,1), p(:,2), p(:,3), '-', Color=[0.5 0.5 0.5],LineWidth=1);


% 绘制圆锥面
hold on;
surf(X_rot, Y_rot, Z_rot, 'FaceColor', cor, 'EdgeColor', 'none', 'FaceAlpha', 0.16);
shading interp;


% 坐标轴设置
axis equal;
grid on
xlabel('X'); ylabel('Y'); zlabel('Z');
view(3);

end
