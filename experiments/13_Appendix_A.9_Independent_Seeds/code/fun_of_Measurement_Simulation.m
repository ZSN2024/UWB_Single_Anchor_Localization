
function [dr,d,dphir,dphi] = fun_of_Measurement_Simulation(Pr,A,namuda)

    
    %Range measurements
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
    d = dr + normrnd(3, 10, m, n);%Add Gaussian noise
    d = d + raylrnd(8, m, n)-3;%Add heavy-tailed noise
    d = d + (90-Angle)/90*3;%Add elevation-dependent bias
    cup = rand(m,n);
    cup(cup<=0.9) = 0;
    cup(cup>0) = 1;
    cup = normrnd(10, 30, m, n).*cup;
    d = d + cup;%Add synthetic outlier noise
%     d = dr;%Diagnostic alternative

    %Phase measurements
    ddr = dr(:,1)-dr;%Range difference
    dphir = ddr*2*pi/namuda * 180/pi;
    dphi = dphir + normrnd(0, 6, m, n);%Add Gaussian noise
    cup = rand(m,n);
    cup(cup<=0.9) = 0;
    cup(cup>0) = 1;
    cup = normrnd(0, 18, m, n).*cup;
    dphi = dphi + cup;%Add large-noise component
    dphi(:,1) = 0;
%     dphi = dphir;%Diagnostic alternative

end


