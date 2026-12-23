function [phase,confirmed,info] = resolve_phase_temporal(wrapped,ranges,A,wavelength,noise)
% Causal integer hypotheses. No true positions or true phases are supplied.
% Consecutive phase changes, including measurement noise, must stay below pi.
assert(height(A)==4 && size(wrapped,2)==3 && all(A(:,3)==0) && all(A(1,:)==0));
assert(height(ranges)==height(wrapped) && size(ranges,2)==height(A));
assert(all(isfinite([wrapped,ranges]),'all'));
n=height(wrapped); continuous=unwrap(wrapped,[],1);
baseline=vecnorm(A(2:end,:)-A(1,:),2,2)'; scale=wavelength/(2*pi);
if nargin<5
    noise=struct('phaseSD_deg',sqrt(6^2+0.1*18^2),'rangeMean',8*sqrt(pi/2)+1, ...
        'elevationBias',3,'rangeScale',16);
end
phaseSigma=scale*noise.phaseSD_deg*pi/180;
maxCycle=ceil(max(baseline)/wavelength+0.5);
[a,b,c]=ndgrid(-maxCycle:maxCycle);
offsets=[a(:),b(:),c(:)];
possible=all(abs(wrapped(1,:)+2*pi*offsets)<=baseline/scale+3*phaseSigma/scale,2);
offsets=offsets(possible,:); assert(~isempty(offsets));
cost=zeros(height(offsets),1); phase=nan(size(wrapped));
confirmed=false(n,1); winner=zeros(n,1); margin=zeros(n,1); streak=0;
geometry=2*(A(2:end,1:2)-A(1,1:2));
rangeMean=noise.rangeMean;
radial=max(1,median(ranges,2)-rangeMean-noise.elevationBias/2);
for t=1:n
    path=scale*(continuous(t,:)+2*pi*offsets);
    excess=max(0,abs(path)-baseline);
    physicalCost=sum((excess/phaseSigma).^2,2);
    rhs=sum(A(2:end,:).^2,2)'+2*radial(t)*path-path.^2;
    xy=(geometry\rhs')';
    geometryCost=sum(((xy*geometry'-rhs)/(2*radial(t)*phaseSigma)).^2,2);
    heightCost=(max(0,vecnorm(xy,2,2)-radial(t))/phaseSigma).^2;
    z=sqrt(max(1e-8,radial(t)^2-sum(xy.^2,2)));
    delta=reshape([xy,z],[],1,3)-reshape(A,1,[],3);
    predicted=sqrt(sum(delta.^2,3));
    elev=atan2(z,max(sqrt(sum(delta(:,:,1:2).^2,3)),eps));
    residual=(predicted+rangeMean+noise.elevationBias*(1-2*elev/pi)-ranges(t,:))/noise.rangeScale;
    rangeCost=sum(2*(sqrt(1+residual.^2)-1),2);
    cost=cost+physicalCost+geometryCost+heightCost+rangeCost;
    [sorted,order]=sort(cost); winner(t)=order(1);
    if numel(order)>1, margin(t)=sorted(2)-sorted(1); else, margin(t)=Inf; end
    if t>1 && winner(t)==winner(t-1), streak=streak+1; else, streak=1; end
    phase(t,:)=continuous(t,:)+2*pi*offsets(winner(t),:);
    confirmed(t)=streak>=2;
end
info=struct('continuous',continuous,'offsets',offsets,'winner',winner, ...
    'margin',margin,'candidateCount',height(offsets),'finalCost',cost);
end
