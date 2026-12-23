function draw_manuscript_comparison(panels,experiment,shape,output)
% Render the scored frames from the main comparison, using shared method colors.
keys = ["Mixture-slide-window","I","II","III","IV","V","VI","VII","VIII","WNLS-LM","Gaussian-MAP"];
labels = ["MLTO-SW","TA-RGA","AH-RGA","TA-LA","AH-LA","PCTOA", ...
    "TA-AGDOA","AH-AGDOA","PCTOA-GDOA","WNLS-LM","Gaussian-MAP"];
colors = [0.81 0.13 0.20; 0.14 0.48 0.70; 0.14 0.48 0.70; ...
    0.20 0.66 0.72; 0.20 0.66 0.72; 0.16 0.56 0.29; ...
    0.73 0.42 0.10; 0.73 0.42 0.10; 0.64 0.34 0.66; 0.24 0.27 0.41; 0.08 0.46 0.44];
styles = {'-','--','--',':',':','-.','--','--',':','-.','--'};
for k = 1:numel(panels)
    [found,panels{k}.ids] = ismember(panels{k}.keys,keys);
    assert(all(found));
end
allPanels = [panels{:}];
ids = unique([allPanels.ids]);
legendColumns = numel(ids)+1;
legendBottom = .925;
if experiment=="9C"
    file = 'r21_distance.pdf';
    fig = makeFigure([760 530]);
    legendColumns = 3;
    legendBottom = .845;
    r = panels{1};
    ax = makeAxes(fig,[.075 .14 .365 .655]);
    trajectories(ax,r,1:numel(r.ids),colors,styles,positionBounds(panels),'(a) Positioning trajectory');
    view(ax,12,12);
    anchorInset(fig,r.anchors,[.345 .645 .085 .10]);
    ax = makeAxes(fig,[.55 .51 .42 .285]);
    boxes(ax,r.errors(:,:,1),r.ids,colors,'(b) Position error [cm]');
    ax = makeAxes(fig,[.55 .14 .42 .285]);
    distance = vecnorm(r.truth-mean(r.anchors,1),2,2);
    for k = [2:numel(r.ids),1]
        j = r.ids(k);
        plot(ax,distance,r.errors(:,k,1),styles{j},'Color',colors(j,:),'LineWidth',1+0.6*(j==1));
    end
    xlabel(ax,'Reference distance [cm]'); ylabel(ax,'Position error [cm]');
    title(ax,'(c) Position error versus distance');
elseif experiment=="10A"
    file = 'r21_figure_11.pdf';
    fig = makeFigure([540 750]);
    legendColumns = 3;
    legendBottom = .925;
    r = panels{1};
    plotOrder = [2 1 3];
    r.truth = r.truth(:,plotOrder);
    r.positions = r.positions(:,plotOrder,:);
    r.anchors = r.anchors(:,plotOrder);
    bounds = positionBounds({r});
    for k = 1:numel(r.ids)
        column = mod(k-1,2);
        row = floor((k-1)/2);
        ax = makeAxes(fig,[.11+.49*column,.753-.163*row,.372,.119]);
        trajectories(ax,r,k,colors,styles,bounds,labels(r.ids(k)));
        ylabel(ax,'X [cm]');
        set(ax,'YDir','normal');
        if row<2
            xlabel(ax,''); xticklabels(ax,[]);
        else
            xlabel(ax,'Y [cm]');
        end
    end
    anchorInset(fig,r.anchors,[.69 .42 .17 .10]);
    headings = ["Position [cm]","Distance [cm]","Azimuth [deg]","Elevation [deg]"];
    for k = 1:numel(headings)
        ax = makeAxes(fig,[.145+.47*mod(k-1,2),.062+.143*(k<=2),.315,.105]);
        boxes(ax,r.errors(:,:,k),r.ids,colors,headings(k));
    end
elseif startsWith(experiment,"10")
    file = 'r21_figure_12.pdf';
    r = panels{1};
    columns = 4;
    rows = ceil(numel(r.ids)/columns);
    fig = makeFigure([1460 530+280*(rows-1)]);
    bounds = positionBounds(panels);
    for k = 1:numel(r.ids)
        column = mod(k-1,columns);
        row = floor((k-1)/columns);
        ax = makeAxes(fig,[.065+.92*column/columns,.675-.292*row,.74/columns,.168]);
        trajectories(ax,r,k,colors,styles,bounds,labels(r.ids(k)));
    end
    if mod(numel(r.ids),columns)~=0
        anchorInset(fig,r.anchors,[.065+.92*(columns-1)/columns+.06 .39 .08 .13]);
    end
    errorRow(fig,r,.04,.16,.88,colors);
else
    shapeIndex = find(shape==["circle","squar","triangular"]);
    if experiment=="9D", numbers = [8 14 15]; else, numbers = [16 9 17]; end
    file = sprintf('r21_figure_%02d.pdf',numbers(shapeIndex));
    fig = makeFigure([1520 700]);
    bounds = positionBounds(panels);
    arrayLabels = ["(a) Rectangular","(b) Right angle","(c) Triangular","(d) Quadrilateral"];
    for k = 1:4
        r = panels{k};
        x = .043 + .243*(k-1);
        ax = makeAxes(fig,[x .51 .194 .34]);
        trajectories(ax,r,1:numel(r.ids),colors,styles,bounds,arrayLabels(k));
        anchorInset(fig,r.anchors,[x+.139 .728 .056 .085]);
        errorGrid(fig,r,x,colors);
    end
