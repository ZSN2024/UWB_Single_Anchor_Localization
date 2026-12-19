function [P,An,angle] = fun_I(A,d,dphi,mode,wavelength)
% RGA for the square and right-angle array layouts.
    phaseRange = dphi(:)*wavelength/(2*pi);
    if mode == 1
        xPairs = [1 2; 3 4];
        yPairs = [1 3; 2 4];
    elseif mode == 2
        xPairs = [1 2; 2 3];
        yPairs = [1 4];
    else
        error('G1:UnsupportedRGAMode','Algorithm I supports modes 1 and 2.');
    end
    q = [axisProjection(xPairs,1),axisProjection(yPairs,2)];
    % Keep noisy directions real and leave a margin for height inversion.
    maxHorizontal = sqrt(1-0.01^2);
    if norm(q) > maxHorizontal
        q = q*(maxHorizontal/norm(q));
    end
    u = [q,sqrt(1-dot(q,q))];
    P = mean(A,1)+mean(d)*u;
    An = [atan2d(u(2),u(1)),asind(u(3)),mean(d)];
    angle = asind(q);

    function component = axisProjection(pairs,axis)
        i = pairs(:,1);
        j = pairs(:,2);
        projection = (phaseRange(j)-phaseRange(i))./(A(j,axis)-A(i,axis));
        component = sind(mean(asind(min(max(projection,-1),1))));
    end
end
