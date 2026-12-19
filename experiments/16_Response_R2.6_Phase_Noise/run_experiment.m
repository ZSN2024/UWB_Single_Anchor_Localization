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
allTables = table(); allConditions = table();
for experimentCase = ["10A/recorded","10B/recorded"]
    caseOutput = fullfile(output,replace(experimentCase,'/','_'));
    if ~isfolder(caseOutput), mkdir(caseOutput); end
    benchmark_manuscript_mixture(false,30,5,true,[],caseOutput,experimentCase,true);
    allTables = [allTables;readtable(fullfile(caseOutput,'table_metrics.csv'),'TextType','string')];
    allConditions = [allConditions;readtable(fullfile(caseOutput,'condition_metrics.csv'),'TextType','string')];
end
writetable(allTables,fullfile(output,'table_metrics.csv'));
writetable(allConditions,fullfile(output,'condition_metrics.csv'));
export_check_tables(output);
audit_r26_hardware(fullfile(root,'data'),output,fullfile(output,'condition_metrics.csv'));
verify_reproduction_metrics(output,fullfile(root,'data','expected_metrics.csv'));
fprintf('Finished in %.1f seconds\n',toc(started));
end
