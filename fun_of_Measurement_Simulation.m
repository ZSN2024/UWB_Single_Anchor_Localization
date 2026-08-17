
function [dr,d,dphir,dphi] = fun_of_Measurement_Simulation(Pr,A,namuda)

    
    %距离测量
    m = height(Pr);
    n = height(A);
    cup = Pr-A(1,:);cup = (cup.^2)';
    cup = sqrt(sum(cup));
    dr = cup';
    cup = Pr-A(1,:);
    cup = cup(:,3);
    Angle = asin(cup./dr)/pi*180;

    for i = 2:n
        cup = Pr-A(i,:);cup = (cup.^2)';
        cup = sqrt(sum(cup));
        dr = [dr,cup'];
        
        d_now = cup';
        cup = Pr-A(i,:);
        cup = cup(:,3);
        cup = asin(cup./d_now)/pi*180;
        Angle = [Angle, cup];
    end
    d = dr + normrnd(3, 10, m, n);%加高斯噪声
    d = d + raylrnd(8, m, n)-3;%加重尾噪声
    d = d + (90-Angle)/90*3;%加角度关联噪声
    cup = rand(m,n);
    cup(cup<=0.9) = 0;
    cup(cup>0) = 1;
    cup = normrnd(10, 30, m, n).*cup;
    d = d + cup;%加NLOS噪声
%     d = dr;%测试代码

    %相位测量
    ddr = dr(:,1)-dr;%距离差
    dphir = ddr*2*pi/namuda * 180/pi;
    dphi = dphir + normrnd(0, 6, m, n);%加高斯噪声
    cup = rand(m,n);
    cup(cup<=0.9) = 0;
    cup(cup>0) = 1;
    cup = normrnd(0, 18, m, n).*cup;
    dphi = dphi + cup;%加大噪声
    dphi(:,1) = 0;
%     dphi = dphir;%测试代码

end


