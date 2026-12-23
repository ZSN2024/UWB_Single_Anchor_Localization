function rangeTrack=benchmark_temporal_ambiguity(output,seeds,gaussianSigma,rangeOnly)
% Causal before/after benchmark. Truth is used only for simulation and scoring.
if nargin<2, seeds=6211:6218; end
if nargin<3, gaussianSigma=[]; end
if nargin<4, rangeOnly=false; end
rangeTrack=table();
if ~isfolder(output), mkdir(output); end
A=[0 0 0;5 0 0;0 5 0;5 5 0]; wavelength=6;
angle=(0:719)'*pi/360; truth=[100*cos(angle),100*sin(angle),40+zeros(size(angle))];
summary=table(); allFrames=table(); allPairs=table();
prefix='temporal_ambiguity'; bias=8*sqrt(pi/2)+1;
loss="mixture"; useBias=true; covariance=[];
if ~isempty(gaussianSigma)
    assert(isscalar(gaussianSigma) && gaussianSigma>0);
    prefix=sprintf('gaussian_%g_temporal',gaussianSigma);
    noise=struct('phaseSD_deg',6,'rangeMean',0,'elevationBias',0,'rangeScale',gaussianSigma);
    bias=0; loss="wnls"; useBias=false;
    covariance=diag([repmat(gaussianSigma^2,1,4),repmat((wavelength*6/360)^2,1,3)]);
