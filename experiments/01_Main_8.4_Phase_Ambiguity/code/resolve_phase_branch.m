function phase = resolve_phase_branch(wrapped, predicted, baseline, wavelength)
% Radians and consistent length units. NaN denotes a rejected branch.
principal = mod(wrapped+pi,2*pi)-pi;
phase = principal+2*pi*round((predicted-principal)/(2*pi));
reject = abs(phase)>2*pi*baseline/wavelength+pi/10 | ...
    abs(phase-predicted)>pi/2;
phase(reject) = NaN;
end
