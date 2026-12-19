function [P,An] = f5_P(A,dphi,mode,wavelength,h)
    [P,~,fit] = fun_VI(A,[],dphi,mode,wavelength,[40 40 100 40], ...
        Height=h,InitialAngle=[0 0],UseTrianglePhase=true);
    An = rad2deg(fit.angle);
end
