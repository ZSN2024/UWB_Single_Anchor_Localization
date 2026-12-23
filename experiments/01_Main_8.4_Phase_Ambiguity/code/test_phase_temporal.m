function test_phase_temporal
A=[0 0 0;5 0 0;0 5 0;5 5 0]; wavelength=6;
angle=(0:719)'*pi/360; p=[100*cos(angle),100*sin(angle),40+zeros(size(angle))];
rng(9011,'twister'); [~,r,~,degrees]=fun_of_Measurement_Simulation(p,A,wavelength);
w=mod(deg2rad(degrees(:,2:end))+pi,2*pi)-pi;
[phase,confirmed,info]=resolve_phase_temporal(w,r,A,wavelength);
assert(~confirmed(1));
assert(max(abs(mod(phase-w+pi,2*pi)-pi),[],'all')<1e-12);
for stop=[2,3,30,150,400,719]
    [q,c,s]=resolve_phase_temporal(w(1:stop,:),r(1:stop,:),A,wavelength);
    assert(isequal(q,phase(1:stop,:)) && isequal(c,confirmed(1:stop)));
    assert(isequal(s.winner,info.winner(1:stop)));
end
[again,flags]=resolve_phase_temporal(w,r,A,wavelength);
assert(isequal(again,phase) && isequal(flags,confirmed));
fprintf('PASS: deterministic, modulo-preserving, causal prefix invariance, two-scan minimum.\n');
end
