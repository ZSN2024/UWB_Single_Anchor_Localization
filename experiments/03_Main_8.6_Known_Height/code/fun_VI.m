function [P,An,fit] = fun_VI(A,d,dphi,mode,wavelength,limit,options)
% Fit all antenna-pair phases on the range sphere or known-height plane.
    arguments
        A
        d
        dphi
        mode
        wavelength
        limit
        options.Height = []
        options.InitialAngle = [] % degrees
        options.MaxIterations = 10000
        options.UseTrianglePhase = false
    end
    Pm = mean(A,1);
    dm = mean(d);
    h = options.Height;
    if isempty(options.InitialAngle)
        phase = dphi(1:size(A,1));
        if ismember(mode,[1 2])
            [~,~,angle] = fun_I(A,1,phase,mode,wavelength);
        else
            [~,~,angle] = fun_III(A,1,phase,mode,wavelength);
        end
        angle = deg2rad(angle);
    else
        angle = deg2rad(options.InitialAngle);
    end

    pairs = nchoosek(1:size(A,1),2);
    i = pairs(:,1);
    j = pairs(:,2);
    phase = dphi(:);
    observed = phase(j)-phase(i);
    if mode == 3 && options.UseTrianglePhase && numel(phase) == 4
        observed(3) = phase(4);
    end
    phaseScale = 2*pi/wavelength;
    limit = limit(mode);
    step = deg2rad(0.1);
    [P,residual,J] = evaluate(angle);
    cost = 100*dot(residual,residual);
    for iteration = 1:options.MaxIterations
        if cost <= limit || step <= eps
            break
        end
        gradient = 200*(J.'*residual).';
        gradientNorm = norm(gradient);
        if ~isfinite(gradientNorm) || gradientNorm == 0
            break
        end
        trial = angle-step*gradient/gradientNorm;
        if all(abs(trial) < pi/2) && sum(sin(trial).^2) < 1-0.01^2+eps
            [candidate,trialResidual,trialJ] = evaluate(trial);
            trialCost = 100*dot(trialResidual,trialResidual);
            if trialCost < cost
                P = candidate;
                residual = trialResidual;
                J = trialJ;
                angle = trial;
                cost = trialCost;
                continue
            end
        end
        step = step/2;
    end
    v = P-Pm;
    An = [atan2d(v(2),v(1)),atan2d(v(3),hypot(v(1),v(2))),norm(v)];
    if nargout > 2
        fit = struct('angle',angle,'residual',residual,'jacobian',J,'cost',cost);
    end

    function [point,r,jacobian] = evaluate(a)
        q = sin(a);
        w = sqrt(1-dot(q,q));
        if isempty(h)
            offset = dm*[q,w];
            dPointDQ = dm*[eye(2);-q/w];
        else
            offset = [abs(h)*q/w,h];
            dPointDQ = abs(h)*[eye(2)/w+(q.'*q)/w^3;0 0];
        end
        point = Pm+offset;
        vectors = offset+(Pm-A);
        distances = vecnorm(vectors,2,2);
        % Use the zero subgradient for an antenna at the candidate point.
        unit = vectors./max(distances,realmin);
        % Rationalized range subtraction also behaves well for distant tags.
        difference = sum((A(j,:)-A(i,:)).*(vectors(i,:)+vectors(j,:)),2) ...
            ./(distances(i)+distances(j));
        r = phaseScale*difference-observed;
        jacobian = phaseScale*(unit(i,:)-unit(j,:))*dPointDQ*diag(cos(a));
    end
end