end
for seed=seeds
    fprintf('Temporal ambiguity benchmark seed %d\n',seed);
    rng(seed,'twister');
    if isempty(gaussianSigma)
        [trueRanges,ranges,~,phaseDeg]=fun_of_Measurement_Simulation(truth,A,wavelength);
        geometric=2*pi/wavelength*(trueRanges(:,1)-trueRanges(:,2:end));
        noisy=deg2rad(phaseDeg(:,2:end));
    else
        trueRanges=distances(truth,A);
        geometric=2*pi/wavelength*(trueRanges(:,1)-trueRanges(:,2:end));
        noisy=geometric+deg2rad(6)*randn(size(geometric));
        ranges=trueRanges+gaussianSigma*randn(size(trueRanges));
    end
    wrapped=mod(noisy+pi,2*pi)-pi;
    coarse=rangePositions(ranges,A);
    prediction=phaseAt(coarse,A,wavelength);
    if rangeOnly
        % The range arm receives no phase measurements. Score its geometric prediction.
        err=rad2deg(prediction-geometric);
        row=table(repmat(seed,720,1),(1:720)',coarse(:,1),coarse(:,2),coarse(:,3), ...
            vecnorm(coarse-truth,2,2),err(:,1),err(:,2),err(:,3), ...
            'VariableNames',{'Seed','Frame','X_cm','Y_cm','Z_cm','PositionError_cm', ...
            'Phase12Error_deg','Phase13Error_deg','Phase14Error_deg'});
        rangeTrack=[rangeTrack;row]; %#ok<AGROW>
        continue
    end
    if isempty(gaussianSigma)
        [~,confirmed,state]=resolve_phase_temporal(wrapped,ranges,A,wavelength);
    else
        [~,confirmed,state]=resolve_phase_temporal(wrapped,ranges,A,wavelength,noise);
    end
    original=resolve_phase_branch(wrapped,prediction,vecnorm(A(2:end,:),2,2)',wavelength);
    phases={wrapped,original}; methods=["Principal","OriginalTwoScan","TemporalHypotheses"];
    for method=1:3
        positions=coarse; phaseOutput=wrapped;
        if method==2
            accepted=isfinite(original); phaseOutput(accepted)=original(accepted);
        end
        used=false(720,1); previous=nan(720,3); lastWinner=0;
        if method<3, complete=all(isfinite(phases{method}),2); end
        for arrival=2:720
            frames=max(1,arrival-29):arrival;
            if method==3
                if ~confirmed(arrival), continue; end
                k=state.winner(arrival);
                windowPhase=state.continuous(frames,:)+2*pi*state.offsets(k,:);
                if k~=lastWinner, previous(:)=NaN; end
                lastWinner=k;
            else
                if ~all(complete(arrival-1:arrival)), continue; end
                frames=frames(complete(frames)); gap=find(diff(frames)>1,1,'last');
                if ~isempty(gap), frames=frames(gap+1:end); end
                windowPhase=phases{method}(frames,:);
            end
            initial=phasePositions(ranges(frames,:),windowPhase,A,wavelength,bias);
            warm=all(isfinite(previous(frames,:)),2); initial(warm,:)=previous(frames(warm),:);
            [fit,diagnostic]=fun_joint_trajectory(A,ranges(frames,:), ...
                [zeros(numel(frames),1),windowPhase],wavelength,initial,[],loss,0.15,useBias,covariance);
            assert(diagnostic.finiteOutput && diagnostic.cost<=diagnostic.initialCost);
            previous(frames,:)=fit;
            positions(arrival-1,:)=fit(end-1,:);
            if method==3, phaseOutput(arrival-1,:)=windowPhase(end-1,:); end
            used(arrival-1)=true;
        end
        phaseError=rad2deg(phaseOutput-geometric); circularError=mod(phaseError+180,360)-180;
        reference=round((noisy-wrapped)/(2*pi)); cycles=round((phaseOutput-wrapped)/(2*pi));
        correct=cycles==reference; error=vecnorm(positions-truth,2,2);
        split="development"; if seed>=6215, split="held_out"; end
        if ~isempty(gaussianSigma), split="gaussian_recalculation"; end
        row=table(seed,split,methods(method),720,numel(correct),nnz(used), ...
            sum(error.^2),sum(phaseError.^2,'all'),sum(circularError.^2,'all'), ...
            rms(error),rms(phaseError(:)),rms(circularError(:)), ...
            nnz(correct),nnz(correct & reference~=0),nnz(~correct),nnz(reference~=0), ...
            'VariableNames',{'Seed','Split','Method','Frames','Pairs','FusedFrames', ...
            'PositionSSE_cm2','PhaseSSE_deg2','CircularPhaseSSE_deg2','PositionRMSE_cm', ...
            'PhaseRMSE_deg','CircularPhaseRMSE_deg','CorrectPairs', ...
            'SuccessfulNonzeroCorrections','WrongPairs','ReferenceNonzeroPairs'});
        summary=[summary;row]; %#ok<AGROW>
        frame=table(repmat(seed,720,1),repmat(methods(method),720,1),(1:720)',used,error, ...
            positions(:,1),positions(:,2),positions(:,3), ...
            'VariableNames',{'Seed','Method','Frame','Fused','PositionError_cm','X_cm','Y_cm','Z_cm'});
        allFrames=[allFrames;frame]; %#ok<AGROW>
        [f,ch]=ndgrid(1:720,2:4);
        pairs=table(repmat(seed,numel(f),1),repmat(methods(method),numel(f),1), ...
            f(:),ch(:),phaseError(:),circularError(:),reference(:),cycles(:), ...
            'VariableNames',{'Seed','Method','Frame','Element','UnwrappedError_deg', ...
            'CircularError_deg','ReferenceCycle','SelectedCycle'});
        allPairs=[allPairs;pairs]; %#ok<AGROW>
        fprintf('%s RMSE %.3f cm, phase %.3f deg, correct %.2f%%, fused %d\n', ...
            methods(method),row.PositionRMSE_cm,row.PhaseRMSE_deg, ...
            100*nnz(correct)/numel(correct),nnz(used));
    end
    writetable(summary,fullfile(output,[prefix,'_summary.csv']));
    writetable(allFrames,fullfile(output,[prefix,'_positions.csv']));
    writetable(allPairs,fullfile(output,[prefix,'_pairs.csv']));
end
end

function p=rangePositions(ranges,A)
xy=(2*A(2:end,1:2)\(sum(A(2:end,:).^2,2)+ranges(:,1)'.^2-ranges(:,2:end)'.^2))';
r=ranges(:,1); xy=xy.*min(1,0.98*r./max(vecnorm(xy,2,2),eps));
p=[xy,sqrt(max(1e-8,r.^2-sum(xy.^2,2)))];
options=optimset('Display','off','TolX',1e-7,'TolFun',1e-10,'MaxIter',800,'MaxFunEvals',1600);
for i=1:height(p)
    [q,cost,status]=fminsearch(@(x)sum((distances(x,A)-ranges(i,:)).^2),p(i,:),options);
    assert(status==1 && isfinite(cost)); p(i,:)=[q(1:2),abs(q(3))];
end
end

function p=phasePositions(ranges,phase,A,wavelength,bias)
r=max(1,median(ranges,2)-bias-1.5*(bias~=0)); path=wavelength/(2*pi)*phase;
rhs=sum(A(2:end,:).^2,2)'+2*r.*path-path.^2; xy=(2*A(2:end,1:2)\rhs')';
xy=xy.*min(1,0.999*r./max(vecnorm(xy,2,2),eps));
p=[xy,sqrt(max(1e-8,r.^2-sum(xy.^2,2)))];
end

function phase=phaseAt(p,A,wavelength)
d=distances(p,A); phase=2*pi/wavelength*(d(:,1)-d(:,2:end));
end

function d=distances(p,A)
delta=reshape(p,[],1,3)-reshape(A,1,[],3); d=sqrt(sum(delta.^2,3));
end
