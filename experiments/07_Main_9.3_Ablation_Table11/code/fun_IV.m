function [P,An,angle] = fun_IV(A,h,dphi,mode,wavelength)
% h is the signed height relative to the array centroid.
    [~,~,angle] = fun_III(A,1,dphi,mode,wavelength);
    q = sind(angle);
    w = sqrt(1-dot(q,q));
    P = mean(A,1)+[abs(h)*q/w,h];
    An = [atan2d(q(2),q(1)),sign(h)*asind(w),abs(h)/w];
end
