function [P,An,fit] = fun_VIII(A,d,dphi,mode,wavelength,limit)
% Minimize the squared range residuals in Eqs. (27)-(28).
    [p,~] = fun_V(A,d,dphi,mode,wavelength);
    offsets = [0; reshape(dphi(2:size(A,1)),[],1)];
    corrected = d(1) - wavelength/(2*pi)*offsets;
    residual = sum((p.'-A).^2,2) - corrected.^2;
    cost = sum(residual.^2);
    if nargout > 2
        fit.initialCost = cost;
        fit.initialGradient = 4*(p.'-A).'*residual;
    end
    step = 1;
    iterations = 0;
    accepted = 0;
    while cost > limit(mode) && iterations < 1000 && step > 0.01
        gradient = 4*(p.'-A).'*residual;
        magnitude = norm(gradient);
        if magnitude == 0
            break
        end
        trial = p-step*gradient/magnitude;
        trialResidual = sum((trial.'-A).^2,2) - corrected.^2;
        trialCost = sum(trialResidual.^2);
        if trialCost < cost
            p = trial;
            residual = trialResidual;
            cost = trialCost;
            accepted = accepted+1;
        else
            step = step/2;
        end
        iterations = iterations+1;
    end
    P = p.';
    v = P-mean(A,1);
    An = [atan2d(v(2),v(1)), asind(v(3)/norm(v)), norm(v)];
    if nargout > 2
        fit.cost = cost;
        fit.iterations = iterations;
        fit.accepted = accepted;
    end
end


