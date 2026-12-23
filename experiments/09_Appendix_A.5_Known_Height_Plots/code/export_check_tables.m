function export_check_tables(folder)
% Derive numeric review tables from the experiment's residual statistics.
if isfile(fullfile(folder,'table_metrics.csv'))
    data = readtable(fullfile(folder,'table_metrics.csv'),'TextType','string');
    data = data(data.DistanceBin==0,:);
    [group,experiment,array,method] = findgroups(data.Experiment,data.Array,data.Method);
    result = table(experiment,array,method,'VariableNames',{'Experiment','Array','Method'});
    for metric = ["Pos","Dist","Az","El"]
        result.(metric+"RMSE") = sqrt(splitapply(@sum,data.(metric+"SSE"),group)./splitapply(@sum,data.(metric+"N"),group));
        count = data.(metric+"N");
        result.(metric+"MAE") = splitapply(@sum,count.*data.(metric+"MAE"),group)./splitapply(@sum,count,group);
        magnitudeMean = data.(metric+"MAE");
        if metric=="Pos"
            % Position MAE averages coordinates, while STD describes Euclidean magnitudes.
            magnitudeMean = sqrt(max(0,data.PosSSE./count-data.PosSTD.^2));
        end
        pooledMean = splitapply(@sum,count.*magnitudeMean,group)./splitapply(@sum,count,group);
        result.(metric+"STD") = sqrt(max(0,result.(metric+"RMSE").^2-pooledMean.^2));
        result.(metric+"MAX") = splitapply(@max,data.(metric+"MAX"),group);
    end
    result.ACT_us = splitapply(@mean,data.ACT_us,group);
    for metric = ["Pos","Dist","Az","El"]
        result.(metric+"N") = splitapply(@sum,data.(metric+"N"),group);
    end
    counts = data(:,{'Experiment','Trajectory','Array','Method','PosN','DistN','AzN','ElN'});
    counts.Method = display_method(counts.Method);
    writetable(counts,fullfile(folder,'scoring_counts.csv'));
    result.Method = display_method(result.Method);
    writetable(result,fullfile(folder,'Tables_04_06_08_09_10_by_array.csv'));
    manuscript = result;
    for metric = ["Pos","Dist","Az","El"]
        for statistic = ["MAE","STD","MAX"]
            field = metric+statistic;
            manuscript.(field) = splitapply(@mean,data.(field),group);
        end
    end
    writetable(manuscript,fullfile(folder,'Tables_04_06_08_09_10_manuscript_aggregation.csv'));
    [group,experiment,method] = findgroups(data.Experiment,data.Method);
    pooled = table(experiment,display_method(method), ...
        sqrt(splitapply(@sum,data.PosSSE,group)./splitapply(@sum,data.PosN,group)), ...
        'VariableNames',{'Experiment','Method','RMSE_cm'});
    writetable(pooled,fullfile(folder,'Table_11_and_AE7_pooled_RMSE.csv'));
end
if isfile(fullfile(folder,'seed_metrics.csv'))
    data = readtable(fullfile(folder,'seed_metrics.csv'),'TextType','string');
    data = data(data.DistanceBin==0,:);
    [group,experiment,method,seed] = findgroups(data.Experiment,data.Method,data.Seed);
    rmse = sqrt(splitapply(@sum,data.Epochs.*data.RMSE_cm.^2,group)./splitapply(@sum,data.Epochs,group));
    perSeed = table(experiment,display_method(method),seed,rmse,'VariableNames',{'Experiment','Method','Seed','RMSE_cm'});
    writetable(perSeed,fullfile(folder,'Table_12_per_seed.csv'));
    [group,experiment,method] = findgroups(perSeed.Experiment,perSeed.Method);
    summary = table(experiment,method,splitapply(@mean,rmse,group),splitapply(@std,rmse,group), ...
        'VariableNames',{'Experiment','Method','Mean_cm','SD_cm'});
    writetable(summary,fullfile(folder,'Table_12_summary.csv'));
end
if isfile(fullfile(folder,'condition_metrics.csv'))
    data = readtable(fullfile(folder,'condition_metrics.csv'),'TextType','string');
    data = data(data.DistanceBin==0 & data.Output=="none",:);
    [group,experiment,method] = findgroups(data.Experiment,data.Method);
    tails = table(experiment,display_method(method),splitapply(@max,data.P95_cm,group), ...
        splitapply(@sum,data.Unavailable,group),'VariableNames',{'Experiment','Method','Worst_P95_cm','Unavailable'});
    writetable(tails,fullfile(folder,'Table_13_tail_errors.csv'));
end
end

function names = display_method(names)
keys = ["I","II","III","IV","V","VI","VII","VIII","Mixture-slide-window"];
labels = ["TA-RGA","AH-RGA","TA-LA","AH-LA","PCTOA","TA-AGDOA","AH-AGDOA","PCTOA-GDOA","MLTO-SW"];
[found,index] = ismember(names,keys);
names(found) = labels(index(found));
end
