function report_temporal_ambiguity(output)
s=readtable(fullfile(output,'temporal_ambiguity_summary.csv'),'TextType','string');
positions=readtable(fullfile(output,'temporal_ambiguity_positions.csv'),'TextType','string');
pairs=readtable(fullfile(output,'temporal_ambiguity_pairs.csv'),'TextType','string');
assert(height(s)==24 && height(positions)==17280 && height(pairs)==51840);
assert(isequal(unique(s.Seed),(6211:6218)'));
methods=["Principal","OriginalTwoScan","TemporalHypotheses"]; pooled=table();
for split=["development","held_out","all"]
    for method=methods
        keep=s.Method==method;
        if split~="all", keep=keep & s.Split==split; end
        t=s(keep,:); n=sum(t.Frames); m=sum(t.Pairs);
        row=table(split,method,height(t),n,m,sum(t.FusedFrames), ...
            sqrt(sum(t.PositionSSE_cm2)/n),sqrt(sum(t.PhaseSSE_deg2)/m), ...
            sqrt(sum(t.CircularPhaseSSE_deg2)/m),sum(t.CorrectPairs)/m, ...
            sum(t.SuccessfulNonzeroCorrections),sum(t.ReferenceNonzeroPairs),sum(t.WrongPairs), ...
            'VariableNames',{'Split','Method','Seeds','Frames','Pairs','FusedFrames', ...
            'PositionRMSE_cm','PhaseRMSE_deg','CircularPhaseRMSE_deg','CorrectCycleRate', ...
            'SuccessfulNonzeroCorrections','ReferenceNonzeroPairs','WrongPairs'});
        pooled=[pooled;row]; %#ok<AGROW>
        raw=pairs(ismember(pairs.Seed,t.Seed) & pairs.Method==method,:);
        assert(abs(rms(raw.UnwrappedError_deg)-row.PhaseRMSE_deg)<1e-8);
        frame=positions(ismember(positions.Seed,t.Seed) & positions.Method==method,:);
        assert(height(frame)==n && abs(rms(frame.PositionError_cm)-row.PositionRMSE_cm)<1e-8);
    end
end
writetable(pooled,fullfile(output,'temporal_ambiguity_pooled.csv')); disp(pooled);
fig=figure('Visible','off','Position',[0 0 1100 760]);
layout=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
colors=[0.48 0.48 0.48;0.82 0.36 0.18;0.08 0.52 0.36];
nexttile(layout); hold on;
for k=1:3
    t=pairs(pairs.Seed==6215 & pairs.Element==4 & pairs.Method==methods(k),:);
    plot(t.Frame,t.UnwrappedError_deg,'Color',colors(k,:));
end
xlabel('Frame'); ylabel('Unwrapped phase error (deg)'); title('(a) Held-out seed 6215, pair 1-4'); grid on;
legend('Principal phase','Original branch selection','Temporal hypotheses','Location','best');
nexttile(layout); hold on;
for k=1:3
    t=positions(positions.Method==methods(k),:); e=sort(t.PositionError_cm);
    stairs(e,(1:numel(e))'/numel(e),'Color',colors(k,:),'LineWidth',1.3);
end
xlabel('Position error (cm)'); ylabel('Empirical CDF'); title('(b) All frames, all eight seeds'); grid on;
nexttile(layout); hold on;
angle=(0:719)'*pi/360; plot(100*cos(angle),100*sin(angle),'k--','LineWidth',1.2);
for k=[1,3]
    t=positions(positions.Seed==6215 & positions.Method==methods(k),:);
    plot(t.X_cm,t.Y_cm,'Color',colors(k,:));
end
axis equal; xlabel('x (cm)'); ylabel('y (cm)'); title('(c) Held-out seed 6215'); grid on;
legend('Truth','Principal phase','Temporal hypotheses','Location','best');
nexttile(layout);
values=zeros(8,3);
for seed=6211:6218
    for k=1:3, values(seed-6210,k)=s.PositionRMSE_cm(s.Seed==seed & s.Method==methods(k)); end
end
b=bar(6211:6218,values,'grouped');
for k=1:3, b(k).FaceColor=colors(k,:); end
xlabel('Noise seed'); ylabel('Full-track position RMSE (cm)');
title('(d) Fixed parameters on development and held-out seeds'); grid on;
exportgraphics(fig,fullfile(output,'temporal_ambiguity_comparison.pdf'),'ContentType','vector');
exportgraphics(fig,fullfile(output,'temporal_ambiguity_comparison.png'),'Resolution',160);
close(fig);
fprintf('PASS: all summary statistics recomputed from pair-level and frame-level exports.\n');
end
