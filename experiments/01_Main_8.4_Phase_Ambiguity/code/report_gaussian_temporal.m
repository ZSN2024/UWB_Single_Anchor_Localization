function report_gaussian_temporal(output,seeds)
% Recompute every metric from exported full-track frame and pair records.
summary=table();
for sigma=[0.5,2]
    prefix=sprintf('gaussian_%g_temporal',sigma);
    s=readtable(fullfile(output,[prefix,'_summary.csv']),'TextType','string');
    f=readtable(fullfile(output,[prefix,'_positions.csv']),'TextType','string');
    p=readtable(fullfile(output,[prefix,'_pairs.csv']),'TextType','string');
    assert(height(s)==3*numel(seeds) && height(f)==2160*numel(seeds) && height(p)==6480*numel(seeds));
    for i=1:height(s)
        ff=f(f.Seed==s.Seed(i) & f.Method==s.Method(i),:);
        pp=p(p.Seed==s.Seed(i) & p.Method==s.Method(i),:);
        assert(height(ff)==720 && height(pp)==2160 && all(isfinite(ff.PositionError_cm)));
        assert(abs(rms(ff.PositionError_cm)-s.PositionRMSE_cm(i))<1e-9);
        assert(abs(rms(pp.UnwrappedError_deg)-s.PhaseRMSE_deg(i))<1e-9);
        assert(abs(rms(pp.CircularError_deg)-s.CircularPhaseRMSE_deg(i))<1e-9);
        assert(nnz(pp.ReferenceCycle==pp.SelectedCycle)==s.CorrectPairs(i));
        assert(nnz(ff.Fused)==s.FusedFrames(i) && ~ff.Fused(end));
        principal=p(p.Seed==s.Seed(i) & p.Method=="Principal",:);
        assert(max(abs(mod(pp.UnwrappedError_deg-principal.UnwrappedError_deg+180,360)-180))<1e-9);
        if s.Method(i)=="TemporalHypotheses"
            validatePrefix(sigma,s.Seed(i),pp);
        end
    end
    s.RangeSigma_cm=repmat(sigma,height(s),1);
    s.CorrectCycleRate=s.CorrectPairs./s.Pairs;
    s.FusedCoverage=s.FusedFrames./s.Frames;
    s.SuccessfulNonzeroRate=s.SuccessfulNonzeroCorrections./s.ReferenceNonzeroPairs;
    summary=[summary;s]; %#ok<AGROW>
end
writetable(summary,fullfile(output,'gaussian_temporal_comparison.csv'));
disp(summary(:,{'RangeSigma_cm','Seed','Method','PositionRMSE_cm','PhaseRMSE_deg', ...
    'CircularPhaseRMSE_deg','CorrectCycleRate','FusedCoverage'}));
fig=figure('Visible','off','Position',[0 0 1050 720]);
cleanup=onCleanup(@()close(fig)); %#ok<NASGU>
tiles=tiledlayout(fig,2,2,'TileSpacing','compact','Padding','compact');
methods=["Principal","OriginalTwoScan","TemporalHypotheses"];
labels={'Before','Original','Improved'};
for k=1:2
    sigma=[0.5,2]; rows=summary(summary.RangeSigma_cm==sigma(k),:);
    pos=zeros(1,3); phase=pos;
    for j=1:3
        r=rows(rows.Method==methods(j),:);
        pos(j)=sqrt(sum(r.PositionSSE_cm2)/sum(r.Frames));
        phase(j)=sqrt(sum(r.PhaseSSE_deg2)/sum(r.Pairs));
    end
    nexttile(tiles,k); bar(phase,'FaceColor',[0.2 0.6 0.4]);
    xticks(1:3); xticklabels(labels); ylabel('Unwrapped phase RMSE (deg)'); grid on;
    title(sprintf('Range noise SD %.1f cm',sigma(k)));
    nexttile(tiles,k+2); bar(pos,'FaceColor',[0.2 0.45 0.75]);
    xticks(1:3); xticklabels(labels); ylabel('Full-track position RMSE (cm)'); grid on;
end
title(tiles,'Gaussian tests, all startup and fallback frames included');
exportgraphics(fig,fullfile(output,'gaussian_temporal_comparison.png'),'Resolution',180);
exportgraphics(fig,fullfile(output,'gaussian_temporal_comparison.pdf'),'ContentType','vector');
fprintf('Gaussian export checks and causal-prefix checks passed.\n');
end

function validatePrefix(sigma,seed,pp)
A=[0 0 0;5 0 0;0 5 0;5 5 0]; wavelength=6;
angle=(0:719)'*pi/360; truth=[100*cos(angle),100*sin(angle),40+zeros(size(angle))];
delta=reshape(truth,[],1,3)-reshape(A,1,[],3); d=sqrt(sum(delta.^2,3));
rng(seed,'twister'); noisy=2*pi/wavelength*(d(:,1)-d(:,2:end))+deg2rad(6)*randn(720,3);
wrapped=mod(noisy+pi,2*pi)-pi; ranges=d+sigma*randn(720,4);
assert(isequal(pp.ReferenceCycle,round((noisy(:)-wrapped(:))/(2*pi))));
if seed==25
    historical=fullfile(fileparts(fileparts(mfilename('fullpath'))),'output');
    if isfile(fullfile(historical,'phase_audit_positions.csv')) && isfile(fullfile(historical,'phase_audit.csv'))
        a=readtable(fullfile(historical,'phase_audit.csv'));
        b=readtable(fullfile(historical,'phase_audit_positions.csv'));
        assert(max(abs(a.WrappedPhase_rad(a.RangeSigma_cm==sigma)-wrapped(:)))<1e-10);
        assert(max(abs(b{b.RangeSigma_cm==sigma,6:9}-ranges),[],'all')<1e-10);
        fprintf('Verified original range and phase draws at sigma %g cm.\n',sigma);
    end
end
noise=struct('phaseSD_deg',6,'rangeMean',0,'elevationBias',0,'rangeScale',sigma);
[phase,confirmed,state]=resolve_phase_temporal(wrapped,ranges,A,wavelength,noise);
assert(~confirmed(1));
for n=[2,30,150,400,719]
    [part,valid,info]=resolve_phase_temporal(wrapped(1:n,:),ranges(1:n,:),A,wavelength,noise);
    assert(isequal(part,phase(1:n,:)) && isequal(valid,confirmed(1:n)));
    assert(isequal(info.winner,state.winner(1:n)));
end
end
