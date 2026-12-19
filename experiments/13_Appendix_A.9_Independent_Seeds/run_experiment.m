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
benchmark_manuscript_mixture(false,30,5,false,6211:6214);
copyfile(fullfile(output,'manuscript_mixture_seed_metrics.csv'),fullfile(output,'seed_metrics.csv'));
export_check_tables(output);
fprintf('Finished in %.1f seconds\n',toc(started));
end
