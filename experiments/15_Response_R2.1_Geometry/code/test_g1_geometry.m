function test_g1_geometry
% Run from this workspace with matlab -batch "test_g1_geometry".
    arrays = {[0 0 0;5 0 0;0 5 0;5 5 0], ...
        [0 0 0;5 0 0;10 0 0;0 5 0], ...
        [0 0 0;-5/sqrt(3) 5 0;5/sqrt(3) 5 0], ...
        [0 0 0;8 0 0;-2 5 0;4 3 0]};
    angles = [30 30; -35 25; 42 -31];
    wavelength = 6;
    D = 300;
    limits = 1e-16*ones(1,4);
    idealError = 0;
    jacobianError = 0;
    finiteErrors = zeros(4,4);
    exactRadiusError = zeros(4,1);
    oldMapErrors = zeros(size(angles));
    root = fileparts(fileparts(mfilename('fullpath')));
    archive = fullfile(root,'data','original_algorithms');
    archivePath = tempname;
    package = fullfile(archivePath,'+g1archive');
    mkdir(package);
    cleanupArchive = onCleanup(@() removeArchive(archivePath));
    copyfile(fullfile(archive,'fun_III.m'),package);
    copyfile(fullfile(archive,'fun_IV.m'),package);
    addpath(archivePath);
    labels = {'III revised','IV revised','VI mean range','VI exact radius', ...
        'VII exact height','III archived','IV archived'};
    r2Labels = {'TA-LA (revised)','AH-LA (revised)','TA-AGDOA (mean range)', ...
        'TA-AGDOA (exact radius)','AH-AGDOA (exact height)', ...
        'TA-LA (original)','AH-LA (original)'};
    markers = {'o','s','^','d','v','x','+'};
    colors = [0 .34 .69; .75 .22 .1; .05 .52 .35; .48 .27 .68; ...
        .12 .52 .64; .53 .23 .09; .65 .12 .36];
    positions = zeros(8,3,4);
    archivedErrors = zeros(4,2);
    for mode = 1:4
        A = arrays{mode}+[10 -20 3];
        Pm = mean(A,1);
        for row = 1:size(angles,1)
            q = sind(angles(row,:));
            w = sqrt(1-dot(q,q));
            p = Pm+D*[q,w];
            h = p(3)-Pm(3);
            oldMapErrors(row,:) = [D*abs(prod(cosd(angles(row,:)))-w), ...
                norm(h*tand(angles(row,:))-D*q)];
            phase = (2*pi/wavelength)*(A(:,1:2)-A(1,1:2))*q.';
            exact = [fun_III(A,D,phase,mode,wavelength); ...
                fun_IV(A,h,phase,mode,wavelength)];
            if mode <= 2
                exact = [exact;fun_I(A,D,phase,mode,wavelength); ...
                    fun_II(A,h,phase,mode,wavelength)];
            end
            idealError = max(idealError,max(vecnorm(exact-p,2,2)));
            assert(max(vecnorm(exact-p,2,2)) < 1e-10);
            mirror = p;
            mirror(3) = Pm(3)-h;
            assert(norm(fun_IV(A,-h,phase,mode,wavelength)-mirror) < 1e-10);

            d = vecnorm(p-A,2,2);
            phase = (2*pi/wavelength)*(d(1)-d);
            [pVI,~,fitVI] = fun_VI(A,d,phase,mode,wavelength,limits);
            [pVII,~,fitVII] = fun_VII(A,h,phase,mode,wavelength,limits);
            [pVIExact,~,fitVIExact] = fun_VI(A,D,phase,mode,wavelength,limits);
            assert(norm(pVIExact-p) < 1e-4 && fitVIExact.cost < 1e-11);
            exactRadiusError(mode) = max(exactRadiusError(mode),norm(pVIExact-p));
            assert(norm(pVII-p) < 1e-4 && fitVII.cost < 1e-11);
            assert(norm(fun_VII(A,-h,phase,mode,wavelength,limits)-mirror) < 1e-4);
            assert(abs(norm(pVI-Pm)-mean(d)) < 1e-10 && pVI(3) > Pm(3));
            [~,~,initialVI] = fun_VI(A,d,phase,mode,wavelength,limits,MaxIterations=0);
            assert(fitVI.cost <= initialVI.cost);

            estimates = [fun_III(A,d,phase,mode,wavelength); ...
                fun_IV(A,h,phase,mode,wavelength); pVI; pVIExact; pVII; ...
                g1archive.fun_III(A,d.',phase.',mode,wavelength); ...
                g1archive.fun_IV(A,h,phase.',mode,wavelength)];
            assert(isreal(estimates) && all(isfinite(estimates),'all'));
            errors = vecnorm(estimates-p,2,2).';
            finiteErrors(mode,:) = max(finiteErrors(mode,:),errors([1 2 3 5]));
            archivedErrors(mode,:) = max(archivedErrors(mode,:),errors(6:7));
            if row == 1
                positions(:,:,mode) = [p;estimates];
                fprintf('A%d at (30,30), coordinates and error in cm:\n',mode);
                disp(array2table([[p;estimates],[0;errors.']], ...
                    VariableNames={'x_cm','y_cm','z_cm','error_cm'},RowNames=[{'Truth'},labels]));
            end

            a = deg2rad(angles(row,:)+[3 -2]);
            for height = {[],h,-h}
                [~,~,fit] = fun_VI(A,d,phase,mode,wavelength,limits, ...
                    Height=height{1},InitialAngle=rad2deg(a),MaxIterations=0);
                e = 1e-6;
                fd = zeros(size(fit.jacobian));
                for axis = 1:2
                    da = zeros(1,2);
                    da(axis) = e;
                    fd(:,axis) = (model(a+da,height{1})-model(a-da,height{1}))/(2*e);
                end
                err = max(abs(fd-fit.jacobian),[],'all');
                jacobianError = max(jacobianError,err);
                assert(err < 2e-7);
            end

            phaseRow = phase.';
            if mode == 3
                phaseRow(4) = phase(3)-phase(2);
            end
            legacy = {f1_P(A,d.',phaseRow,mode,wavelength), ...
                f1_TOA_AOA_GA(A,d.',phaseRow,mode,wavelength), ...
                f2_P(A,h,phaseRow,mode,wavelength), ...
                f2_AOA_Height_GA(A,h,phaseRow,mode,wavelength), ...
                f3_P(A,d.',phaseRow,mode,wavelength), ...
                f3_TOA_AOA_AGDOA(A,d.',phaseRow,mode,wavelength), ...
                f5_P(A,phaseRow,mode,wavelength,h), ...
                f5_AOA_Height_AGDOA(A,phaseRow,mode,wavelength,h)};
            assert(all(isfinite([legacy{:}])) && isreal([legacy{:}]));
        end
        outOfDisk = (2*pi/wavelength)*(A(:,1:2)-A(1,1:2))*[1;1];
        P = fun_III(A,D,outOfDisk,mode,wavelength);
        assert(abs((P(3)-Pm(3))/D-0.01) < 1e-10);
        P = fun_IV(A,1,outOfDisk,mode,wavelength);
        assert(isreal(P) && all(isfinite(P)) && abs(P(3)-Pm(3)-1) < 1e-10);
    end
    fprintf('Plane-wave position error max %.3g cm. Phase Jacobian error max %.3g rad/rad.\n', ...
        idealError,jacobianError);
    fprintf('Max finite-baseline position errors (cm), columns III IV VI VII:\n');
    disp(finiteErrors);
    fprintf('Max archived position errors (cm), columns III IV:\n');
    disp(archivedErrors);
    fprintf('Old map errors (cm), columns range and known height:\n');
    disp(oldMapErrors);
    fprintf('Exact-radius VI maximum position error: %.6g cm.\n',max(exactRadiusError));
    results = fullfile(root,'output');
    if ~isfolder(results), mkdir(results); end
    writetable(array2table([angles,oldMapErrors],'VariableNames', ...
        {'Alpha_deg','Beta_deg','OldRangeMapError_cm','OldHeightMapError_cm'}),fullfile(results,'R1_angle_map.csv'));
    writetable(array2table([(1:4)',finiteErrors,exactRadiusError,archivedErrors], ...
        'VariableNames',{'Array','TA_LA_cm','AH_LA_cm','TA_AGDOA_mean_cm','AH_AGDOA_cm', ...
        'TA_AGDOA_exact_cm','Original_TA_LA_cm','Original_AH_LA_cm'}),fullfile(results,'R2_spherical_errors.csv'));
    save(fullfile(results,'geometry_data.mat'),'positions','arrays','angles','finiteErrors', ...
        'oldMapErrors','archivedErrors','idealError','jacobianError');

    fig = figure(Visible='off',Color='w',Position=[100 100 900 300]);
    closeFigure = onCleanup(@() close(fig));
    layout = tiledlayout(fig,1,2,TileSpacing='compact',Padding='compact');
    ax = nexttile(layout);
    bars = bar(ax,oldMapErrors);
    xticks(ax,1:3);
    xticklabels(ax,{'(30, 30)','(-35, 25)','(42, -31)'});
    xlabel(ax,'Signed angles (degrees)');
    ylabel(ax,'Position error (cm)');
    title(ax,'Exact angles');
    hold(ax,'on');
    revised = plot(ax,1:3,zeros(1,3),'kd',MarkerFaceColor='w',Clipping='off');
    legend(ax,[bars(:);revised],{'Old range map','Old height map','Revised maps (<10^{-10} cm)'},Location='northwest');
    ylim(ax,[0 1.4*max(oldMapErrors,[],'all')]);
    grid(ax,'on');
    ax = nexttile(layout);
    floorCm = 1e-4;
    allErrors = [finiteErrors(:,1:3) exactRadiusError finiteErrors(:,4) archivedErrors];
    hold(ax,'on');
    for method = 1:size(allErrors,2)
        plot(ax,(1:4)+(method-4)*0.085,max(allErrors(:,method),floorCm), ...
            markers{method},Color=colors(method,:),MarkerSize=6,LineWidth=1.2);
    end
    set(ax,YScale='log',XTick=1:4,XTickLabel={'A1','A2','A3','A4'});
    ylim(ax,[4e-5 1.5*max(allErrors,[],'all')]);
    xlabel(ax,'Array layout');
    ylabel(ax,'Maximum position error (cm)');
    title(ax,'Exact spherical-wave observations');
    legend(ax,labels,Location='eastoutside');
    grid(ax,'on');

    r2Fig = figure(Visible='off',Color='w',Position=[100 100 650 520]);
    closeR2 = onCleanup(@() close(r2Fig));
    r2Ax = copyobj(ax,r2Fig);
    r2Ax.Position = [.14 .15 .83 .76];
    key = legend(r2Ax,flipud(r2Ax.Children),r2Labels,NumColumns=2, ...
        Location='south',FontSize=9,Interpreter='none');
    drawnow;
    axesBox = r2Ax.Position;
    keyBox = key.Position;
    key.Position = [axesBox(1)+(axesBox(3)-keyBox(3))/2, ...
        axesBox(2)+.075*axesBox(4),keyBox(3:4)];
    exportgraphics(r2Fig,fullfile(root,'output','r2_1_spherical_response.pdf'),ContentType='vector');

    positionFig = figure(Visible='off',Color='w',Position=[100 100 1100 550]);
    closePosition = onCleanup(@() close(positionFig));
    positionLayout = tiledlayout(positionFig,2,4,TileSpacing='compact',Padding='compact');
    for layoutId = 1:4
        points = positions(:,:,layoutId);
        truth = points(1,:);
        for zoom = [false true]
            ax = nexttile(positionLayout,layoutId+4*zoom);
            hold(ax,'on');
            handles = gobjects(1,8);
            handles(1) = plot3(ax,truth(1),truth(2),truth(3),'k.',MarkerSize=16);
            for method = 1:7
                point = points(method+1,:);
                plot3(ax,[truth(1),point(1)],[truth(2),point(2)],[truth(3),point(3)], ...
                    '-',Color=0.6+0.4*colors(method,:),HandleVisibility='off');
                handles(method+1) = plot3(ax,point(1),point(2),point(3),markers{method}, ...
                    Color=colors(method,:),MarkerSize=7,LineWidth=1.2);
            end
            if zoom
                radius = 4.5;
                title(ax,sprintf('A%d: zoom at truth',layoutId));
            else
                radius = 1.15*max(abs(positions-positions(1,:,:)),[],'all');
                title(ax,sprintf('A%d: all estimates',layoutId));
            end
            xlim(ax,truth(1)+[-radius radius]);
            ylim(ax,truth(2)+[-radius radius]);
            zlim(ax,truth(3)+[-radius radius]);
            xlabel(ax,'x (cm)'); ylabel(ax,'y (cm)'); zlabel(ax,'z (cm)');
            grid(ax,'on'); daspect(ax,[1 1 1]); view(ax,35,22);
            if layoutId == 1 && ~zoom
                key = legend(ax,handles,[{'Truth'},labels],NumColumns=4);
                key.Layout.Tile = 'south';
            end
        end
    end
    title(positionLayout,'Noise-free position reconstruction at (30^\circ,30^\circ), D=3 m');
    exportgraphics(positionFig,fullfile(root,'output','r2_1_positions_response.pdf'),ContentType='vector');
    exportgraphics(positionFig,fullfile(root,'output','r2_1_positions.pdf'),ContentType='vector');
    exportgraphics(fig,fullfile(root,'output','r2_1_noiseless.pdf'),ContentType='vector');

    function predicted = model(a,height)
        q = sin(a);
        w = sqrt(1-sum(q.^2));
        if isempty(height)
            p = Pm+mean(d)*[q w];
        else
            p = Pm+[abs(height)*q/w height];
        end
        ranges = vecnorm(p-A,2,2);
        pairs = nchoosek(1:size(A,1),2);
        predicted = (2*pi/wavelength)*(ranges(pairs(:,1))-ranges(pairs(:,2)));
    end
end

function removeArchive(archivePath)
    if contains([path,pathsep],[archivePath,pathsep])
        rmpath(archivePath);
    end
    rmdir(archivePath,'s');
end
