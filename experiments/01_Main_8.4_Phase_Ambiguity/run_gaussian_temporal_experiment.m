function run_gaussian_temporal_experiment(output,seeds)
% Reuse the original Gaussian draws, comparing three matched full-track arms.
root=fileparts(mfilename('fullpath'));
if nargin<1, output=fullfile(root,'output','gaussian_temporal'); end
if nargin<2, seeds=25; end
if ~isfolder(output), mkdir(output); end
previousPath=path; restorePath=onCleanup(@()path(previousPath)); %#ok<NASGU>
addpath(fullfile(root,'code'),'-begin');
diary(fullfile(output,'gaussian_temporal_run.log'));
stopDiary=onCleanup(@()diary('off')); %#ok<NASGU>
test_phase_temporal;
for sigma=[0.5,2]
    benchmark_temporal_ambiguity(output,seeds,sigma);
end
report_gaussian_temporal(output,seeds);
end
