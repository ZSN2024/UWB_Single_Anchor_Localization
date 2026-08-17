
function X0 = f6_init(A,d,dphi,mode,wavelength)

%mode：1  2*2矩阵；2  直角（横3纵2）；3 正三角； 4 不规则四边形
%计算初始值

    dm = mean(d);
    Pm = mean(A);



    if mode == 3
        ddd21 = -dphi(2)*wavelength/2/pi + d(1)-d(2);
        ddd31 = -dphi(3)*wavelength/2/pi + d(1)-d(3);
        e11 = d(1)+ 0;
        e21 = d(2)+ddd21;
        e31 = d(3)+ddd31;
        AA = [-2*A,-2*[e11 e21 e31]',ones(3,1)];
        B = [e11 e21 e31]'.^2- sum((A.^2)')';
        k = [1 1 1];
        % 定义x, y, z的范围
        x = -200:10:200; % x从-200到200
        y = -200:10:200; % y从-200到200
        z = -50:20:50; % z从-100到100
        [X1, Y1] = meshgrid(x, y); % 创建网格
        delta = 0;
        f4 = [];
        Z1 = zeros(length(x),length(y));
        for i = 1:length(delta)
            for j = 1:length(z)
                for n = 1:length(y)
                    for m = 1:length(x)
                        P = Pm + [0 0 dm]+[x(m),y(n),z(j)];
                        X = [P'; delta(i); norm(P)^2-delta(i)^2];
                        f4 = [f4;k(1)*(B(1)-AA(1,:)*X)^2 + k(2)*(B(2)-AA(2,:)*X)^2 + k(3)*(B(3)-AA(3,:)*X)^2 , X'];
                        Z1(m,n) = f4(end,1); % 计算每个网格点的 Z 值
                    end
                end
                surf(X1, Y1, Z1); hold on
            end
        end  
        % 添加标签
        xlabel('X轴');
        ylabel('Y轴');
        zlabel('Z轴');
        f4_sorted = sortrows(f4, 1); 
        figure
        plot3(f4_sorted(1:100,2),f4_sorted(1:100,3),f4_sorted(1:100,4),'r.');hold on
        plot3(f4_sorted(1:1,2),f4_sorted(1:1,3),f4_sorted(1:1,4),'b.');

        X0 = f4(min_idx,2:end);
        
    else
        ddd21 = -dphi(2)*wavelength/2/pi + d(1)-d(2);
        ddd31 = -dphi(3)*wavelength/2/pi + d(1)-d(3);
        ddd41 = -dphi(4)*wavelength/2/pi + d(1)-d(4);
        e11 = d(1)+ 0;
        e21 = d(2)+ddd21;
        e31 = d(3)+ddd31;
        e41 = d(4)+ddd41;
        AA = [-2*A,-2*[e11 e21 e31 e41]',ones(4,1)];
        B = [e11 e21 e31 e41]'.^2- sum((A.^2)')';
        P = Pm + [0 0 dm];
        X = [P'; 0; norm(P)^2-0^2];
        k = [1 1 1 1];
        f4 = k(1)*(B(1)-AA(1,:)*X)^2 + k(2)*(B(2)-AA(2,:)*X)^2 + k(3)*(B(3)-AA(3,:)*X)^2 + k(4)*(B(4)-AA(4,:)*X)^2;
    end


    


end


