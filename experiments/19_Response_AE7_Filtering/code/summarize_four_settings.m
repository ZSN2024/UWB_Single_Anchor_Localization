function summarize_four_settings(out)
% Rank within conditions; pool squared errors, not per-track RMSEs.
T=readtable(fullfile(out,'matched_rmse.csv'),TextType='string');
ids=["I","II","III","IV","V","VI","VII","VIII","Mixture-slide-window"];
labels=["TA-RGA","AH-RGA","TA-LA","AH-LA","PCTOA","TA-AGDOA","AH-AGDOA","PCTOA-GDOA","MLTO-SW"];
for k=1:numel(ids), T.Method(T.Method==ids(k))=labels(k); end
key={'Experiment','Trajectory','Array'};
cols={'Raw_cm','InputOnly_cm','OutputOnly_cm','Both_cm'};
[g,conditions]=findgroups(T(:,key));
assert(height(T)==176 && height(conditions)==27 && all(isfinite(T{:,cols}),'all'));
assert(all(abs(T.Raw_cm-T.Reference_cm)<1e-7));
ranked=table();
for i=1:height(conditions)
    S=T(g==i,:); m=S.Method=="MLTO-SW";
    assert(numel(unique(S.Method))==height(S) && nnz(m)==1 && all(S.Epochs==S.Epochs(1)));
    assert(all(ismember(["WNLS-LM","Gaussian-MAP"],S.Method)));
    for j=1:numel(cols)
        x=S.(cols{j}); best=min(x);
        row=S(m,[key,{'Epochs'}]);
        row.Setting=erase(string(cols{j}),'_cm');
        row.MLTO_SW_cm=x(m); row.Rank=1+nnz(x<x(m));
        row.BestMethod=strjoin(S.Method(x==best),' / '); row.Best_cm=best;
        row.Gaussian_MAP_cm=x(S.Method=="Gaussian-MAP");
        row.WNLS_LM_cm=x(S.Method=="WNLS-LM");
        ranked=[ranked;row];
    end
end
assert(all(ranked.Rank(ranked.Setting=="Raw")==1));
writetable(ranked,fullfile(out,'condition_ranks.csv'));
[g,P]=findgroups(T(:,{'Experiment','Method'}));
P.Conditions=splitapply(@numel,T.Epochs,g);
P.Epochs=splitapply(@sum,T.Epochs,g);
for j=1:numel(cols)
    P.(cols{j})=sqrt(splitapply(@sum,T.Epochs.*T.(cols{j}).^2,g)./P.Epochs);
end
P.FullCoverage=P.Conditions==arrayfun(@(e) nnz(conditions.Experiment==e),P.Experiment);
writetable(P,fullfile(out,'pooled_rmse.csv'));
disp(P(ismember(P.Method,["MLTO-SW","WNLS-LM","Gaussian-MAP"]),:));
end
