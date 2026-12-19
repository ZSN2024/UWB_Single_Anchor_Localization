function [P,An] = f5_AOA_Height_AGDOA(A,dphi,mode,wavelength,h)
    initialAngle = [];
    if mode == 3
        initialAngle = [0 0];
    end
    [P,~,fit] = fun_VI(A,[],dphi,mode,wavelength,[80 80 40 80], ...
        Height=h,InitialAngle=initialAngle);
    An = rad2deg(fit.angle);
end