end
cleanup = onCleanup(@()close(fig)); %#ok<NASGU>
methodLegend(fig,ids,labels,colors,styles,legendColumns,legendBottom);
exportgraphics(fig,fullfile(output,file),'ContentType','vector');
fprintf('Exported %s\n',file);
end

function fig = makeFigure(dimensions)
fig = figure('Visible','off','Position',[50 50 dimensions],'Color','w');
end

function ax = makeAxes(fig,location)
ax = axes(fig,'Position',location,'FontSize',13,'Box','on','NextPlot','add');
grid(ax,'on');
end

function bounds = positionBounds(panels)
points = [];
for k = 1:numel(panels)
    r = panels{k};
    points = [points;r.truth;reshape(permute(r.positions,[1 3 2]),[],3)]; %#ok<AGROW>
end
minima = min(points,[],1);
maxima = max(points,[],1);
margin = max(0.05*(maxima-minima),2);
bounds = [minima-margin;maxima+margin];
end

function trajectories(ax,r,slots,colors,styles,bounds,heading)
path(ax,r.truth,r.use3D,'-',[0 0 0],1.3);
for k = [slots(slots~=1),slots(slots==1)]
    j = r.ids(k);
    path(ax,r.positions(:,:,k),r.use3D,styles{j},colors(j,:),1.0+0.6*(j==1));
end
axis(ax,'equal');
xlim(ax,bounds(:,1)'); ylim(ax,bounds(:,2)');
xlabel(ax,'X [cm]'); ylabel(ax,'Y [cm]');
set(ax,'YDir','reverse');
if r.use3D
    zlim(ax,bounds(:,3)'); zlabel(ax,'Z [cm]');
    set(ax,'ZDir','reverse'); view(ax,42,27);
end
title(ax,heading,'FontSize',15,'FontWeight','normal');
end

function path(ax,xyz,use3D,style,color,width)
if use3D
    plot3(ax,xyz(:,1),xyz(:,2),xyz(:,3),style,'Color',color,'LineWidth',width);
else
    plot(ax,xyz(:,1),xyz(:,2),style,'Color',color,'LineWidth',width);
end
end

function anchorInset(fig,anchors,location)
ax = axes(fig,'Position',location,'Color','w','Box','on','YDir','reverse','XTick',[],'YTick',[]);
plot(ax,anchors(:,1),anchors(:,2),'k.','MarkerSize',10);
axis(ax,'equal'); axis(ax,'tight');
center = mean(anchors(:,1:2),1);
radius = max(abs(anchors(:,1:2)-center),[],'all')+1;
xlim(ax,center(1)+[-radius radius]); ylim(ax,center(2)+[-radius radius]);
set(ax,'XTick',[],'YTick',[],'YDir','reverse','Box','on');
title(ax,'Array','FontSize',11,'FontWeight','normal');
end

function errorGrid(fig,r,x,colors)
headings = ["Position [cm]","Distance [cm]","Azimuth [deg]","Elevation [deg]"];
for k = 1:4
    ax = makeAxes(fig,[x+.110*mod(k-1,2),.078+.169*(k<=2),.087,.12]);
    boxes(ax,r.errors(:,:,k),r.ids,colors,headings(k));
end
end

function errorRow(fig,r,y,depth,width,colors)
headings = ["Position [cm]","Distance [cm]","Azimuth [deg]","Elevation [deg]"];
for k = 1:4
    ax = makeAxes(fig,[.065+(k-1)*.235,y+.035,width/4-.045,depth]);
    boxes(ax,r.errors(:,:,k),r.ids,colors,headings(k));
end
end

function boxes(ax,errors,ids,colors,heading)
upperWhisker = 0;
for k = 1:numel(ids)
    magnitudes = errors(isfinite(errors(:,k)),k);
    assert(~isempty(magnitudes));
    quartiles = prctile(magnitudes,[25 75]);
    upperWhisker = max(upperWhisker,max(magnitudes(magnitudes<=quartiles(2)+1.5*diff(quartiles))));
    boxchart(ax,k*ones(size(magnitudes)),magnitudes,'BoxFaceColor',colors(ids(k),:), ...
        'MarkerStyle','none','BoxWidth',0.65);
end
xlim(ax,[0.4,numel(ids)+0.6]); xticks(ax,[]);
if upperWhisker>0, ylim(ax,[0 1.08*upperWhisker]); end
title(ax,heading,'FontSize',14,'FontWeight','normal');
end

function methodLegend(fig,ids,labels,colors,styles,columns,bottom)
ax = axes(fig,'Position',[0 0 1 1],'Visible','off','NextPlot','add');
handles = gobjects(1,numel(ids)+1);
for k = 1:numel(ids)
    j = ids(k);
    handles(k) = plot(ax,nan,nan,styles{j},'Color',colors(j,:),'LineWidth',1.7);
end
handles(end) = plot(ax,nan,nan,'k-','LineWidth',1.7);
key = legend(ax,handles,[labels(ids),"Reference"],'Interpreter','none','Box','off', ...
    'Orientation','horizontal','NumColumns',columns,'FontSize',14,'Location','north');
key.Units = 'normalized';
key.Position(2) = bottom;
end
