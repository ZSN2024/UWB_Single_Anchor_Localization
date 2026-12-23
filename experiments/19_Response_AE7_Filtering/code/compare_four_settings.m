function [report,details,panel,diagnostics] = compare_four_settings(s,experiment,shape,mode,recorded,filterInput,window,lag,ablation,seedValidation,figureOnly)
assert(~filterInput && ~seedValidation && figureOnly && ablation && window==30 && lag==5);
if nargin<11, figureOnly = false; end
panel = [];
diagnostics = table();
knownZ = [];
q = 10e-2;
lambda = 6;
t = 1:height(s.Pr);
if recorded
    A = s.A;
    t = 1:4120;
    q = 0.5*10e-6;
    if experiment=="10A", t = 1:1000; q = 0.8*10e-6; knownZ = s.h; end
    d = s.d(t,:);
    phaseDeg = s.dphi(t,:);
    lambda = s.wavelength;
else
    if experiment=="9C", t = 1:500; end
    A = s.("A"+mode);
    d = s.("d"+mode);
    phaseDeg = s.("dphi"+mode);
    d = d(t,:);
    phaseDeg = phaseDeg(t,:);
    if filterInput
        d = filterColumns(d,10e-7);
        phaseDeg = filterColumns(phaseDeg,10e-7);
    end
    if experiment=="9D", knownZ = 250; end
end
N = numel(t);
truth = s.Pr(t,:);
phase = phaseDeg*pi/180;
origin = [0,0,A(1,3)];
localA = A-origin;
known = ~isempty(knownZ);
if known, legacy = ["II","IV","VII"]; else, legacy = ["I","III","V","VI","VIII"]; end
if mode>2, legacy = legacy(2:end); end
limitVI = 10*ones(1,4);
limitVIII = [1e5,1e5,5.2e8,1.2e7];
limitVII = [35,30,0.01,1];
if shape=="triangular", limitVIII(4) = 1.2e8; end
if experiment=="9C", limitVI = ones(1,4); limitVIII = 1.2*10e5*ones(1,4); end
if recorded, limitVI = 110*ones(1,4); limitVII = limitVI; limitVIII = 1e5*ones(1,4); end
methods = [legacy,"WNLS-LM","Huber-LM"];
if ~known, methods(end+1) = "Median-phase"; end
if recorded, methods = [methods,"WNLS-LM-calibrated","Huber-LM-calibrated"]; end
candidates = "Mixture-fixed";
if recorded && window==0, candidates = [candidates,"Mixture-calibrated","Mixture-calibrated-0.075"]; end
if figureOnly
    methods = [legacy,"WNLS-LM"];
    candidates = strings(1,0);
end
methods = [methods,candidates];
P = nan(N,3,numel(methods));
solveUs = zeros(N,numel(methods));
n = height(A);
rangeBias = 8*sqrt(pi/2)+1;
C = blkdiag((100+(2-pi/2)*64+99)*eye(n),(lambda/360)^2*(36+0.1*324)*eye(n-1));
Ccal = blkdiag(100*eye(n),(lambda*6/360)^2*(eye(n-1)+ones(n-1))/2);
variance = ones(N,1);
if ~recorded && filterInput, variance = filterVariance(N,10e-7); end
seedMethod = "V";
if known
    seedMethod = "IV";
    if mode<=2, seedMethod = "II"; end
end
if seedValidation
    legacy = seedMethod;
    methods = [seedMethod,"WNLS-LM"];
    candidates = strings(1,0);
    P = nan(N,3,numel(methods));
    solveUs = zeros(N,numel(methods));
