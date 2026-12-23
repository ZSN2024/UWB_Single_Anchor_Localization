function report = run_all_experiments(numbers)
% Execute fresh copies so archived outputs cannot satisfy validation.
root = fileparts(mfilename('fullpath'));
index = readtable(fullfile(root,'EXPERIMENT_INDEX.csv'),'TextType','string');
if nargin==0, numbers = index.Number'; end
assert(all(ismember(numbers,index.Number)) && numel(unique(numbers))==numel(numbers));
report = table();
for number = numbers(:)'
    selected = index(index.Number==number,:);
    folder = fullfile(root,selected.Folder);
    sandbox = string(tempname)+"_uwb_release";
    mkdir(sandbox);
    for name = ["code","data","run_experiment.m"]
        source = fullfile(folder,name);
        if isfolder(source) || isfile(source), copyfile(source,fullfile(sandbox,name)); end
    end
    assert(~isfolder(fullfile(sandbox,'output')),'Fresh execution must have no outputs.');
    escaped = strrep(char(sandbox),'''','''''');
    expression = sprintf('restoredefaultpath; cd(''%s''); run_experiment',escaped);
    binary = fullfile(matlabroot,'bin','matlab');
    if ispc, binary = [binary '.exe']; end
    fprintf('\nRunning %02d in fresh directory: %s\n',number,sandbox);
    started = tic;
    [status,log] = system(sprintf('"%s" -batch "%s"',binary,expression));
    seconds = toc(started);
    output = fullfile(sandbox,'output');
    if ~isfolder(output), mkdir(output); end
    fid = fopen(fullfile(output,'release_console.log'),'w','n','UTF-8');
    assert(fid>=0); fprintf(fid,'%s',log); fclose(fid);
    passed = false;
    details = "MATLAB status "+status+"; failed outputs retained at "+sandbox;
    if status==0
        try
            validate_experiment_outputs(number,sandbox,root);
            sourceOutput = fullfile(folder,'output');
            % Preserve the previous output in the isolated temporary directory.
            if isfolder(sourceOutput), movefile(sourceOutput,fullfile(sandbox,'previous_output')); end
            try
                movefile(output,sourceOutput);
            catch exception
                if isfolder(fullfile(sandbox,'previous_output'))
                    movefile(fullfile(sandbox,'previous_output'),sourceOutput);
                end
                rethrow(exception);
            end
            passed = true;
            details = "Fresh process, output contracts, numeric checks, and solver diagnostics passed";
        catch exception
            details = string(exception.message)+"; sandbox "+sandbox;
        end
    end
    report = [report;table(number,selected.Folder,passed,seconds,details, ...
        'VariableNames',{'Number','Folder','Passed','Seconds','Details'})]; %#ok<AGROW>
    writetable(report,fullfile(root,'RELEASE_VALIDATION.csv'));
    fprintf('%02d passed=%d, %.1f seconds: %s\n',number,passed,seconds,details);
end
assert(all(report.Passed),'Experiment validation failed. Inspect RELEASE_VALIDATION.csv.');
end
