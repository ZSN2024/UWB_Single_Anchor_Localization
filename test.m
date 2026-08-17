% 生成示例数据
x = linspace(0, 10, 1000);
y = sin(x) + 0.1 * randn(size(x));

% 绘制主图
figure;
plot(x, y, 'b-', 'LineWidth', 1.5);
xlabel('X');
ylabel('Y');
title('Main Plot with Zoomed Inset');

% 定义局部放大区域的范围
zoom_x = [4, 6];    % X轴放大范围
zoom_y = [-0.5, 1.5]; % Y轴放大范围

% 在主图中标记放大区域（可选）
rectangle('Position', [zoom_x(1), zoom_y(1), diff(zoom_x), diff(zoom_y)], ...
          'EdgeColor', 'r', 'LineWidth', 1.5, 'LineStyle', '--');

% 创建放大图（小坐标轴）
ax_zoom = axes('Position', [0.6, 0.6, 0.25, 0.25]); % [left, bottom, width, height]
plot(ax_zoom, x, y, 'b-', 'LineWidth', 1.5);
xlim(ax_zoom, zoom_x);
ylim(ax_zoom, zoom_y);
title(ax_zoom, 'Zoomed View');
grid(ax_zoom, 'on');