function simulate_aatwr_r25(output)
rng(52,'twister');
c = 299792458;
wavelength = 0.06;
array = [0 0 0; .05 0 0; .05 .05 0; 0 .05 0];
range = vecnorm([.45 .8 .6]-array,2,2);
tau = range/c;
ref = 4;
% Generate physical events, then convert to local timestamp readings.
t1 = 0;
t2 = t1+tau;
t3 = t2(ref)+300e-6;
t4 = t3+tau(ref);
t5 = t4+400e-6;
t6 = t5+tau;
tagClock = @(t) t+8e-3;
arrayClock = @(t) t-2e-3;
virtual = arrayClock(t3)-(arrayClock(t2)-arrayClock(t2(ref)));
roundA = tagClock(t4)-tagClock(t1);
replyB = tagClock(t5)-tagClock(t4);
replyA = virtual-arrayClock(t2);
roundB = arrayClock(t6)-virtual;
estimate = c*(roundA.*roundB-replyA.*replyB) ./ ...
    (roundA+roundB+replyA+replyB);
maxError = max(abs(estimate-range));
assert(maxError<1e-6);
% Figure 2(c) shows adjacent pairs for Poll and Final receptions.
truth = 2*pi/wavelength*(range(1:end-1)-range(2:end));
noise = deg2rad(6)*randn(3,10000,2);
wrap = @(x) mod(x+pi,2*pi)-pi;
poll = wrap(truth+noise(:,:,1));
final = wrap(truth+noise(:,:,2));
phase = angle(exp(1i*poll)+exp(1i*final));
single = rad2deg(wrap(poll-truth));
averaged = rad2deg(wrap(phase-truth));
fprintf('Max range error %.3g m; phase RMS %.2f -> %.2f deg\n', ...
    maxError,sqrt(mean(single.^2,'all')),sqrt(mean(averaged.^2,'all')));
if nargin>0
    writetable(table((1:numel(range))',range,estimate,estimate-range, ...
        'VariableNames',{'Element','TrueRange_m','EstimatedRange_m','Error_m'}), ...
        fullfile(output,'AATWR_ranges.csv'));
    save(fullfile(output,'AATWR_events.mat'),'t1','t2','t3','t4','t5','t6', ...
        'virtual','roundA','roundB','replyA','replyB','poll','final','phase');
    writetable(table(sqrt(mean(single.^2,'all')),sqrt(mean(averaged.^2,'all')), ...
        'VariableNames',{'SinglePacketRMS_deg','TwoPacketRMS_deg'}),fullfile(output,'AATWR_phase_summary.csv'));
end
end