end
for i = 1:N
    di = d(i,:);
    ph = phase(i,:);
    for j = 1:numel(legacy)
        tick = tic;
        switch legacy(j)
            case "I", p = fun_I(A,di,ph,mode,lambda);
            case "II", p = fun_II(A,knownZ,ph,mode,lambda);
            case "III", p = fun_III(A,di,ph,mode,lambda);
            case "IV", p = fun_IV(A,knownZ,ph,mode,lambda);
            case "V", p = fun_V(A,di,ph,mode,lambda);
            case "VI", p = fun_VI(A,di,ph,mode,lambda,limitVI);
            case "VII", p = fun_VII(A,knownZ,ph,mode,lambda,limitVII);
            case "VIII", p = fun_VIII(A,di,ph,mode,lambda,limitVIII);
        end
        solveUs(i,j) = 1e6*toc(tick);
        P(i,:,j) = p(:).';
    end
    if any(methods=="Median-phase")
        tick = tic;
        P(i,:,methods=="Median-phase") = fun_median_phase(A,di,ph,lambda,1);
        solveUs(i,methods=="Median-phase") = 1e6*toc(tick);
    end
    for j = find(contains(methods,"-LM"))
        cutoff = Inf;
        if startsWith(methods(j),"Huber"), cutoff = 1.345; end
        bias = rangeBias;
        elevationBias = 3;
        cov = C*variance(i);
        initializer = seedMethod;
        if endsWith(methods(j),"calibrated")
            bias = 0;
            elevationBias = 0;
            cov = Ccal;
            if ~known, initializer = "III"; end
        end
        seed = P(i,:,methods==initializer);
        tick = tic;
        [p,nlsInfo] = fun_NLS(localA,di,ph,lambda,cov,seed-origin,KnownZ=knownZ, ...
            RangeBias=bias,ElevationBias=elevationBias,Huber=cutoff);
        record = table(i,all(isfinite(p),'all'),nlsInfo.converged,string(nlsInfo.status), ...
            nlsInfo.iterations,NaN,NaN,NaN,'VariableNames', ...
            {'Arrival','FiniteOutput','Converged','StopReason','Iterations','GradientInfNorm','ProjectedGradientInfNorm','Damping'});
        record.Method = methods(j);
        diagnostics = [diagnostics;record]; %#ok<AGROW>
        P(i,:,j) = p+origin;
        solveUs(i,j) = 1e6*toc(tick)+solveUs(i,methods==initializer);
    end
end
initial = P(:,:,methods==seedMethod)-origin;
if ~known, initial(:,3) = max(1e-4,abs(initial(:,3))); end
for j = 1:numel(candidates)
    scales = [0.15,0.15,0.075];
    tick = tic;
    [p,info] = fun_joint_trajectory(localA,d,phase,lambda,initial,knownZ,"mixture",scales(j),j==1);
    assert(all(isfinite(p),'all') && isfinite(info.cost) && info.cost<=info.initialCost);
    solveUs(:,methods==candidates(j)) = 1e6*toc(tick)/N+solveUs(:,methods==seedMethod);
    P(:,:,methods==candidates(j)) = p+origin;
