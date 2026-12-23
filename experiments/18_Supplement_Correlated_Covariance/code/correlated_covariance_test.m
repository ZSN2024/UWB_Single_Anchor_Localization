function correlated_covariance_test(output)
% Independent Gaussian calibration and test draws with range/phase correlation.
A = [0,0,0;8,0,0;0,8,0;8,8,0];
wavelength = 6; lag = 5; N = 180; calibrationN = 4000;
angle = (0:N-1)'*2*pi/N;
truth = [90*cos(angle),70*sin(angle),120+zeros(N,1)];
delta = reshape(truth,N,1,3)-reshape(A,1,4,3);
ranges = sqrt(sum(delta.^2,3));
rangeMean = 8*sqrt(pi/2)+1;
elevation = atan2(delta(:,:,3),hypot(delta(:,:,1),delta(:,:,2)));
means = [ranges+rangeMean+3*(1-2*elevation/pi),ranges(:,1)-ranges(:,2:end)];
sigma = [repmat(sqrt(100+(2-pi/2)*64+99),1,4), ...
    repmat(wavelength/360*sqrt(36+0.1*324),1,3)];
methods = ["WNLS-diagonal","WNLS-full","MAP-diagonal","MAP-full","MLTO-SW"];
metrics = table(); audit = table(); diagnostics = table();
for seed = 7311:7314
    for correlation = [0,0.4,0.8]
        trueC = diag(sigma)*((1-correlation)*eye(7)+correlation*ones(7))*diag(sigma);
        factor = chol(trueC,'lower');
        rng(seed+100000,'twister');
        calibration = randn(calibrationN,7)*factor';
        offset = mean(calibration,1);
        fullC = cov(calibration);
        diagonalC = diag(diag(fullC));
        rng(seed,'twister');
        observations = means+randn(N,7)*factor'-offset;
        d = observations(:,1:4);
        phase = [zeros(N,1),observations(:,5:7)*2*pi/wavelength];
        xy = (2*A(2:end,1:2)\(sum(A(2:end,:).^2,2)+d(:,1)'.^2-d(:,2:end)'.^2))';
        initial = [xy,truth(:,3)];
        estimates = nan(N,3,5);
        for frame = 1:N
            for method = 1:2
                C = diagonalC; if method==2, C = fullC; end
                [p,info] = fun_NLS(A,d(frame,:),phase(frame,:),wavelength,C,initial(frame,:), ...
                    KnownZ=120,RangeBias=rangeMean,ElevationBias=3);
                estimates(frame,:,method) = p;
                diagnostics = [diagnostics;stateRow(seed,correlation,methods(method),frame, ...
                    all(isfinite(p)),info.converged,info.status,info.iterations,NaN,NaN,NaN)]; %#ok<AGROW>
            end
        end
        % All trajectory methods receive the same range-initialized WNLS seed.
        initial = estimates(:,:,1);
        for method = 3:5
            previous = zeros(0,3);
            for arrival = 1:N
                frames = max(1,arrival-29):arrival;
                overlap = numel(frames)-1;
                warm = [previous(end-overlap+1:end,:);initial(arrival,:)];
                C = diagonalC; if method==4, C = fullC; end
                loss = "wnls"; if method==5, loss = "mixture"; C = []; end
                [p,info] = fun_joint_trajectory(A,d(frames,:),phase(frames,:),wavelength,warm, ...
                    120,loss,0.15,true,C);
                previous = p;
                if arrival>lag, estimates(arrival-lag,:,method) = p(end-lag,:); end
                diagnostics = [diagnostics;stateRow(seed,correlation,methods(method),arrival, ...
                    info.finiteOutput,info.converged,info.stopReason,info.iterations, ...
                    info.gradientInfNorm,info.projectedGradientInfNorm,info.damping)]; %#ok<AGROW>
            end
        end
        for method = 1:5
            p = estimates(1:N-lag,:,method);
            error = vecnorm(p-truth(1:N-lag,:),2,2);
            metrics = [metrics;table(seed,correlation,methods(method),N-lag, ...
                nnz(all(isfinite(p),2)),sqrt(mean(error.^2)),prctile(error,95), ...
                'VariableNames',{'Seed','Correlation','Method','Scored','FiniteOutputs','RMSE_cm','P95_cm'})]; %#ok<AGROW>
        end
        audit = [audit;table(seed,correlation,calibrationN,N,min(eig(fullC)), ...
            norm(fullC-trueC,'fro')/norm(trueC,'fro'), ...
            'VariableNames',{'Seed','Correlation','CalibrationN','TestN','MinEigenvalue','RelativeCovarianceError'})]; %#ok<AGROW>
        save(fullfile(output,sprintf('covariance_seed_%d_rho_%.1f.mat',seed,correlation)), ...
            'calibration','trueC','fullC','diagonalC','offset','observations','truth','estimates','A');
    end
end
writetable(metrics,fullfile(output,'covariance_sensitivity.csv'));
writetable(audit,fullfile(output,'calibration_audit.csv'));
writetable(diagnostics,fullfile(output,'solver_diagnostics.csv'));
[g,rho,method] = findgroups(metrics.Correlation,metrics.Method);
summary = table(rho,method,splitapply(@mean,metrics.RMSE_cm,g),splitapply(@std,metrics.RMSE_cm,g), ...
    'VariableNames',{'Correlation','Method','MeanRMSE_cm','SD_cm'});
writetable(summary,fullfile(output,'covariance_summary.csv'));
disp(summary);
end

function row = stateRow(seed,rho,method,arrival,finite,converged,reason,iterations,gradient,projected,damping)
row = table(seed,rho,method,arrival,finite,converged,string(reason),iterations,gradient,projected,damping, ...
    'VariableNames',{'Seed','Correlation','Method','Arrival','FiniteOutput','Converged','StopReason', ...
    'Iterations','GradientInfNorm','ProjectedGradientInfNorm','Damping'});
end
