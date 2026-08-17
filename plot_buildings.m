function plot_buildings(p, length, width, height, color, transparency)
    % 定义立方体的8个顶点
    vertices = [
        0 0 0;
        length 0 0;
        length width 0;
        0 width 0;
        0 0 height;
        length 0 height;
        length width height;
        0 width height
    ];
    vertices = vertices + p;

    % 定义6个面
    faces = [
        1 2 3 4;   % 底面
        5 6 7 8;   % 顶面
        1 2 6 5;   % 前面
        2 3 7 6;   % 右面
        3 4 8 7;   % 后面
        4 1 5 8    % 左面
    ];
    
    % 定义面名称
    face_names = {'底面', '顶面', '前面', '右面', '后面', '左面'};
    
    % 创建图形窗口
    % figure;
    hold on;
    % axis equal;
    grid on;
    view(3);
    xlabel('X轴');
    ylabel('Y轴');
    zlabel('Z轴');
    %title(sprintf('透明立方体 (%.1f×%.1f×%.1f)', length, width, height));
    
    % 绘制每个面
    for i = 1:size(faces, 1)
        % 提取当前面的顶点坐标
        X = vertices(faces(i,:), 1);
        Y = vertices(faces(i,:), 2);
        Z = vertices(faces(i,:), 3);
        
        % 绘制填充面
        fill3(X, Y, Z, color, ...
            'FaceAlpha', transparency, ...
            'EdgeColor', 'k', ...
            'LineWidth', 0.1);
        
        % 添加面标签
        % text(mean(X), mean(Y), mean(Z), face_names{i}, ...
        %     'HorizontalAlignment', 'center', ...
        %     'FontWeight', 'bold', ...
        %     'Color', 'k');
    end
    
    hold off;
end