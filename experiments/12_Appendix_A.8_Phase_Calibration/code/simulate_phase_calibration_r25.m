function simulate_phase_calibration_r25(output)
rng(53,'twister');
array = [0 0 0; .0185 0 0; .00925 .0185*sqrt(3)/2 0];
wavelength = .30/6.5;
position = 1.2*hemisphere(800,0);
validation = 1.2*hemisphere(400,pi/7);
trueOffsets = deg2rad([12 -17]);
wrap = @(x) mod(x+pi,2*pi)-pi;
truth = predict(position,array,wavelength);
measured = wrap(truth+trueOffsets+deg2rad(3)*randn(size(truth)));
residual = wrap(measured-truth);
offsets = ones(size(position,1),1)\residual;
assert(max(abs(rad2deg(offsets-trueOffsets)))<1);
truth = predict(validation,array,wavelength);
measured = wrap(truth+trueOffsets+deg2rad(3)*randn(size(truth)));
before = rad2deg(wrap(measured-truth));
after = rad2deg(wrap(measured-offsets-truth));
fprintf('Offsets %.2f, %.2f deg; holdout RMS %.2f -> %.2f deg\n', ...
    rad2deg(offsets),sqrt(mean(before.^2,'all')),sqrt(mean(after.^2,'all')));
if nargin>0
    writetable(table((1:numel(offsets))',rad2deg(trueOffsets(:)),rad2deg(offsets(:)), ...
        'VariableNames',{'Channel','TrueOffset_deg','EstimatedOffset_deg'}),fullfile(output,'calibration_offsets.csv'));
    writetable(table(before(:,1),before(:,2),after(:,1),after(:,2), ...
        'VariableNames',{'Before1_deg','Before2_deg','After1_deg','After2_deg'}), ...
        fullfile(output,'calibration_holdout_residuals.csv'));
    save(fullfile(output,'calibration_data.mat'),'position','validation','array','wavelength','offsets','before','after');
end
end

function points = hemisphere(count,rotation)
k = (0:count-1)';
z = (k+.5)/count;
angle = pi*(3-sqrt(5))*k+rotation;
r = sqrt(1-z.^2);
points = [r.*cos(angle) r.*sin(angle) z];
end

function phase = predict(position,array,wavelength)
reference = vecnorm(position-array(1,:),2,2);
other = [vecnorm(position-array(2,:),2,2), ...
    vecnorm(position-array(3,:),2,2)];
phase = 2*pi/wavelength*(reference-other);
end
