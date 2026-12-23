function figure6_ranges(output)
% Regenerate the same observations as the two fusion arms, without using phase in the fit.
all=table();
for i=1:3
    sigmas={0.5,2,[]}; seeds={25,25,6211:6218};
    t=benchmark_temporal_ambiguity(output,seeds{i},sigmas{i},true);
    t.Condition=repmat(i,height(t),1);
    if i<3
        old=readtable(fullfile(output,'phase_audit_positions.csv'));
        ref=old{old.RangeSigma_cm==sigmas{i},{'CoarseX','CoarseY','CoarseZ'}};
        assert(max(abs(t{:,3:5}-ref),[],'all')<1e-4);
    end
    all=[all;t]; %#ok<AGROW>
end
writetable(all,fullfile(output,'figure6_range_track.csv'));
end