end
outputs = ["none","manuscript"];
common = true(N,1);
if window>0
    [stream,solveMs,states] = replayMixture(localA,d,phase,lambda,initial,knownZ,window,lag);
    states.Method = repmat("Mixture-slide-window",height(states),1);
    diagnostics = [diagnostics;states]; %#ok<AGROW>
    if experiment=="9C"
        k = min(N,window+lag+1);
        short = replayMixture(localA,d(1:k,:),phase(1:k,:),lambda,initial(1:k,:),knownZ,window,lag);
        assert(isequaln(short(:,:,1),stream(1:k,:,1)) && ...
            isequaln(short(1:k-lag,:,2),stream(1:k-lag,:,2)),"Streaming estimates must be prefix invariant.");
    end
    methods = [methods,"Mixture-causal","Mixture-slide-window"];
    P = cat(3,P,stream+origin);
    frameUs = 1000*solveMs+solveUs(:,methods(1:end-2)==seedMethod);
    solveUs = [solveUs,frameUs,[frameUs(1+lag:end);nan(lag,1)]];
    streamP95 = repmat(prctile(solveMs,95),1,2);
    if ablation || seedValidation
        variants = ["Gaussian-MAP","Ablation-Huber","Ablation-no-motion","Ablation-no-bias"];
        losses = ["wnls","huber","mixture","mixture"];
        scales = [0.15,0.15,Inf,0.15];
        if figureOnly || seedValidation
            variants = variants(1);
            losses = losses(1);
            scales = scales(1);
        end
        seedUs = solveUs(:,methods==seedMethod);
        for k = 1:numel(variants)
            if isinf(scales(k))
                % Without coupling the objective separates by epoch. Solve at arrival.
                [extraP,extraMs,states] = replayMixture(localA,d,phase,lambda,initial,knownZ,1,0, ...
                    losses(k),scales(k),true);
                P(:,:,end+1) = extraP(:,:,1)+origin;
                solveUs(:,end+1) = 1000*extraMs+seedUs;
            else
                [extraP,extraMs,states] = replayMixture(localA,d,phase,lambda,initial,knownZ,window,lag, ...
                    losses(k),scales(k),k~=4);
                P(:,:,end+1) = extraP(:,:,2)+origin;
                extraUs = 1000*extraMs+seedUs;
                solveUs(:,end+1) = [extraUs(1+lag:end);nan(lag,1)];
            end
            states.Method = repmat(variants(k),height(states),1);
            diagnostics = [diagnostics;states]; %#ok<AGROW>
            fprintf('%s %s A%d: completed %s\n',experiment,shape,mode,variants(k));
            methods(end+1) = variants(k);
            streamP95(end+1) = prctile(extraMs,95);
        end
    end
    outputs = "none";
    common(end-lag+1:end) = false;
    solveP95 = prctile(solveMs,95);
    fprintf('%s %s A%d: window solve P95 %.2f ms\n',experiment,shape,mode,solveP95);
end
if figureOnly
    panel.keys = ["Mixture-slide-window",legacy,"WNLS-LM","Gaussian-MAP"];
    [found,index] = ismember(panel.keys,methods);
    assert(all(found));
    panel.positions = P(common,:,index);
    panel.truth = truth(common,:);
    panel.anchors = A;
    panel.use3D = ~known;
    panel.errors = nan(nnz(common),numel(index),4);
    for k = 1:numel(index)
        [~,panel.errors(:,k,:)] = positionStats(panel.positions(:,:,k),panel.truth,mean(A,1));
    end
    methods = panel.keys;
    P = P(:,:,index);
    solveUs = solveUs(:,index);
    streamP95 = [];
end
range = vecnorm(truth-mean(A,1),2,2);
bins = zeros(N,1);
if experiment=="9C", bins = discretize(range,linspace(min(range),max(range),6)); end
report = table();
details = table();
for output = outputs
    for j = 1:numel(methods)
        if seedValidation && ~ismember(methods(j),["WNLS-LM","Mixture-slide-window","Gaussian-MAP"]), continue; end
        pos = P(:,:,j);
        if output=="manuscript", pos = filterColumns(pos,q); end
        for bin = unique([0;bins]).'
            mask = common;
            if bin>0, mask = mask & (bins==bin); end
            if ~any(mask), continue; end
            residual = pos(mask,:)-truth(mask,:);
            error = vecnorm(residual,2,2);
            row = table(experiment,shape,mode,output,bin,min(range(mask)),max(range(mask)), ...
                methods(j),nnz(mask),sqrt(mean(error.^2)),mean(abs(residual),'all'),prctile(error,95), ...
                nnz(~isfinite(error)),'VariableNames',{'Experiment','Trajectory','Array','Output','DistanceBin', ...
                'MinRange_cm','MaxRange_cm','Method','Epochs','RMSE_cm','MAE_cm','P95_cm','Unavailable'});
            if window>0
                streamIndex = j-numel(methods)+numel(streamP95);
                row.WindowSolveP95_ms = NaN;
                if streamIndex>0, row.WindowSolveP95_ms = streamP95(streamIndex); end
                extra = row(:,["Experiment","Trajectory","Array","DistanceBin","Method"]);
                extra = [extra,positionStats(pos(mask,:),truth(mask,:),mean(A,1)), ...
                    table(mean(solveUs(mask,j)),'VariableNames',{'ACT_us'})];
                details = [details;extra]; %#ok<AGROW>
            end
            report = [report;row]; %#ok<AGROW>
        end
    end
