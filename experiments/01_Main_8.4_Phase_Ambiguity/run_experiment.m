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
fprintf('Finished in %.1f seconds\n',toc(started));
end
