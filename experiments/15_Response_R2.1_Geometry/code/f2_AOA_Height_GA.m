function [P,An] = f2_AOA_Height_GA(A,h,dphi,mode,wavelength)
% Legacy entry point returns the two direction angles in degrees.
    if ismember(mode,[1 2])
        [P,~,An] = fun_II(A,h,dphi,mode,wavelength);
    else
        [P,~,An] = fun_IV(A,h,dphi,mode,wavelength);
    end
end
