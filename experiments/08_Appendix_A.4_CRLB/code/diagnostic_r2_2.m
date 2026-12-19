function diagnostic_r2_2(output)
% Reproduce the numerical checks in Appendix A.4. No datasets are needed.
previousRng = rng;
restoreRng = onCleanup(@() rng(previousRng)); %#ok<NASGU>
rng(3042, 'twister');

A = 0.05 * [0 0 0; 1 0 0; 0 1 0; 1 1 0];
p = [0.20 -0.10 1.00];
u = p - A;
J = u ./ vecnorm(u,2,2);
H = [ones(3,1), -eye(3)];
B = [zeros(1,3); eye(3)];
k = 0.06/(2*pi);
T = [ones(4,1), -k*B];
sigmaR = 0.1;
sigmaPhi = deg2rad(6);
Sphi = sigmaPhi^2 * (H*H');
cross = [0.25*sigmaR*sqrt(Sphi(1,1)); 0; 0];
S = [sigmaR^2, cross'; cross, Sphi];
Q = T*S*T';
Qexpanded = sigmaR^2*ones(4)+k^2*B*Sphi*B' ...
    -k*(ones(4,1)*cross'*B'+B*cross*ones(1,4));
assert(norm(Qexpanded-Q,'fro')/norm(Q,'fro') < 1e-12);
samples = randn(200000,4)*chol(S);
correctedErrors = samples*T';
relativeError = norm(cov(correctedErrors)-Q,'fro')/norm(Q,'fro');
assert(relativeError < 0.015, 'Covariance propagation check failed.');
Jraw = [J(1,:); H*J/k];
Iraw = fisher(Jraw,S);
Icorrected = fisher(J,Q);
assert(norm(T*Jraw-J,'fro') < 1e-12);
informationError = norm(Iraw-Icorrected,'fro')/norm(Iraw,'fro');
assert(informationError < 1e-9);
% GLS in the linearized Gaussian model at p has covariance Icorrected^-1.
L = chol(Q,'lower');
positionErrors = ((L\J)\(L\correctedErrors'))';
bound = Icorrected\eye(3);
Lbound = chol((bound+bound')/2,'lower');
standardizedErrors = (Lbound\positionErrors')';
boundError = norm(cov(standardizedErrors)-eye(3),'fro')/sqrt(3);
assert(boundError < 0.015, 'Linearized GLS covariance disagrees with the bound.');
for col = 1:3
    offset = 1e-5*eye(3);
    forward = vecnorm(p+offset(col,:)-A,2,2);
    backward = vecnorm(p-offset(col,:)-A,2,2);
    assert(norm((forward-backward)/2e-5-J(:,col),inf) < 1e-8);
end
assert(rank(ones(4)) == 1 && rank([A,ones(4,1)]) == 3);
assert(rank(J) == 3 && rank(J(:,1:2)) == 2);
fprintf('G2 covariance Monte Carlo relative error %.5f\n',relativeError);
fprintf('G2 raw vs corrected Fisher relative error %.3e\n',informationError);
fprintf('G2 standardized linearized GLS covariance relative error %.5f\n',boundError);
fprintf('G2 linearized GLS position SD (m): %s\n',mat2str(std(positionErrors),6));
fprintf('G2 predicted position SD (m): %s\n',mat2str(sqrt(diag(bound))',6));
for height = [1 0.1 0.01 0]
    offset = [p(1:2),height]-A;
    Jheight = offset./vecnorm(offset,2,2);
    whitened = L\Jheight;
    singularValues = svd(whitened);
    expectedRank = 2+(height~=0);
    assert(rank(whitened) == expectedRank);
    fprintf('G2 height %.2f m, Fisher rank %d, minimum eigenvalue %.6g m^-2\n', ...
        height,rank(whitened),singularValues(end)^2);
end
collinear = [0;0.05;0.1;0.15]*[1 0 0];
offset = p-collinear;
assert(rank(L\(offset./vecnorm(offset,2,2))) == 2);
assert(isequal(vecnorm(p-A,2,2),vecnorm(p.*[1 1 -1]-A,2,2)));
fprintf('G2 collinear rank 2 and equal mirrored ranges verified.\n');
fprintf('G2 phase SD (deg), cond(Q), cond(Fisher), min/max eig(Fisher difference), bound ratio\n');
Itoa = fisher(J,sigmaR^2*eye(4));
comparison = [];
for phaseDeg = [1 6 30 180 720]
    Sphi = deg2rad(phaseDeg)^2 * (H*H');
    Q = T*blkdiag(sigmaR^2,Sphi)*T';
    Icorrected = fisher(J,Q);
    delta = eig(Icorrected-Itoa);
    ratio = sqrt(trace(Icorrected\eye(3))/trace(Itoa\eye(3)));
    fprintf('%4d %12.4g %12.4g %12.4g %12.4g %9.4f\n', ...
        phaseDeg,cond(Q),cond(Icorrected),min(delta),max(delta),ratio);
    comparison = [comparison;phaseDeg,cond(Q),cond(Icorrected),min(delta),max(delta),ratio];
end
if nargin>0
    writetable(array2table(comparison,'VariableNames',{'PhaseSD_deg','CovarianceCondition', ...
        'InformationCondition','MinInformationDifference','MaxInformationDifference','BoundRatio'}), ...
        fullfile(output,'CRLB_comparison.csv'));
    writetable(table((1:3)',sqrt(diag(bound)),std(positionErrors)', ...
        'VariableNames',{'Coordinate','PredictedSD_m','EmpiricalSD_m'}),fullfile(output,'CRLB_GLS.csv'));
    save(fullfile(output,'CRLB_data.mat'),'A','p','J','S','T','bound','relativeError','informationError','boundError','comparison');
end
end

function I = fisher(J,Q)
whitened = chol(Q,'lower')\J;
I = whitened'*whitened;
end
