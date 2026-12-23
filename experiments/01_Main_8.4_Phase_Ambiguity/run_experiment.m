function run_experiment
root = fileparts(mfilename('fullpath'));
output = fullfile(root,'output');
if ~isfolder(output), mkdir(output); end
previousPath = path;
restorePath = onCleanup(@()path(previousPath));
addpath(fullfile(root,'code'),'-begin');
diary(fullfile(output,'run.log'));
stopDiary = onCleanup(@()diary('off'));
fprintf('MATLAB %s\n',version);
started = tic;
simulate_wrapped_phase_r25(fullfile(output,'phase_audit.csv'));
test_phase_temporal;
benchmark_temporal_ambiguity(output,6211:6218);
report_temporal_ambiguity(output);
gaussian=fullfile(output,'gaussian_temporal');
for sigma=[0.5,2]
    benchmark_temporal_ambiguity(gaussian,25,sigma);
end
report_gaussian_temporal(gaussian,25);
figure6_ranges(output);
report_phase_figure(output);
fprintf('Finished in %.1f seconds\n',toc(started));
end
