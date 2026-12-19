function [p, info] = fun_NLS(A, d, phase, wavelength, C, seed, opts)
% Joint range/PDOA Levenberg-Marquardt for a single epoch.
% A, d, wavelength and p use one length unit. Phase is unwrapped radians,
% with one value per antenna and phase(j) = (r(1)-r(j))*2*pi/wavelength.
% C is the SPD covariance of [d(:); phase(2:end)*wavelength/(2*pi)]
% in squared length units. Phase(1) is the zero reference.
% KnownZ fixes world z. Side = +/-1 selects the side of the horizontal
% array plane z=PlaneZ. Read info.converged before using a best iterate.
arguments
    A (:,3) double {mustBeReal, mustBeFinite}
    d double
    phase double
    wavelength (1,1) double {mustBeReal, mustBeFinite, mustBePositive}
    C (:,:) double {mustBeReal, mustBeFinite}
    seed double
    opts.KnownZ double {mustBeReal, mustBeFinite} = []
    opts.PlaneZ (1,1) double {mustBeReal, mustBeFinite} = 0
    opts.Side (1,1) double {mustBeMember(opts.Side, [-1 1])} = 1
    opts.RangeBias (1,1) double {mustBeReal, mustBeFinite} = 0
    opts.ElevationBias (1,1) double {mustBeReal, mustBeFinite} = 0
    opts.Huber (1,1) double {mustBeReal, mustBePositive} = Inf
    opts.MaxIterations (1,1) double {mustBeInteger, mustBeNonnegative} = 80
    opts.GradientTolerance (1,1) double {mustBeReal, mustBeFinite, mustBePositive} = 1e-7
end
clock = tic;
n = size(A,1);
k = wavelength/(2*pi);
baselines = A(2:end,:)-A(1,:);
d = d(:);
phase = phase(:);
seed = seed(:);
assert(n >= 3 && numel(d) == n && numel(phase) == n && numel(seed) == 3, ...
    'fun_NLS:Dimensions', 'Expected at least three antennas and one range and phase per antenna.');
assert(isequal(size(C), [2*n-1 2*n-1]) && issymmetric(C), ...
    'fun_NLS:Covariance', 'C must be a symmetric (2*n-1)-by-(2*n-1) matrix.');
[L, flag] = chol(C, 'lower');
assert(flag == 0, 'fun_NLS:Covariance', 'C must be positive definite.');
fixed = ~isempty(opts.KnownZ);
assert(~fixed || (isscalar(opts.KnownZ) && opts.Side*(opts.KnownZ-opts.PlaneZ) >= 0), ...
    'fun_NLS:Height', 'KnownZ must be scalar and on the selected side.');

p = nan(1,3);
info = struct('converged', false, 'status', "invalid_measurement", 'iterations', 0, ...
    'acceptedSteps', 0, 'initialCost', NaN, 'cost', NaN, 'seconds', NaN);
if ~isreal(d) || ~isreal(phase) || any(~isfinite([d; phase])) || phase(1) ~= 0
    info.seconds = toc(clock);
    return
end
if ~isreal(seed) || any(~isfinite(seed))
    info.status = "invalid_seed";
    info.seconds = toc(clock);
    return
end
if fixed
    seed(3) = opts.KnownZ;
    free = 1:2;
else
    % Use positive distance from the plane for either physical side.
    seed(3) = abs(seed(3)-opts.PlaneZ);
    free = 1:3;
