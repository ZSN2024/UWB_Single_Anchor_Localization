function [E,EA,Time,EE,P] = fun_exp_plot_3D(A,d1,dphi1,mode,wavelength,Pr,label,anchor_pos,axis_choose,limit_VI,limit_VIII,isreal)
    
    %数据预处理  真实数据已经做了预处理
    if isreal == 0
        for i = 1:width(d1)
            d1(:,i) = pre_filter(d1(:,i),10e-7);
        end
        for i = 1:width(dphi1)
            dphi1(:,i) = pre_filter(dphi1(:,i),10e-7);
        end
    end
    
    %% 计算估计位置(一共5种算法)
    % n = height(Pr)/5;
    m = 1;
    n = height(Pr);
    P = zeros(n,3*5); 
    An = zeros(n,3*5); 
    elapsedTime = [];
    if mode == 1 || mode == 2
        tic; % 启动计时器1
        for i = m:n
%             if i ==124
%                 disp([i]);
%             end
            d = d1(i,:);
            dphi = dphi1(i,:)*pi/180;
            [P(i,1:3),An(i,1:3)] = fun_I(A,d,dphi,mode,wavelength);
        end
        elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1
    end

    tic; % 启动计时器1
    for i = m:n
        % disp([i]);
        d = d1(i,:);
        dphi = dphi1(i,:)*pi/180;
        [P(i,4:6),An(i,4:6)]  = fun_III(A,d,dphi,mode,wavelength);
    end
    elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1
    
    tic; % 启动计时器1
    for i = m:n
        % if i == 500
            % disp([i]);
        % end
        d = d1(i,:);
        dphi = dphi1(i,:)*pi/180;
        [P(i,7:9),An(i,7:9)] = fun_V(A,d,dphi,mode,wavelength);
    end
    elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1
    
    tic; % 启动计时器1
    for i = m:n
        % if i == 500
            % disp([i]);
        % end
        d = d1(i,:);
        dphi = dphi1(i,:)*pi/180;
        [P(i,10:12),An(i,10:12)] = fun_VI(A,d,dphi,mode,wavelength,limit_VI);
    end
    elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1

    tic; % 启动计时器1
    for i = m:n
        % if i == 500
            % disp([i]);
        % end
        d = d1(i,:);
        dphi = dphi1(i,:)*pi/180;
        [P(i,13:15),An(i,13:15)] = fun_VIII(A,d,dphi,mode,wavelength,limit_VIII);
    end
    elapsedTime = [elapsedTime,toc]; % 停止计时器并获取时间1

    %数据后处理
    if isreal == 0
        for i =1:3*5
            P(:,i) = pre_filter(P(:,i),10e-2);
        end
    else
        for i =1:3*5
            P(:,i) = pre_filter(P(:,i),0.5*10e-6);
        end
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
    if mode == 1 || mode == 2
        [metrics1,e1,eA1] = caculate_metrics(P(m:n,t),Pr,An(m:n,t),Ar);
    end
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
        0.0902 0.7451 0.8118; % 青
        0.5804 0.4039 0.7412; % 紫
        0.9902 0.4667 0.7608; % 粉
        0.5490 0.3373 0.2941; % 棕 
        0.4980 0.4980 0.4980; % 灰
        0 0 0                % 黑
    ];
    
    line_w = 1.5;
    if isreal == 0
        figure('Position', [100, 100, 400, 400]);
        ax_main = gca;
        if mode == 1 || mode == 2
        plot3(P(m:n,1),P(m:n,2),P(m:n,3),"-", "LineWidth", line_w,Color=colors(1,:));hold on
        end
        plot3(P(m:n,4),P(m:n,5),P(m:n,6),"-", "LineWidth", line_w,Color=colors(2,:));hold on
        plot3(P(m:n,7),P(m:n,8),P(m:n,9),"-", "LineWidth", line_w,Color=colors(3,:));hold on
        plot3(P(m:n,10),P(m:n,11),P(m:n,12),"-", "LineWidth", line_w,Color=colors(4,:));hold on
        plot3(P(m:n,13),P(m:n,14),P(m:n,15),"-", "LineWidth", line_w,Color=colors(5,:));hold on
        plot3(Pr(m:n,1),Pr(m:n,2),Pr(m:n,3),"k-", "LineWidth", line_w);hold on
        plot3(A(:,1),A(:,2),A(:,3),"k.");
        plot3(P(m:n,13),P(m:n,14),P(m:n,15),"-", "LineWidth", line_w,Color=colors(5,:));hold on
        axis equal
        if isreal == 0
            axis(axis_choose)
        end
        xlabel("X [cm]");
        ylabel("Y [cm]");
        zlabel("Z [cm]");
       
        title('Positioning trajectory');
        grid on 
        % axis equal
        set(gca, 'ZDir', 'reverse');
        set(gca, 'YDir', 'reverse');
        view(50,30)
        
    
        % 定义局部放大区域的范围
        zoom_x = [Pm(1)-6, Pm(1)+6];    % X轴放大范围
        zoom_y = [Pm(2)-6, Pm(2)+6];     % Y轴放大范围
        zoom_z = [Pm(3)-6, Pm(3)+6];      % Z轴放大范围
        
        % 在主图中标记放大区域（3D框）
        vertices = [zoom_x(1) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(2) zoom_z(2);
                    zoom_x(1) zoom_y(2) zoom_z(2)];
        faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
        patch('Vertices', vertices, 'Faces', faces, ...
              'EdgeColor', 'r', 'FaceAlpha', 0, 'LineWidth', 1, 'LineStyle', '--');
         % legend("(I)TOA/AOA\_RGA",'(III)TOA/AOA\_LA','(V)PCTOA','(VI)TOA/AOA\_AGDOA','PCTOA\_GDOA','Ground\_Truth','Anchor','Zoom-in area​');
        % 创建放大图（小坐标轴）
        ax_zoom = axes('Position', anchor_pos); % 调整位置和大小
        % 复制主图内容到放大图
        copyobj(allchild(ax_main), ax_zoom);
        xlim(ax_zoom, [zoom_x(1)+1,zoom_x(2)-1]);
        ylim(ax_zoom, [zoom_y(1)+1,zoom_y(2)-1]);
        zlim(ax_zoom, [zoom_z(1)+1,zoom_z(2)-1]); % 
        title(ax_zoom, 'Zoomed View');
        grid(ax_zoom, 'on');
        set(ax_zoom, 'ZDir', 'reverse');
        set(ax_zoom, 'YDir', 'reverse');
        view(ax_zoom, 3); % 确保3D视角
        exportgraphics(gcf, label(1)+".png", 'Resolution', 1000); 
    else
      figure('Position', [100, 100, 400, 400]);
        ax_main = gca;
        plot3(P(m:n,4),P(m:n,5),P(m:n,6),"-", "LineWidth", line_w,Color=colors(2,:));hold on
        plot3(Pr(m:n,1),Pr(m:n,2),Pr(m:n,3),"k-", "LineWidth", line_w);hold on
        plot3(A(:,1),A(:,2),A(:,3),"k.");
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
        view(70,30)
        
    
        % 定义局部放大区域的范围
        zoom_x = [Pm(1)-6, Pm(1)+6];    % X轴放大范围
        zoom_y = [Pm(2)-6, Pm(2)+6];     % Y轴放大范围
        zoom_z = [Pm(3)-6, Pm(3)+6];      % Z轴放大范围
        
        % 在主图中标记放大区域（3D框）
        vertices = [zoom_x(1) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(2) zoom_z(2);
                    zoom_x(1) zoom_y(2) zoom_z(2)];
        faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
        patch('Vertices', vertices, 'Faces', faces, ...
              'EdgeColor', 'r', 'FaceAlpha', 0, 'LineWidth', 1, 'LineStyle', '--');
        % legend('(III)TOA/AOA\_LA','Ground\_Truth','Anchor','Zoom-in area​');
        % 创建放大图（小坐标轴）
        ax_zoom = axes('Position', anchor_pos); % 调整位置和大小
        % 复制主图内容到放大图
        copyobj(allchild(ax_main), ax_zoom);
        xlim(ax_zoom, [zoom_x(1)+1,zoom_x(2)-1]);
        ylim(ax_zoom, [zoom_y(1)+1,zoom_y(2)-1]);
        zlim(ax_zoom, [zoom_z(1)+1,zoom_z(2)-1]); % 
        title(ax_zoom, 'Zoomed View');
        grid(ax_zoom, 'on');
        set(ax_zoom, 'ZDir', 'reverse');
        set(ax_zoom, 'YDir', 'reverse');
        view(ax_zoom, 3); % 确保3D视角
        exportgraphics(gcf, label(1)+"a.png", 'Resolution', 1000); 

      figure('Position', [100, 100, 400, 400]);
        ax_main = gca;
        plot3(P(m:n,7),P(m:n,8),P(m:n,9),"-", "LineWidth", line_w,Color=colors(3,:));hold on
        plot3(Pr(m:n,1),Pr(m:n,2),Pr(m:n,3),"k-", "LineWidth", line_w);hold on
        plot3(A(:,1),A(:,2),A(:,3),"k.");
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
        view(70,30)
        
    
        % 定义局部放大区域的范围
        zoom_x = [Pm(1)-6, Pm(1)+6];    % X轴放大范围
        zoom_y = [Pm(2)-6, Pm(2)+6];     % Y轴放大范围
        zoom_z = [Pm(3)-6, Pm(3)+6];      % Z轴放大范围
        
        % 在主图中标记放大区域（3D框）
        vertices = [zoom_x(1) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(2) zoom_z(2);
                    zoom_x(1) zoom_y(2) zoom_z(2)];
        faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
        patch('Vertices', vertices, 'Faces', faces, ...
              'EdgeColor', 'r', 'FaceAlpha', 0, 'LineWidth', 1, 'LineStyle', '--');
        % legend('(V)PCTOA','Ground\_Truth','Anchor','Zoom-in area​');
        % 创建放大图（小坐标轴）
        ax_zoom = axes('Position', anchor_pos); % 调整位置和大小
        % 复制主图内容到放大图
        copyobj(allchild(ax_main), ax_zoom);
        xlim(ax_zoom, [zoom_x(1)+1,zoom_x(2)-1]);
        ylim(ax_zoom, [zoom_y(1)+1,zoom_y(2)-1]);
        zlim(ax_zoom, [zoom_z(1)+1,zoom_z(2)-1]); % 
        title(ax_zoom, 'Zoomed View');
        grid(ax_zoom, 'on');
        set(ax_zoom, 'ZDir', 'reverse');
        set(ax_zoom, 'YDir', 'reverse');
        view(ax_zoom, 3); % 确保3D视角
        exportgraphics(gcf, label(1)+"b.png", 'Resolution', 1000); 

      figure('Position', [100, 100, 400, 400]);
        ax_main = gca;
        plot3(P(m:n,10),P(m:n,11),P(m:n,12),"-", "LineWidth", line_w,Color=colors(4,:));hold on
        plot3(Pr(m:n,1),Pr(m:n,2),Pr(m:n,3),"k-", "LineWidth", line_w);hold on
        plot3(A(:,1),A(:,2),A(:,3),"k.");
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
        view(70,30)
        
    
        % 定义局部放大区域的范围
        zoom_x = [Pm(1)-6, Pm(1)+6];    % X轴放大范围
        zoom_y = [Pm(2)-6, Pm(2)+6];     % Y轴放大范围
        zoom_z = [Pm(3)-6, Pm(3)+6];      % Z轴放大范围
        
        % 在主图中标记放大区域（3D框）
        vertices = [zoom_x(1) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(2) zoom_z(2);
                    zoom_x(1) zoom_y(2) zoom_z(2)];
        faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
        patch('Vertices', vertices, 'Faces', faces, ...
              'EdgeColor', 'r', 'FaceAlpha', 0, 'LineWidth', 1, 'LineStyle', '--');
        % legend('(VI)TOA/AOA\_AGDOA','Ground\_Truth','Anchor','Zoom-in area​');
        % 创建放大图（小坐标轴）
        ax_zoom = axes('Position', anchor_pos); % 调整位置和大小
        % 复制主图内容到放大图
        copyobj(allchild(ax_main), ax_zoom);
        xlim(ax_zoom, [zoom_x(1)+1,zoom_x(2)-1]);
        ylim(ax_zoom, [zoom_y(1)+1,zoom_y(2)-1]);
        zlim(ax_zoom, [zoom_z(1)+1,zoom_z(2)-1]); % 
        title(ax_zoom, 'Zoomed View');
        grid(ax_zoom, 'on');
        set(ax_zoom, 'ZDir', 'reverse');
        set(ax_zoom, 'YDir', 'reverse');
        view(ax_zoom, 3); % 确保3D视角
        exportgraphics(gcf, label(1)+"c.png", 'Resolution', 1000); 

      figure('Position', [100, 100, 400, 400]);
        ax_main = gca;
        plot3(P(m:n,13),P(m:n,14),P(m:n,15),"-", "LineWidth", line_w,Color=colors(5,:));hold on
        plot3(Pr(m:n,1),Pr(m:n,2),Pr(m:n,3),"k-", "LineWidth", line_w);hold on
        plot3(A(:,1),A(:,2),A(:,3),"k.");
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
        view(70,30)
        
    
        % 定义局部放大区域的范围
        zoom_x = [Pm(1)-6, Pm(1)+6];    % X轴放大范围
        zoom_y = [Pm(2)-6, Pm(2)+6];     % Y轴放大范围
        zoom_z = [Pm(3)-6, Pm(3)+6];      % Z轴放大范围
        
        % 在主图中标记放大区域（3D框）
        vertices = [zoom_x(1) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(1) zoom_z(1);
                    zoom_x(2) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(2) zoom_z(1);
                    zoom_x(1) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(1) zoom_z(2);
                    zoom_x(2) zoom_y(2) zoom_z(2);
                    zoom_x(1) zoom_y(2) zoom_z(2)];
        faces = [1 2 3 4; 5 6 7 8; 1 2 6 5; 2 3 7 6; 3 4 8 7; 4 1 5 8];
        patch('Vertices', vertices, 'Faces', faces, ...
              'EdgeColor', 'r', 'FaceAlpha', 0, 'LineWidth', 1, 'LineStyle', '--');
        % legend('PCTOA\_GDOA','Ground\_Truth','Anchor','Zoom-in area​');
        % 创建放大图（小坐标轴）
        ax_zoom = axes('Position', anchor_pos); % 调整位置和大小
        % 复制主图内容到放大图
        copyobj(allchild(ax_main), ax_zoom);
        xlim(ax_zoom, [zoom_x(1)+1,zoom_x(2)-1]);
        ylim(ax_zoom, [zoom_y(1)+1,zoom_y(2)-1]);
        zlim(ax_zoom, [zoom_z(1)+1,zoom_z(2)-1]); % 
        title(ax_zoom, 'Zoomed View');
        grid(ax_zoom, 'on');
        set(ax_zoom, 'ZDir', 'reverse');
        set(ax_zoom, 'YDir', 'reverse');
        view(ax_zoom, 3); % 确保3D视角
        exportgraphics(gcf, label(1)+"d.png", 'Resolution', 1000); 
    end

    
    % 箱线图绘制
    if mode == 1 || mode == 2
        
        figure('Position', [100, 100, 400, 250]);
        subplot(2,2,1)
        data = [e1', e2', e3', e4', e5'];
        shortLabels = {'1','2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
            "(I)",'(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        % axis([ -200 200 -200 200 -50 300])
        ylabel('error [cm]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        y = zeros(height(h),1);
        ya = zeros(height(h),1);
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+1,:), 'FaceAlpha', 0.5);
            y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of position');
        grid on 
        
        subplot(2,2,2)
        data = [eA1(:,3), eA2(:,3), eA3(:,3), eA4(:,3), eA5(:,3)];
        shortLabels = {'1','2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
            "(I)",'(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        ylabel('error [cm]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+1,:), 'FaceAlpha', 0.5);
        y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of distance');
        grid on 
        
        subplot(2,2,3)
        data = [eA1(:,1), eA2(:,1), eA3(:,1), eA4(:,1), eA5(:,1)];
        shortLabels = {'1','2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
            "(I)",'(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        ylabel('error [deg]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+1,:), 'FaceAlpha', 0.5);
            y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
            ya(i) = max(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        else
            ylim([-1,1.5*max(ya)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of azimuth');
        grid on 
        
        subplot(2,2,4)
        data = [eA1(:,2), eA2(:,2), eA3(:,2), eA4(:,2), eA5(:,2)];
        shortLabels = {'1','2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
            "(I)",'(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        ylabel('error [deg]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+1,:), 'FaceAlpha', 0.5);
        y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of elevation');
        grid on 


    else %只有4个算法的情况
        if isreal == 0
            figure('Position', [100, 100, 400, 250]);
        else
            figure('Position', [100, 100, 700, 225]);
        end
        subplot(2,2,1)
        data = [e2', e3', e4', e5'];
        shortLabels = {'2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
           '(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        ylabel('error [cm]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        y = zeros(height(h),1);
        ya = zeros(height(h),1);
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+2,:), 'FaceAlpha', 0.5);
            y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of position');
        grid on 
        
        subplot(2,2,2)
        data = [eA2(:,3), eA3(:,3), eA4(:,3), eA5(:,3)];
        shortLabels = {'2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
           '(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        ylabel('error [cm]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+2,:), 'FaceAlpha', 0.5);
        y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of distance');
        grid on 
        
        subplot(2,2,3)
        data = [eA2(:,1), eA3(:,1), eA4(:,1), eA5(:,1)];
        shortLabels = {'2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
           '(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        ylabel('error [deg]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+2,:), 'FaceAlpha', 0.5);
            y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
            ya(i) = max(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        else
            ylim([-1,1.5*max(ya)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of azimuth');
        grid on 
        
        subplot(2,2,4)
        data = [eA2(:,2), eA3(:,2), eA4(:,2), eA5(:,2)];
        shortLabels = {'2','3','4','5'};
        boxplot(data, 'Labels', shortLabels, 'Whisker', 1.5, 'Symbol', '');
        longLabels = {
           '(III)','(V)','(VI)','(VIII)'
        };
        % 隐藏原始标签
        set(gca, 'XTickLabel', {});
        % 添加自定义标签（自动换行显示）
        ax = gca;
        ylabel('error [deg]', 'FontSize', 10, 'FontWeight','normal');
        grid on;
        h = findobj(gca, 'Tag', 'Box');
        for i = 1:length(h)
            patch(get(h(i), 'XData'), get(h(i), 'YData'), colors(length(h)-i+2,:), 'FaceAlpha', 0.5);
        y(i) = max(get(h(i), 'YData'))-min(get(h(i), 'YData'));
        end
        if max(y)/min(y) > 8
            ylim([-1,12*min(y)]);
        end
        yl = ylim;
        labelYPos = yl(1) - 0.01 * diff(yl); % 标签Y轴位置
        len = [8,8,8,8,8];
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
        hline = findobj(gca, 'Tag', 'Median');
        set(hline, 'Color', 'r', 'LineWidth', 1);
        title('Error of elevation');
        grid on 
    end
    
    % exportgraphics(gcf, label(2)+".pdf", 'ContentType', 'vector');
    exportgraphics(gcf, label(2)+".png", 'Resolution', 1000); 

    if mode == 1 || mode == 2

        EE = [metrics1;metrics2;metrics3;metrics4;metrics5];
        EE = [EE,elapsedTime'/height(Pr)*1000];
        
        E = [e1,e2,e3,e4,e5];
        EA = [eA1,eA2,eA3,eA4,eA5];
        Time = elapsedTime'/height(Pr)*1000;
    else 
        EE = [metrics2;metrics3;metrics4;metrics5];
        EE = [EE,elapsedTime'/height(Pr)*1000];
        
        E = [e2,e3,e4,e5];
        EA = [eA2,eA3,eA4,eA5];
        Time = elapsedTime'/height(Pr)*1000;
    end

end