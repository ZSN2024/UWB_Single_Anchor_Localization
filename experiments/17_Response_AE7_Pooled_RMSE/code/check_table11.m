function check_table11(output)
% Re-run the ablation experiment and compare its pooled RMSE with Table 11.
source = output;
snapshot = output;
pooled = readtable(fullfile(source, 'Table_11_and_AE7_pooled_RMSE.csv'), ...
    'TextType', 'string');

experiments = ["9C"; "9D"; "9E"; "10A"; "10B"];
paperMethods = ["MLTO-SW", "Gaussian observations", "Huber observation loss", ...
    "No motion penalty", "No modeled range bias", "Zero-lag output"];
dataMethods = ["MLTO-SW", "Gaussian-MAP", "Ablation-Huber", ...
    "Ablation-no-motion", "Ablation-no-bias", "Mixture-causal"];
paperValues = [ ...
    4.31, 5.82, 4.67, 22.54, 11.90, 5.75; ...
    2.24, 2.59, 2.26,  9.42,  5.58, 3.77; ...
    2.58, 3.09, 2.66, 10.96, 12.15, 4.23; ...
   15.36,15.69,15.66, 16.25, 23.64,19.07; ...
   11.69,12.40,11.25, 14.01, 11.17,12.99];

rowCount = numel(experiments) * numel(dataMethods);
experimentColumn = strings(rowCount, 1);
paperMethodColumn = strings(rowCount, 1);
paperRMSE = zeros(rowCount, 1);
rerunRMSE = zeros(rowCount, 1);
row = 0;
for i = 1:numel(experiments)
    for j = 1:numel(dataMethods)
        row = row + 1;
        selected = pooled.Experiment == experiments(i) & pooled.Method == dataMethods(j);
        assert(nnz(selected) == 1, 'Expected one result for %s / %s.', ...
            experiments(i), dataMethods(j));
        experimentColumn(row) = experiments(i);
        paperMethodColumn(row) = paperMethods(j);
        paperRMSE(row) = paperValues(i, j);
        rerunRMSE(row) = pooled.RMSE_cm(selected);
    end
end
matches = round(rerunRMSE, 2) == paperRMSE;
comparison = table(experimentColumn, paperMethodColumn, paperRMSE, rerunRMSE, matches, ...
    'VariableNames', {'Experiment', 'Table11_Method', 'Table11_RMSE_cm', ...
    'Rerun_RMSE_cm', 'Matches_To_2dp'});
writetable(comparison, fullfile(snapshot, 'Table11_Rerun_Comparison.csv'));

assert(all(matches), 'At least one Table 11 value differs after rounding to 0.01 cm.');
fprintf('Table 11 rerun matches all %d published RMSE cells to 0.01 cm.\n', rowCount);
fprintf('Detailed rerun outputs: %s\n', snapshot);
end
