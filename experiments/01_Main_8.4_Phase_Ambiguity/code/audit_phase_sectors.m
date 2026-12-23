function audit_phase_sectors(output)
% Ground truth is used only for diagnostic controls and scoring.
A=[0 0 0;5 0 0;0 5 0;5 5 0]; lambda=6;
a=(0:719)'*pi/360; truth=[100*cos(a),100*sin(a),40+zeros(size(a))];
baseline=vecnorm(A(2:end,:)-A(1,:),2,2)';
trueRange=distances(truth,A); truePhase=phaseOf(trueRange,lambda);
wrappedTrue=mod(truePhase+pi,2*pi)-pi;
recovered=resolve_phase_branch(wrappedTrue,truePhase,baseline,lambda);
assert(max(abs(recovered-truePhase),[],'all')<1e-12);
summary=table(); detail=table();
options=optimset('Display','off','TolX',1e-7,'TolFun',1e-10,'MaxIter',800,'MaxFunEvals',1600);
for seed=6211:6214
    rng(seed,'twister'); [~,measured,~,phaseDeg]=fun_of_Measurement_Simulation(truth,A,lambda);
    full=deg2rad(phaseDeg(:,2:end)); wrapped=mod(full+pi,2*pi)-pi;
    reference=round((full-wrapped)/(2*pi));
    for mode=["original","bias_corrected"]
        target=measured;
        if mode=="bias_corrected", target=target-(8*sqrt(pi/2)+1); end
        xy=(2*A(2:end,1:2)\(sum(A(2:end,:).^2,2)+target(:,1)'.^2-target(:,2:end)'.^2))';
        r=max(target(:,1),eps); xy=xy.*min(1,0.98*r./max(vecnorm(xy,2,2),eps));
        initial=[xy,sqrt(max(0,r.^2-sum(xy.^2,2)))]; coarse=initial; stops=zeros(720,1);
        for i=1:height(truth)
            [p,~,status]=fminsearch(@(x)objective(x,target(i,:),A,mode),initial(i,:),options);
            assert(all(isfinite(p))); stops(i)=status; coarse(i,:)=[p(1:2),abs(p(3))];
        end
        prediction=phaseOf(distances(coarse,A),lambda);
        selected=round((prediction-wrapped)/(2*pi));
        resolved=resolve_phase_branch(wrapped,prediction,baseline,lambda);
        accepted=isfinite(resolved); correct=selected==reference;
        residual=wrapped+2*pi*selected-prediction;
        physical=abs(wrapped+2*pi*selected)<=2*pi*baseline/lambda+pi/10;
        gate=abs(residual)<=pi/2;
        complete=all(accepted,2); correctComplete=complete & all(correct,2);
        posError=vecnorm(coarse-truth,2,2);
        oracle=resolve_phase_branch(wrapped,truePhase,baseline,lambda);
        oracleAccepted=isfinite(oracle);
        oracleCycle=round((truePhase-wrapped)/(2*pi));
        summary=[summary;table(seed,mode,sqrt(mean(posError.^2)), ...
            mean(correct,'all'),mean(abs(prediction-full)<pi,'all'), ...
            mean(abs(prediction-truePhase)>pi,'all'),nnz(accepted),nnz(accepted & ~correct), ...
            nnz(~physical),nnz(~gate),nnz(complete),nnz(correctComplete),longest(complete), ...
            nnz(oracleAccepted),nnz(oracleAccepted & oracleCycle~=reference),nnz(stops~=1), ...
            'VariableNames',{'Seed','Mode','CoarseRMSE_cm','CorrectCycleRate', ...
            'PredictionWithinPiRate','GeometricPredictionBeyondPiRate','AcceptedPairs', ...
            'WrongAcceptedPairs','PhysicalGateRejections','PredictionGateRejections', ...
            'CompleteFrames','CorrectCompleteFrames','LongestCompleteRun', ...
            'OracleAcceptedPairs','OracleWrongAcceptedPairs','CoarseNonconverged'})]; %#ok<AGROW>
        for pair=1:3
            detail=[detail;table(repmat(seed,720,1),repmat(mode,720,1),(1:720)', ...
                repmat(pair+1,720,1),posError,prediction(:,pair),truePhase(:,pair), ...
                full(:,pair),selected(:,pair),reference(:,pair),accepted(:,pair),correct(:,pair), ...
                'VariableNames',{'Seed','Mode','Frame','Element','CoarseError_cm', ...
                'Predicted_rad','Geometric_rad','NoisyFull_rad','SelectedCycle','ReferenceCycle', ...
                'Accepted','Correct'})]; %#ok<AGROW>
        end
    end
end
writetable(summary,fullfile(output,'phase_sector_diagnosis.csv'));
writetable(detail,fullfile(output,'phase_sector_details.csv')); disp(summary);
end
function r=distances(p,A)
r=sqrt(sum((reshape(p,[],1,3)-reshape(A,1,[],3)).^2,3));
end
function ph=phaseOf(r,lambda)
ph=2*pi/lambda*(r(:,1)-r(:,2:end));
end
function f=objective(p,target,A,mode)
r=distances(p,A);
if mode=="bias_corrected"
    elevation=atan2(abs(p(3)),hypot(p(1)-A(:,1)',p(2)-A(:,2)'));
    r=r+3*(1-2*elevation/pi);
end
f=sum((r-target).^2);
end
function n=longest(mask)
edge=diff([false;mask;false]); n=max([0;find(edge==-1)-find(edge==1)]);
end
