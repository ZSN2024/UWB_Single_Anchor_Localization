function [P,An,angle] = fun_III(A,d,dphi,mode,wavelength)
% Far-field distance difference equals the baseline projected onto u.
    if mode == 3
        pairs = [1 2; 1 3; 2 3];
    elseif ismember(mode,[1 2 4])
        pairs = [1 2; 1 3; 1 4];
    else
        error('G1:UnsupportedLAMode','Algorithm III supports modes 1 through 4.');
    end
    i = pairs(:,1);
    j = pairs(:,2);
    B = A(j,1:2)-A(i,1:2);
    phase = dphi(:);
    delta = (phase(j)-phase(i))*wavelength/(2*pi);
    if mode == 3 && numel(phase) == 4
        delta(3) = phase(4)*wavelength/(2*pi);
    end
    q = (B\delta).';
    % Use the same grazing-angle margin as Algorithm I.
    maxHorizontal = sqrt(1-0.01^2);
    if norm(q) > maxHorizontal
        q = q*(maxHorizontal/norm(q));
    end
    u = [q,sqrt(1-dot(q,q))];
    P = mean(A,1)+mean(d)*u;
    An = [atan2d(u(2),u(1)),asind(u(3)),mean(d)];
    angle = asind(q);
end