end
x = seed(free);
[cost, r, J] = model(x);
info.initialCost = cost;
info.status = "iteration_limit";
mu = 1e-3;
rejectionMultiplier = 2;
for trial = 0:opts.MaxIterations
    if ~isfinite(cost) || any(~isfinite(J), 'all')
        info.status = "nonfinite_model";
        break
    end
    g = J'*r;
    H = J'*J;
    atBound = ~fixed && x(3) == 0 && g(3) >= 0;
    active = free;
    if ~fixed && x(3) == 0 && all(J(:,3) == 0)
        % Planar ranges have zero first derivative on the plane. Try an
        % inward range-scale probe before declaring a degenerate iterate.
        inward = x;
        inward(3) = max(1e-3, 0.01*median(abs(d)));
        [inwardCost, inwardR, inwardJ] = model(inward);
        if trial < opts.MaxIterations && inwardCost < cost
            x = inward;
            cost = inwardCost;
            r = inwardR;
            J = inwardJ;
            info.iterations = trial+1;
            info.acceptedSteps = info.acceptedSteps+1;
            continue
        end
    end
    if atBound
        active = 1:2;
    end
    % Relative to the linearized gradient scale, in whitened units.
    if norm(g(active), Inf) <= opts.GradientTolerance*max(1, sqrt(2*cost))
        if rank(J(:,active)) == numel(active)
            info.status = "converged";
            info.converged = true;
        else
            info.status = "rank_deficient";
        end
        break
    end
    if trial == opts.MaxIterations
        break
    end
    info.iterations = trial+1;

    dampedH = H + mu*diag(max(diag(H), 1e-12));
    step = zeros(size(x));
    step(active) = -(dampedH(active,active)\g(active));
    if ~fixed && x(3)+step(3) < 0
        step(3) = -x(3);
        step(1:2) = -(dampedH(1:2,1:2)\(g(1:2)+dampedH(1:2,3)*step(3)));
    end
    candidate = x+step;
    [newCost, newR, newJ] = model(candidate);
    predicted = -g'*step - 0.5*(step'*(H*step));
    if predicted > 0 && isfinite(newCost) && (cost-newCost)/predicted > 1e-4
        gain = (cost-newCost)/predicted;
        x = candidate;
        cost = newCost;
        r = newR;
        J = newJ;
        info.acceptedSteps = info.acceptedSteps+1;
        mu = max(1e-12, mu*max(1/3, 1-(2*gain-1)^3));
        rejectionMultiplier = 2;
    else
        % At roundoff, the cost can stop decreasing before the gradient test.
        if norm(step, Inf) <= 1e-10*max(1, norm(x, Inf)) && ...
                abs(cost-newCost) <= 32*eps(max(1,cost))
            if norm(g(active), Inf) <= sqrt(eps)*max(1, norm(J(:,active), 1)*norm(r,Inf)) ...
                    && rank(J(:,active)) == numel(active)
                info.status = "converged_roundoff";
                info.converged = true;
            else
                info.status = "stalled";
            end
            break
        end
        mu = mu*rejectionMultiplier;
        rejectionMultiplier = 2*rejectionMultiplier;
        if mu > 1e16
            info.status = "damping_limit";
            break
        end
    end
end
if isfinite(cost)
    p = worldPosition(x);
    info.cost = cost;
end
info.seconds = toc(clock);

    function xyz = worldPosition(q)
        if fixed
            xyz = [q', opts.KnownZ];
        else
            xyz = [q(1:2)', opts.PlaneZ+opts.Side*q(3)];
        end
    end

    function [f, weightedR, weightedJ] = model(q)
        delta = worldPosition(q)-A;
        range = vecnorm(delta, 2, 2);
        rangeJ = delta./max(range, eps);
        rangeMean = range+opts.RangeBias;
        meanJ = rangeJ;
        if opts.ElevationBias ~= 0
            horizontal = hypot(delta(:,1), delta(:,2));
            elevation = atan2(delta(:,3), horizontal);
            rangeMean = rangeMean+opts.ElevationBias*(1-2*elevation/pi);
            elevationJ = [-delta(:,3).*delta(:,1:2)./max(horizontal, eps), horizontal] ...
                ./max(range.^2, eps);
            meanJ = meanJ-2*opts.ElevationBias/pi*elevationJ;
        end
        % Difference of squares avoids subtracting nearly equal ranges.
        rangeSum = max(range(1)+range(2:end), eps);
        difference = sum(baselines.*(delta(1,:)+delta(2:end,:)),2)./rangeSum;
        differenceJ = (2*baselines-difference.*(rangeJ(1,:)+rangeJ(2:end,:)))./rangeSum;
        e = L\[rangeMean-d; difference-k*phase(2:end)];
        WJ = L\[meanJ; differenceJ];
        if ~fixed
            WJ(:,3) = opts.Side*WJ(:,3);
        end
        % Optional Huber loss on Cholesky-whitened components (IRLS model).
        clipped = min(abs(e), opts.Huber);
        f = sum(clipped.*(abs(e)-0.5*clipped));
        scale = sqrt(min(1, opts.Huber./max(abs(e), eps)));
        weightedR = scale.*e;
        weightedJ = scale.*WJ(:,free);
    end
end
