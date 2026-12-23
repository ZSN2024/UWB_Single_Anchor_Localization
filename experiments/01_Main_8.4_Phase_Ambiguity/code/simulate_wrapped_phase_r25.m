function simulate_wrapped_phase_r25(auditCsv,mode)
% Dedicated ambiguity experiment. Lengths are in cm and phases in radians.
if nargin == 0
    auditCsv = fullfile(fileparts(mfilename('fullpath')), 'wrapped_phase_r25_audit.csv');
end
[folder,stem] = fileparts(auditCsv);
rng(25,'twister');
wavelength = 6;
array = [0 0 0; 5 0 0; 0 5 0; 5 5 0];
azimuth = (0:719)'*pi/360;
truth = [100*cos(azimuth),100*sin(azimuth),40+0*azimuth];
trueRanges = rangesAt(truth,array);
truePhase = phaseFromRanges(trueRanges,wavelength);
if nargin>=2 && mode=="mixed-only"
    mixedNoiseFullTrack(array,truth,wavelength,folder);
    return;
end
fullPhase = truePhase + deg2rad(6)*randn(size(truePhase));
wrapped = mod(fullPhase+pi,2*pi)-pi;
referenceCycle = round((fullPhase-wrapped)/(2*pi));
baseline = vecnorm(array(2:end,:),2,2).';
rangeDraw = randn(size(trueRanges));
lag = 5;
audit = table();
positions = table();
summary = table();
figureHandle = figure('Visible','off','Position',[0 0 940 720]);
tiles = tiledlayout(figureHandle,2,2,'TileSpacing','compact','Padding','compact');
for sigma = [0.5,2]
    measured = trueRanges + sigma*rangeDraw;
    coarse = fitRanges(measured,array);
    predicted = phaseFromRanges(rangesAt(coarse,array),wavelength);
    resolved = resolve_phase_branch(wrapped,predicted,baseline,wavelength);
    selectedCycle = round((predicted-wrapped)/(2*pi));
    accepted = isfinite(resolved);
    correct = accepted & (selectedCycle==referenceCycle);
    assert(all(abs(resolved(accepted)-wrapped(accepted)-2*pi*selectedCycle(accepted))<1e-12));

    % Apply identical windows, warm starts, and availability to all fused arms.
    complete = all(accepted,2);
    principalFit = trajectoryFit(array,measured,wrapped,wavelength,coarse,complete,lag);
    resolvedFit = trajectoryFit(array,measured,resolved,wavelength,coarse,complete,lag);
    oracleFit = trajectoryFit(array,measured,fullPhase,wavelength,coarse,complete,lag);
    compare = all(isfinite(resolvedFit),2);
    assert(any(compare) && isequal(compare,all(isfinite(principalFit),2),all(isfinite(oracleFit),2)));
    principalError = wavelength/(2*pi)*(wrapped-truePhase);
    resolvedError = wavelength/(2*pi)*(resolved-truePhase);
    oracleError = wavelength/(2*pi)*(fullPhase-truePhase);
    error = [vecnorm(coarse-truth,2,2),vecnorm(principalFit-truth,2,2), ...
        vecnorm(resolvedFit-truth,2,2),vecnorm(oracleFit-truth,2,2)];
    row = table(sigma,numel(wrapped),nnz(referenceCycle),nnz(~referenceCycle), ...
        nnz(accepted),nnz(correct),nnz(accepted & ~correct),nnz(complete),nnz(compare), ...
        rms(principalError(accepted)),rms(resolvedError(accepted)),rms(oracleError(accepted)), ...
        rms(error(compare,1)),rms(error(compare,2)),rms(error(compare,3)),rms(error(compare,4)), ...
        'VariableNames',{'RangeSigma_cm','Pairs','NonzeroCycles','PrincipalCorrect','Accepted', ...
        'Correct','WrongAccepted','CompleteFrames','ScoredFrames','PrincipalPathRMS_cm', ...
        'ResolvedPathRMS_cm','OraclePathRMS_cm','RangePositionRMSE_cm', ...
        'PrincipalPositionRMSE_cm','ResolvedPositionRMSE_cm','OraclePositionRMSE_cm'});
    summary = [summary;row]; %#ok<AGROW>
    [frame,pair] = ndgrid(1:height(truth),2:height(array));
    audit = [audit;table(repmat(sigma,numel(wrapped),1),frame(:),pair(:), ...
        truePhase(:),fullPhase(:),wrapped(:),predicted(:),resolved(:), ...
        referenceCycle(:),selectedCycle(:),accepted(:),correct(:), ...
        principalError(:),resolvedError(:),'VariableNames',{'RangeSigma_cm','Frame','Element', ...
        'TruePhase_rad','NoisyFullPhase_rad','WrappedPhase_rad','PredictedPhase_rad', ...
        'ResolvedPhase_rad','ReferenceCycle','SelectedCycle','Accepted','CorrectCycle', ...
        'PrincipalError_cm','ResolvedError_cm'})]; %#ok<AGROW>
    data = [repmat(sigma,height(truth),1),(1:height(truth))',truth,measured,coarse, ...
        principalFit,resolvedFit,oracleFit,double(complete),double(compare),error];
    columns = ["RangeSigma_cm","Frame","True"+["X","Y","Z"],"Range"+(1:4), ...
        "Coarse"+["X","Y","Z"],"Principal"+["X","Y","Z"],"Resolved"+["X","Y","Z"], ...
        "Oracle"+["X","Y","Z"],"Complete","Scored", ...
        "Error"+["Range","Principal","Resolved","Oracle"]];
    positions = [positions;array2table(data,'VariableNames',columns)]; %#ok<AGROW>

    if sigma == 0.5
        nexttile(tiles,1);
        plot(rad2deg(azimuth),[wrapped(:,3),resolved(:,3)]); hold on;
        plot(rad2deg(azimuth(1:18:end)),fullPhase(1:18:end,3),'k.');
        xlabel('Azimuth (deg)'); ylabel('Phase (rad)'); title('(a) Diagonal pair 1-4');
        legend('Principal','Resolved','Unwrapped reference','Location','best'); grid on;
        nexttile(tiles,2);
        plot(truth(:,1),truth(:,2),'k'); hold on;
        plot(coarse(compare,1),coarse(compare,2),'.','MarkerSize',4);
        plot(resolvedFit(:,1),resolvedFit(:,2)); axis equal; grid on;
        xlabel('x (cm)'); ylabel('y (cm)'); title('(b) Track in the array plane');
        legend('Truth','Range only','Resolved + MLTO-SW','Location','best');
    end
