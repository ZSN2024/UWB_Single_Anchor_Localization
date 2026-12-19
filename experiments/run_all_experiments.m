function report = run_all_experiments(numbers)
% Run each experiment in a fresh MATLAB process with its default search path.
root = fileparts(mfilename('fullpath'));
index = readtable(fullfile(root,'EXPERIMENT_INDEX.csv'),'TextType','string');
if nargin == 0, numbers = index.Number'; end
assert(all(ismember(numbers,index.Number)), 'Unknown experiment number.');
report = table();
for number = numbers(:)'
    selected = index(index.Number == number,:);
    folder = fullfile(root,selected.Folder);
    escaped = strrep(char(folder),'''','''''');
    expression = sprintf('restoredefaultpath; cd(''%s''); run_experiment',escaped);
    binary = fullfile(matlabroot,'bin','matlab');
    if ispc, binary = [binary '.exe']; end
    command = sprintf('"%s" -batch "%s"',binary,expression);
    fprintf('\nRunning %02d: %s\n',number,selected.Folder);
    started = tic;
    [status,log] = system(command);
    seconds = toc(started);
    output = fullfile(folder,'output');
    if ~isfolder(output), mkdir(output); end
    fid = fopen(fullfile(output,'release_console.log'),'w','n','UTF-8');
    assert(fid >= 0);
    fprintf(fid,'%s',log); fclose(fid);
    details = "MATLAB process exited with status " + status;
    passed = status == 0;
    try
        mapping = readtable(fullfile(root,'RESULTS_TO_CODE_DATA.csv'),'TextType','string');
        outputs = split(mapping.PrimaryOutputs(mapping.Number == number),'; ');
        for item = outputs'
            expected = fullfile(folder,item);
            assert(isfile(expected) || isfolder(expected),'Missing mapped output: %s',expected);
        end
        files = dir(fullfile(output,'**','numeric_validation.csv'));
        for item = files'
            checks = readtable(fullfile(item.folder,item.name));
            assert(height(checks)>0 && all(checks.AllStatisticsMatch == 1),'Numerical validation failed.');
        end
        if ismember(number,[7 17])
            checks = readtable(fullfile(output,'Table11_Rerun_Comparison.csv'));
            assert(height(checks)==30 && all(checks.Matches_To_2dp == 1),'Table 11 validation failed.');
        end
        if passed, details = "Independent runtime, mapped outputs, and available numeric checks passed"; end
    catch exception
        passed = false;
        details = string(exception.message);
    end
    report = [report;table(number,selected.Folder,passed,seconds,details, ...
        'VariableNames',{'Number','Folder','Passed','Seconds','Details'})]; %#ok<AGROW>
    writetable(report,fullfile(root,'RELEASE_VALIDATION.csv'));
    fprintf('%02d passed=%d, %.1f seconds\n',number,passed,seconds);
end
assert(all(report.Passed),'One or more experiments failed. Inspect RELEASE_VALIDATION.csv and output/release_console.log.');
end
