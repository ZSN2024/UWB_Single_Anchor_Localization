function [P,An] = f3_P(A,d,dphi,mode,wavelength)
    [P,~,fit] = fun_VI(A,d,dphi,mode,wavelength,[10 10 100 10], ...
        InitialAngle=[0 0],UseTrianglePhase=true);
    An = rad2deg(fit.angle);
end
