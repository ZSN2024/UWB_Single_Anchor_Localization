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
benchmark_manuscript_mixture(false,30,5,true);
copyfile(fullfile(output,'manuscript_mixture_raw_input_W30_L5_ablation_table_metrics.csv'),fullfile(output,'table_metrics.csv'));
copyfile(fullfile(output,'manuscript_mixture_raw_input_W30_L5_ablation_metrics.csv'),fullfile(output,'condition_metrics.csv'));
export_check_tables(output);
check_table11(output);
fprintf('Finished in %.1f seconds\n',toc(started));
end