end
if ~isempty(diagnostics)
    diagnostics.Experiment = repmat(experiment,height(diagnostics),1);
    diagnostics.Trajectory = repmat(shape,height(diagnostics),1);
    diagnostics.Array = repmat(mode,height(diagnostics),1);
end
end

function [stats,plotErrors] = positionStats(estimate,truth,center)
residual = estimate-truth;
position = vecnorm(residual,2,2);
[az,el,r] = cart2sph(estimate(:,1)-center(1),estimate(:,2)-center(2),estimate(:,3)-center(3));
[azRef,elRef,rRef] = cart2sph(truth(:,1)-center(1),truth(:,2)-center(2),truth(:,3)-center(3));
valid = abs(rad2deg(el))<89 & abs(rad2deg(elRef))<89 & r>0 & rRef>0;
azError = mod(rad2deg(az(valid)-azRef(valid))+180,360)-180;
errors = {position,r-rRef,azError,rad2deg(el-elRef)};
if nargout>1
    azAll = nan(size(position));
    azAll(valid) = azError;
    plotErrors = reshape(abs([position,r-rRef,azAll,rad2deg(el-elRef)]),[],1,4);
end
names = ["Pos","Dist","Az","El"];
stats = table();
for k = 1:numel(names)
    e = abs(errors{k});
    v = [sum(e.^2),numel(e),mean(e),std(e,1),max(e,[],'omitnan')];
    if isempty(e), v = [0,0,NaN,NaN,NaN]; end
    if k==1, v(3) = mean(abs(residual),'all'); end
    stats = [stats,array2table(v,'VariableNames',names(k)+["SSE","N","MAE","STD","MAX"])]; %#ok<AGROW>
end
end

function [position,solveMs,diagnostics] = replayMixture(A,d,phase,wavelength,initial,knownZ,window,lag,loss,scale,useBias)
if nargin<9, loss = "mixture"; scale = 0.15; useBias = true; end
N = height(d);
assert(N>lag);
position = nan(N,3,2);
solveMs = zeros(N,1);
previous = zeros(0,3);
finiteOutput = false(N,1); converged = false(N,1); reasons = strings(N,1);
iterations = zeros(N,1); gradient = zeros(N,1); projected = zeros(N,1); damping = zeros(N,1);
for arrival = 1:N
    first = max(1,arrival-window+1);
    frames = first:arrival;
    tick = tic;
    overlap = numel(frames)-1;
    warm = [previous(end-overlap+1:end,:);initial(arrival,:)];
    [estimate,info] = fun_joint_trajectory(A,d(frames,:),phase(frames,:),wavelength,warm, ...
        knownZ,loss,scale,useBias);
    solveMs(arrival) = 1000*toc(tick);
    assert(all(isfinite(estimate),'all') && isfinite(info.cost) && info.cost<=info.initialCost);
    position(arrival,:,1) = estimate(end,:);
    if arrival>lag, position(arrival-lag,:,2) = estimate(end-lag,:); end
    previous = estimate;
    finiteOutput(arrival) = info.finiteOutput; converged(arrival) = info.converged;
    reasons(arrival) = info.stopReason; iterations(arrival) = info.iterations;
    gradient(arrival) = info.gradientInfNorm; projected(arrival) = info.projectedGradientInfNorm;
    damping(arrival) = info.damping;
end
diagnostics = table((1:N)',finiteOutput,converged,reasons,iterations,gradient,projected,damping, ...
    'VariableNames',{'Arrival','FiniteOutput','Converged','StopReason','Iterations','GradientInfNorm','ProjectedGradientInfNorm','Damping'});
end
