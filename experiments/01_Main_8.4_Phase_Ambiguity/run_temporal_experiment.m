function run_temporal_experiment(output)
% Run the improved ambiguity benchmark without repeating the Gaussian audit.
root=fileparts(mfilename('fullpath'));
if nargin<1, output=fullfile(root,'output'); end
if ~isfolder(output), mkdir(output); end
previousPath=path; restorePath=onCleanup(@()path(previousPath));
addpath(fullfile(root,'code'),'-begin');
diary(fullfile(output,'temporal_ambiguity_run.log'));
stopDiary=onCleanup(@()diary('off'));
test_phase_temporal;
benchmark_temporal_ambiguity(output,6211:6218);
report_temporal_ambiguity(output);
end