end
for k = 1:height(summary)
    sigma = summary.RangeSigma_cm(k);
    used = audit.RangeSigma_cm==sigma & audit.Accepted;
    nexttile(tiles,2+k); hold on;
    plotCDF(audit.PrincipalError_cm(used));
    plotCDF(audit.ResolvedError_cm(used));
    xlabel('Absolute path-difference error (cm)'); ylabel('Empirical CDF');
    title(sprintf('(%c) Range noise SD %.1f cm','b'+k,sigma));
    legend('Principal','Resolved','Location','southeast'); grid on;
end
disp(summary);
writetable(audit,auditCsv);
writetable(positions,fullfile(folder,stem+"_positions.csv"));
writetable(summary,fullfile(folder,stem+"_summary.csv"));
exportgraphics(figureHandle,fullfile(folder,'wrapped_phase_r25_results.pdf'),'ContentType','vector');
exportgraphics(figureHandle,fullfile(folder,'wrapped_phase_r25_results.png'),'Resolution',180);
close(figureHandle);
mixedNoiseFullTrack(array,truth,wavelength,folder);
end

function ranges = rangesAt(position,array)
delta = reshape(position,[],1,3)-reshape(array,1,[],3);
ranges = sqrt(sum(delta.^2,3));
end

function phase = phaseFromRanges(ranges,wavelength)
phase = 2*pi/wavelength*(ranges(:,1)-ranges(:,2:end));
end

