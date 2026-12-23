function report_phase_figure(output)
% Figure 6. The middle series is derived solely from the four raw ranges.
base=fullfile(output,'gaussian_temporal');
rg=readtable(fullfile(output,'figure6_range_track.csv'));
g=readtable(fullfile(base,'gaussian_temporal_comparison.csv'),'TextType','string');
m=readtable(fullfile(output,'temporal_ambiguity_pooled.csv'),'TextType','string');
rows={g(g.RangeSigma_cm==0.5 & g.Seed==25,:),g(g.RangeSigma_cm==2 & g.Seed==25,:),m(m.Split=="all",:)};
legendText=["raw phase differences","raw ranges","unwrapped phase differences"];
conditions=["Gaussian 0.5 cm","Gaussian 2 cm","Mixed"];
values=zeros(3,3,2); summary=table();
for j=1:3
    t=rows{j}; r=rg(rg.Condition==j,:);
    raw=t(t.Method=="Principal",:); un=t(t.Method=="TemporalHypotheses",:);
    assert(height(r)==raw.Frames && raw.Frames==un.Frames && raw.Pairs==3*height(r));
    values(j,:,1)=[raw.PhaseRMSE_deg,rms(reshape(r{:,7:9},[],1)),un.PhaseRMSE_deg];
    values(j,:,2)=[raw.PositionRMSE_cm,rms(r.PositionError_cm),un.PositionRMSE_cm];
    summary=[summary;table(repmat(conditions(j),3,1),legendText',values(j,:,1)',values(j,:,2)', ...
        'VariableNames',{'Condition','Series','PhaseRMSE_deg','PositionRMSE_cm'})]; %#ok<AGROW>
end
writetable(summary,fullfile(output,'figure6_comparison.csv')); disp(summary);
p=readtable(fullfile(base,'gaussian_0.5_temporal_pairs.csv'),'TextType','string');
f=readtable(fullfile(base,'gaussian_0.5_temporal_positions.csv'),'TextType','string');
a=readtable(fullfile(output,'phase_audit.csv'));
a=a(a.RangeSigma_cm==0.5 & a.Element==4,:);
u=p(p.Method=="TemporalHypotheses" & p.Element==4,:);
assert(isequal(u.Frame,a.Frame) && height(a)==720);
corrected=a.WrappedPhase_rad+2*pi*u.SelectedCycle;
assert(max(abs(rad2deg(corrected-a.TruePhase_rad)-u.UnwrappedError_deg))<1e-7);
fig=figure('Visible','off','Position',[0 0 930 665]);
cleanup=onCleanup(@()close(fig)); %#ok<NASGU>
colors=[0.18 0.38 0.66;0.86 0.41 0.05;0.01 0.51 0.30];
ax=axes(fig,'Position',[.085 .60 .425 .30]); hold on;
plot(a.Frame,a.WrappedPhase_rad,'.','Color',colors(1,:),'MarkerSize',5);
plot(a.Frame,corrected,'.','Color',colors(3,:),'MarkerSize',5);
plot(a.Frame,a.TruePhase_rad,'k--','LineWidth',1.35);
xlim([0 720]); xticks(0:180:720); ylim([-8 8]); yticks(-8:4:8);
ylabel('Phase difference (rad)'); xlabel('Scan'); title('(a) Phase correction, pair 1-4');
styleAxes(ax);
ax=axes(fig,'Position',[.615 .60 .34 .30]); hold on;
r=rg(rg.Condition==1,:); raw=f(f.Method=="Principal",:); un=f(f.Method=="TemporalHypotheses",:);
plot(r.X_cm,r.Y_cm,'.','Color',colors(2,:),'MarkerSize',4);
plot(raw.X_cm,raw.Y_cm,'.','Color',colors(1,:),'MarkerSize',4);
plot(un.X_cm,un.Y_cm,'.','Color',colors(3,:),'MarkerSize',7);
angle=(0:719)'*pi/360; plot(100*cos(angle),100*sin(angle),'k--','LineWidth',1.35);
axis equal; xlim([-120 120]); ylim([-120 120]); xticks(-100:50:100); yticks(-100:50:100);
xlabel('x (cm)'); ylabel('y (cm)'); title('(b) Trajectory'); styleAxes(ax);
labels={'(c) Phase RMSE (deg)','(d) 3D position RMSE (cm)'};
for i=1:2
    ax=axes(fig,'Position',[.078+.502*(i-1) .078 .405 .31]);
    v=values(:,:,i); b=bar(v,1); top=max(v,[],'all');
    for k=1:3
        b(k).FaceColor=colors(k,:); b(k).EdgeColor='none';
        dy=0.02*top+0.075*top*(k==2 & abs(v(:,2)-v(:,1))<.12*top);
        text(b(k).XEndPoints',b(k).YEndPoints'+dy,compose('%.1f',v(:,k)), ...
            'HorizontalAlignment','center','VerticalAlignment','bottom','FontSize',11);
    end
    ylim([0 top*1.26]); xticklabels({'0.5 cm','2 cm','Mixed'});
    title(labels{i}); styleAxes(ax);
end
lg=legend(b,cellstr(legendText),'Orientation','horizontal','Box','off','FontSize',16);
lg.Units='normalized'; lg.Position(1:2)=[(1-lg.Position(3))/2 .941];
exportgraphics(fig,fullfile(output,'phase_resolution_full_track.pdf'),'ContentType','vector');
exportgraphics(fig,fullfile(output,'phase_resolution_full_track.png'),'Resolution',110);
end

function styleAxes(ax)
ax.FontSize=15; ax.FontName='Arial'; ax.Title.FontSize=17; ax.Box='on'; grid(ax,'on');
end
