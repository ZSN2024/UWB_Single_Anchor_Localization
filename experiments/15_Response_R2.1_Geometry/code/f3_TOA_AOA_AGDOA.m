function [P,An] = f3_TOA_AOA_AGDOA(A,d,dphi,mode,wavelength)
    [P,~,fit] = fun_VI(A,d,dphi,mode,wavelength,[10 10 10 10], ...
        InitialAngle=[0 0]);
    An = rad2deg(fit.angle);
end
