function verify_reproduction_metrics(output,referenceFile)
% Validate deterministic error statistics, excluding machine-dependent timing.
actual=readtable(fullfile(output,'table_metrics.csv'),'TextType','string');
expected=readtable(referenceFile,'TextType','string');
keys=@(t)t.Experiment+"/"+t.Trajectory+"/"+t.Array+"/"+t.DistanceBin+"/"+t.Method;
[found,location]=ismember(keys(actual),keys(expected));
assert(all(found) && height(actual)==height(expected),'Unexpected result rows.');
expected=expected(location,:);
fields=["Pos","Dist","Az","El"]'+["SSE","N","MAE","STD","MAX"];
fields=fields(:)';
x=actual{:,fields}; y=expected{:,fields};
same=(abs(x-y)<=1e-9*max(1,abs(y))) | (isnan(x)&isnan(y));
same=same | (isinf(x)&isinf(y)&sign(x)==sign(y));
checks=actual(:,{'Experiment','Trajectory','Array','DistanceBin','Method'});
checks.AllStatisticsMatch=all(same,2);
checks.MaximumAbsoluteDifference=max(abs(x-y),[],2,'omitnan');
writetable(checks,fullfile(output,'numeric_validation.csv'));
assert(all(same,'all'),'Error statistics differ from the archived manuscript evaluation.');
fprintf('Verified %d rows and %d deterministic statistics.\n',height(checks),numel(same));
end
