function p = fun_median_phase(A,d,phase,wavelength,side)
% Horizontal array. Phase is unwrapped, reference-minus-element radians.
assert(all(A(:,3) == A(1,3)) && ismember(side,[-1 1]));
a = A-mean(A,1);
delta = -wavelength/(2*pi)*[0; reshape(phase(2:end),[],1)];
referenceRange = median(d(:)-delta);
e = referenceRange+delta;
if any(e <= 0)
    p = nan(1,3);
    return
end
xy = (-2*(a(2:end,1:2)-a(1,1:2)))\ ...
    (delta(2:end).*(e(2:end)+e(1))-sum(a(2:end,1:2).^2,2)+sum(a(1,1:2).^2));
zSquared = mean(e.^2-sum((xy.'-a(:,1:2)).^2,2));
p = [xy.',side*sqrt(max(0,zSquared))]+mean(A,1);
end
