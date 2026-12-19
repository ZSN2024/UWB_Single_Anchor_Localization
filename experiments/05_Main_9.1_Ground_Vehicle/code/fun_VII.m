function [P,An,fit] = fun_VII(A,h,dphi,mode,wavelength,limit)
% Known-height specialization of the common pairwise phase fit.
    [P,An,fit] = fun_VI(A,[],dphi,mode,wavelength,limit, ...
        Height=h,MaxIterations=1000);
end
