function [P,info] = fun_joint_trajectory(A,d,phase,wavelength,seed,knownZ,loss,accelScale,useSimBias,observationCovariance)
% Fit resolved raw ranges and phase differences. Inf disables the motion prior.
% accelScale is in cm per sample squared, for uniformly sampled trajectories.
assert(all(A(:,3)==0) && size(d,2)==height(A) && isequal(size(d),size(phase)));
assert(all(isfinite([d,phase,seed]),'all') && all(phase(:,1)==0));
if nargin<10, observationCovariance = []; end
count = height(d);
free = 3;
if ~isempty(knownZ), free = 2; end
X = seed(:,1:free);
if free==2, seed(:,3) = knownZ; end
wavelengthScale = wavelength/(2*pi);
rayleigh = 8*sqrt(-2*log(1-((1:24)-0.5)/24));
rangeMeans = [rayleigh,rayleigh+10];
rangeSigmas = repelem([10,sqrt(10^2+30^2)],24);
rangeProb = repelem([0.9,0.1]/24,24);
rangeMean = 8*sqrt(pi/2)+1;
rangeStd = sqrt(100+(2-pi/2)*64+99);
phaseStd = (wavelength/360)*sqrt(36+0.1*324);
elevationBias = 3;
if nargin >= 9 && ~useSimBias
    rangeMeans = rangeMeans-rangeMean;
    rangeMean = 0;
    elevationBias = 0;
end
cutoff = 1.345;
if isnumeric(loss)
    assert(numel(loss)==2 && all(loss>=0 & loss<=1));
    mix = loss;
else
    mix = double(loss=="mixture")*[1,1];
    if loss=="wnls", cutoff = Inf; end
end
if isfinite(accelScale) && count>2
    D = diff(speye(count),2,1);
    K = kron(speye(free),D)/accelScale;
else
    K = sparse(0,numel(X));
end
channels = 2*height(A)-1;
whitener = [];
if ~isempty(observationCovariance)
    assert(isequal(size(observationCovariance),[channels,channels]) && isequal(loss,"wnls"));
    L = chol(observationCovariance,'lower');
    whitener = kron(sparse(L\eye(channels)),speye(count));
end
row = repmat((1:count*channels)',1,free);
col = repmat((1:count)',channels,1)+(0:free-1)*count;
mu = 1e-3;
[f,g,H,P] = model(X);
initial = f;
accepted = 0;
stopReason = "iteration_limit";
for iteration = 1:50
    if norm(g,inf) < 1e-5, stopReason = "gradient_tolerance"; break; end
    step = -(H+mu*spdiags(max(diag(H),1e-5),0,numel(X),numel(X)))\g;
    trial = X+reshape(step,size(X));
    if free==3, trial(:,3) = max(1e-4,trial(:,3)); end
    [ft,gt,Ht,Pt] = model(trial);
    if ft < f
        change = f-ft;
        X = trial; f = ft; g = gt; H = Ht; P = Pt;
        accepted = accepted+1;
        mu = max(1e-8,mu/3);
        if change < 1e-9*max(1,abs(f)), stopReason = "cost_tolerance"; break; end
    else
        mu = mu*10;
        if mu > 1e9, stopReason = "damping_limit"; break; end
    end
end
projected = reshape(g,size(X));
if free==3
    active = X(:,3)<=1e-4 & projected(:,3)>0;
    projected(active,3) = 0;
end
info = struct('initialCost',initial,'cost',f,'iterations',iteration,'accepted',accepted, ...
    'stopReason',stopReason,'gradientInfNorm',norm(g,inf), ...
    'projectedGradientInfNorm',norm(projected(:),inf),'converged',norm(projected(:),inf)<1e-5, ...
    'finiteOutput',all(isfinite(P),'all') && isfinite(f),'damping',mu);

    function [cost,gradient,hessian,position] = model(x)
        position = seed;
        position(:,1:free) = x;
        delta = reshape(position,count,1,3)-reshape(A,1,[],3);
        distances = max(sqrt(sum(delta.^2,3)),eps);
        horizontal = max(hypot(delta(:,:,1),delta(:,:,2)),eps);
        distanceJ = delta./distances;
        angle = atan2(delta(:,:,3),horizontal);
        angleJ = cat(3,-delta(:,:,3).*delta(:,:,1:2)./horizontal,horizontal)./distances.^2;
        rd = distances+elevationBias*(1-2*angle/pi)-d;
        rp = distances(:,1)-distances(:,2:end)-wavelengthScale*phase(:,2:end);
        [fr,gr,wr] = combinedLoss(rd,rangeMean,rangeStd,cutoff,mix(1), ...
            -rangeMeans,rangeSigmas,rangeProb);
        [fp,gp,wp] = combinedLoss(rp,0,phaseStd,cutoff,mix(2), ...
            [0,0],(wavelength/360)*[6,sqrt(360)],[0.9,0.1]);
        J = cat(2,distanceJ-(2*elevationBias/pi)*angleJ,distanceJ(:,1,:)-distanceJ(:,2:end,:));
        J = sparse(row(:),col(:),reshape(J(:,:,1:free),[],1),count*channels,numel(x));
        weights = [wr,wp];
        second = K*x(:);
        % Pseudo-Huber motion prior reduces the influence of sharp turns.
        scale = hypot(1,second/3);
        weight = 1./scale;
        cost = sum(fr,'all')+sum(fp,'all')+sum(second.^2./(scale+1));
        residualScore = [gr,gp];
        gradient = J'*residualScore(:)+K'*(weight.*second);
        hessian = J'*spdiags(weights(:),0,numel(weights),numel(weights))*J+ ...
            K'*spdiags(weight,0,numel(weight),numel(weight))*K;
        if ~isempty(whitener)
            observation = [rd+rangeMean,rp];
            whiteResidual = whitener*observation(:);
            whiteJ = whitener*J;
            cost = 0.5*(whiteResidual'*whiteResidual)+sum(second.^2./(scale+1));
            gradient = whiteJ'*whiteResidual+K'*(weight.*second);
            hessian = whiteJ'*whiteJ+K'*spdiags(weight,0,numel(weight),numel(weight))*K;
        end
    end
end

function [cost,score,weight] = combinedLoss(residual,bias,sigma,cutoff,fraction,means,sigmas,probabilities)
if fraction == 1
    [cost,score,weight] = mixture(residual,means,sigmas,probabilities);
else
    [cost,score,weight] = huber(residual+bias,sigma,cutoff);
    if fraction > 0
        [mixCost,mixScore,mixWeight] = mixture(residual,means,sigmas,probabilities);
        cost = (1-fraction)*cost+fraction*mixCost;
        score = (1-fraction)*score+fraction*mixScore;
        weight = (1-fraction)*weight+fraction*mixWeight;
    end
end
end

function [cost,score,weight] = mixture(residual,means,sigmas,probabilities)
difference = residual(:)-means;
precision = 1./sigmas.^2;
logTerms = log(probabilities./sigmas)-0.5*difference.^2.*precision;
peak = max(logTerms,[],2);
terms = exp(logTerms-peak);
normalizer = sum(terms,2);
responsibility = terms./normalizer;
cost = reshape(-peak-log(normalizer),size(residual));
score = reshape(sum(responsibility.*difference.*precision,2),size(residual));
weight = reshape(responsibility*precision',size(residual));
end

function [cost,score,weight] = huber(residual,sigma,cutoff)
standardized = residual/sigma;
clipped = min(abs(standardized),cutoff);
cost = clipped.*(abs(standardized)-0.5*clipped);
weight = min(1,cutoff./max(abs(standardized),eps))/sigma^2;
score = weight.*residual;
end
