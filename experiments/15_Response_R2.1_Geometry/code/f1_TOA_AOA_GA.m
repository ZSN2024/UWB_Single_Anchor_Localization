function [P,An] = f1_TOA_AOA_GA(A,d,dphi,mode,wavelength)
% Legacy entry point returns the two direction angles in degrees.
    if ismember(mode,[1 2])
        [P,~,An] = fun_I(A,d,dphi,mode,wavelength);
    else
        [P,~,An] = fun_III(A,d,dphi,mode,wavelength);
    end
end