function coarse = fitRanges(measured,array)
% Squared range differences give a planar seed. Constrain the fit to z >= 0.
xy = (vecnorm(array(2:end,:),2,2).^2 + measured(:,1)'.^2 - ...
    measured(:,2:end)'.^2);
xy = (2*array(2:end,1:2)\xy)';
range = measured(:,1);
xy = xy.*min(1,0.98*range./max(vecnorm(xy,2,2),eps));
seed = [xy,sqrt(range.^2-sum(xy.^2,2))];
options = optimset('Display','off','TolX',1e-7,'TolFun',1e-10, ...
    'MaxIter',800,'MaxFunEvals',1600);
coarse = seed;
for i = 1:height(measured)
    [fit,cost,status] = fminsearch(@(x)sum((rangesAt(x,array)-measured(i,:)).^2),seed(i,:),options);
    assert(status==1 && isfinite(cost));
    coarse(i,:) = [fit(1:2),abs(fit(3))];
end
end

function [position,released] = trajectoryFit(array,ranges,phase,wavelength,coarse,complete,lag,useBias)
if nargin<8, useBias = false; end
count = height(ranges);
position = nan(size(coarse));
released = false(count,1);
previous = nan(size(coarse));
for arrival = 1:count
    if ~complete(arrival), continue; end
    frames = max(1,arrival-29):arrival;
    frames = frames(complete(frames));
    % Split across a rejected epoch to keep second differences uniform in time.
    split = find(diff(frames)>1,1,'last');
    if ~isempty(split), frames = frames(split+1:end); end
    seed = coarse(frames,:);
    warm = all(isfinite(previous(frames,:)),2);
    seed(warm,:) = previous(frames(warm),:);
    [fit,info] = fun_joint_trajectory(array,ranges(frames,:), ...
        [zeros(numel(frames),1),phase(frames,:)],wavelength,seed,[],"mixture",0.15,useBias);
    assert(all(isfinite(fit),'all') && info.cost<=info.initialCost);
    previous(frames,:) = fit;
    if numel(frames)>lag
        position(arrival-lag,:) = fit(end-lag,:);
        released(arrival) = true;
    end
end
end

function mixedNoiseFullTrack(array,truth,wavelength,folder)
% Missing phase-refined positions fall back to measured-range-only estimates.
summary = table(); allFrames = table();
truePhase = phaseFromRanges(rangesAt(truth,array),wavelength);
baseline = vecnorm(array(2:end,:)-array(1,:),2,2).';
for seed = 6211:6214
    rng(seed,'twister');
    [~,measured,~,phaseDeg] = fun_of_Measurement_Simulation(truth,array,wavelength);
    fullPhase = deg2rad(phaseDeg(:,2:end));
    wrapped = mod(fullPhase+pi,2*pi)-pi;
    coarse = fitRanges(measured,array);
    predicted = phaseFromRanges(rangesAt(coarse,array),wavelength);
    resolved = resolve_phase_branch(wrapped,predicted,baseline,wavelength);
    accepted = isfinite(resolved);
    correct = round((predicted-wrapped)/(2*pi))==round((fullPhase-wrapped)/(2*pi));
    wrong = accepted & ~correct;
    complete = all(accepted,2);
    mixedLag = 1;
    [fused,released] = trajectoryFit(array,measured,resolved,wavelength,coarse,complete,mixedLag,true);
    principalFit = trajectoryFit(array,measured,wrapped,wavelength,coarse,complete,mixedLag,true);
    used = all(isfinite(fused),2);
    assert(isequal(used,all(isfinite(principalFit),2)));
    principalPosition = coarse;
    principalPosition(used,:) = principalFit(used,:);
    principalPositionError = vecnorm(principalPosition-truth,2,2);
    referenceCycle = round((fullPhase-wrapped)/(2*pi));
    selectedCycle = round((predicted-wrapped)/(2*pi));
    beforePhaseError = rad2deg(wrapped-truePhase);
    afterPhaseError = beforePhaseError;
    afterPhaseError(accepted) = rad2deg(resolved(accepted)-truePhase(accepted));
    position = coarse;
    position(used,:) = fused(used,:);
    assert(all(isfinite(position),'all'));
    error = vecnorm(position-truth,2,2);
    coarseError = vecnorm(coarse-truth,2,2);
    conditional = NaN;
    if any(used), conditional = sqrt(mean(error(used).^2)); end
    n = height(truth);
    row = table(seed,n,numel(accepted),nnz(accepted),nnz(wrong), ...
        nnz(wrong)/max(1,nnz(accepted)),nnz(wrong)/numel(accepted),nnz(complete), ...
        nnz(used),mean(used),nnz(~used),1,sqrt(mean(error.^2)),sqrt(mean(coarseError.^2)), ...
        conditional,longestRun(~released),0, ...
        'VariableNames',{'Seed','Frames','Pairs','AcceptedPairs','WrongAcceptedPairs', ...
        'WrongGivenAcceptedRate','WrongPerPairRate','CompleteFrames','FusedFrames','FusedCoverage', ...
        'FallbackFrames','FullTrackCoverage','FullTrackRMSE_cm','RangeOnlyFullTrackRMSE_cm', ...
        'FusedConditionalRMSE_cm','LongestNoFusedRelease_samples','LongestNoPosition_samples'});
    row.Lag_samples = mixedLag;
    row.SuccessfulNonzeroCorrections = nnz(accepted & correct & referenceCycle~=0);
    row.WrongNonzeroCorrections = nnz(accepted & ~correct & selectedCycle~=0);
    row.SpoiledPrincipalPairs = nnz(accepted & referenceCycle==0 & selectedCycle~=0);
    row.PrincipalPhaseRMS_All_deg = rms(beforePhaseError(:));
    row.ResolvedWithWrappedFallbackPhaseRMS_All_deg = rms(afterPhaseError(:));
    row.PrincipalPhaseRMS_Accepted_deg = rms(beforePhaseError(accepted));
    row.ResolvedPhaseRMS_Accepted_deg = rms(afterPhaseError(accepted));
    row.ResolvedPhaseRMS_CorrectAccepted_deg = rms(afterPhaseError(accepted & correct));
    row.CorrectAcceptedRate = nnz(accepted & correct)/max(1,nnz(accepted));
    row.PrincipalFullTrackRMSE_cm = rms(principalPositionError);
    row.PrincipalMatchedFusedRMSE_cm = rms(principalPositionError(used));
    row.RangeMatchedFusedRMSE_cm = rms(coarseError(used));
    summary = [summary;row]; %#ok<AGROW>
    frames = table(repmat(seed,n,1),(1:n)',used,released,~used,error,coarseError, ...
        position(:,1),position(:,2),position(:,3), ...
        'VariableNames',{'Seed','Frame','FusedPositionUsed','FusedReleasedAtArrival','RangeFallback', ...
        'Error_cm','RangeOnlyError_cm','X_cm','Y_cm','Z_cm'});
    frames.PrincipalFullTrackError_cm = principalPositionError;
    allFrames = [allFrames;frames]; %#ok<AGROW>
    [frame,pair] = ndgrid(1:n,2:height(array));
    detail = table(repmat(seed,numel(wrapped),1),frame(:),pair(:),accepted(:), ...
        referenceCycle(:),selectedCycle(:),beforePhaseError(:),afterPhaseError(:), ...
        'VariableNames',{'Seed','Frame','Element','Accepted','ReferenceCycle', ...
        'SelectedCycle','PrincipalError_deg','ResolvedWithWrappedFallbackError_deg'});
    writetable(detail,fullfile(folder,sprintf('mixed_noise_phase_pairs_%d.csv',seed)));
end
writetable(summary,fullfile(folder,'mixed_noise_full_track_summary.csv'));
writetable(allFrames,fullfile(folder,'mixed_noise_full_track_positions.csv'));
disp(summary);
end

function longest = longestRun(mask)
edges = diff([false;mask(:);false]);
longest = max([0;find(edges==-1)-find(edges==1)]);
end

function plotCDF(error)
error = sort(abs(error));
stairs([0;error],[0;(1:numel(error))'/numel(error)],'LineWidth',1.2);
end
