function audit_r26_hardware(dataRoot, outputDir, metricsFile)
% Audit the evaluated frames and the logged phase residuals before centering.
raw = fullfile(dataRoot, 'data_25_10_14');
metrics = readtable(metricsFile, 'TextType', 'string');
fig = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 860 510]);
cleanup = onCleanup(@() close(fig));
layout = tiledlayout(fig, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
coverage = table();
phaseStats = table();
phaseRows = table();
phaseCorrelation = table();
for platform = ["Ground vehicle", "UAV"]
    if platform == "Ground vehicle"
        s = load(fullfile(dataRoot, 'measurement_data_car.mat'));
        ref = readmatrix(fullfile(raw, 'car_real.TXT'), 'FileType', 'text');
        ref = ref(7015:end-1301, :);
        lines = readlines(fullfile(raw, 'car_phase.TXT'));
        first = find(contains(lines, '18:02:18'), 1);
        rows = (1:350)';
        assert(~isempty(first) && first + rows(end) - 1 <= numel(lines));
        records = regexp(cellstr(lines(first + rows - 1)), ...
            'BA 01 1F(?: [0-9A-F]{2}){28}(?=\s*$)', 'match', 'once');
        assert(all(~cellfun(@isempty, records)));
        packets = uint8(cell2mat(cellfun(@(p) sscanf(p, '%x').', records, 'UniformOutput', false)));
        selected = 1000;
        experiment = "10A";
    else
        s = load(fullfile(dataRoot, 'measurement_data_UAV.mat'));
        ref = readmatrix(fullfile(raw, 'UAV_real.TXT'), 'FileType', 'text');
        ref = ref(2:end-2, :);
        bytes = uint8(sscanf(fileread(fullfile(raw, 'UAV_phase_18-45-57.TXT')), '%x'));
        rows = (700:1300)';
        packetCount = floor(numel(bytes) / 31);
        assert(packetCount >= rows(end));
        packets = reshape(bytes(1:packetCount*31), 31, []).';
        packets = packets(rows,:);
        selected = 4120;
        experiment = "10B";
    end
    assert(size(packets,2) == 31 && all(packets(:,1:3) == uint8([186 1 31]), 'all'));
    ref = fillmissing(ref(:, [2, 4:6, 15:17, 26:28, 37:39]), 'linear', 1);
    ref = ref(1:10:end, :);
    position = (ref(:,2:4) + ref(:,5:7) + ref(:,8:10) + ref(:,11:13)) / 40;
    if platform == "Ground vehicle"
        position(:,3) = mean(position(:,3));
        archiveRows = 530:3350;
    else
        archiveRows = 1:selected;
    end
    position(:,2:3) = -position(:,2:3);
    assert(max(abs(position(archiveRows,:)-s.Pr), [], 'all') < 1e-8, 'Reference coordinates differ from the archived positions.');
    scored = selected - 5;
    dt = diff(ref(archiveRows(1:scored),1));
    assert(all(dt > 0));
    rate = 1 / median(dt);
    v = s.Pr(1:scored,:) - mean(s.A,1);
    distance = vecnorm(v, 2, 2);
    heightAbovePlane = abs(s.Pr(1:scored,3) - s.A(1,3));
    az = atan2d(v(:,2), v(:,1));
    el = atan2d(v(:,3), hypot(v(:,1), v(:,2)));
    speed = vecnorm(diff(s.Pr(1:scored,:)), 2, 2) ./ (100 * dt);
    coverage = [coverage; table(platform, height(s.Pr), selected, scored, rate, ...
        s.A(1,3), mean(s.Pr(:,3)), min(heightAbovePlane), max(heightAbovePlane), ...
        min(distance), max(distance), min(az), max(az), ...
        min(el), max(el), mean(speed), median(speed), prctile(speed,95), ...
        'VariableNames', {'Platform','Available','Selected','Scored','ReferenceHz','PlaneZ_cm', ...
        'MeanTargetZ_cm','PlaneOffsetMin_cm','PlaneOffsetMax_cm','RangeMin_cm','RangeMax_cm', ...
        'AzMin_deg','AzMax_deg','ElMin_deg', ...
        'ElMax_deg','SpeedMean_mps','SpeedMedian_mps','SpeedP95_mps'})]; %#ok<AGROW>

    ranges = zeros(numel(rows), size(s.A,1));
    for a = 1:size(s.A,1)
        ranges(:,a) = vecnorm(position(rows,:) - s.A(a,:), 2, 2);
    end
    geometric = (ranges(:,1) - ranges(:,2:3)) * 360 / s.wavelength;
    logged = zeros(size(geometric));
    for k = 1:numel(rows)
        bytes = packets(k,:);
        logged(k,:) = [typecast(bytes(20:23),'single'), -typecast(bytes(28:31),'single')];
    end
    residual = mod(logged - geometric + 180, 360) - 180;
    assert(all(isfinite(residual), 'all'));
    correlation = corrcoef(residual);
    phaseCorrelation = [phaseCorrelation; table(platform, numel(rows), correlation(1,2), ...
        'VariableNames', {'Platform','N','PearsonR'})]; %#ok<AGROW>
    phaseRows = [phaseRows; table(repmat(platform,numel(rows),1), rows, ...
        logged(:,1), logged(:,2), geometric(:,1), geometric(:,2), residual(:,1), residual(:,2), ...
        'VariableNames', {'Platform','LegacyIndex','Logged12_deg','Logged13_deg', ...
        'Geometric12_deg','Geometric13_deg','Residual12_deg','Residual13_deg'})]; %#ok<AGROW>
    for channel = 1:2
        x = residual(:,channel);
        phaseStats = [phaseStats; table(platform, channel + 1, numel(x), mean(x), std(x), ...
            median(x), prctile(x,2.5), prctile(x,97.5), ...
            'VariableNames', {'Platform','OtherElement','N','Mean_deg','SD_deg', ...
            'Median_deg','P2_5_deg','P97_5_deg'})]; %#ok<AGROW>
        ax = nexttile(layout);
        histogram(ax, x, -180:5:180, 'Normalization', 'probability', ...
            'FaceColor', [0.18 0.38 0.65], 'EdgeColor', 'none');
        hold(ax, 'on');
        xline(ax, 0, ':k');
        xline(ax, mean(x), '-', 'Color', [0.76 0.25 0.12], 'LineWidth', 1.4);
        xlim(ax, [-90 90]);
        assert(all(abs(x) <= 90), 'Phase plot would clip a residual.');
        grid(ax, 'on');
        title(ax, sprintf('%s, pair 1-%d (n = %d)', platform, channel + 1, numel(x)));
        xlabel(ax, 'Circular phase residual (deg)');
        ylabel(ax, 'Sample fraction');
    end
    subset = metrics(metrics.Experiment == experiment & metrics.Output == "none" & ...
        metrics.DistanceBin == 0, :);
    assert(~isempty(subset) && all(subset.Epochs == scored));
end

assert(isfolder(outputDir));
simulations = dir(fullfile(dataRoot, 'measurement_simulation_data*.mat'));
assert(numel(simulations) >= 7);
expectedQuad = [0 0 0; 8 0 0; -2 5 0; 4 3 0];
quad = table();
for k = 1:numel(simulations)
    file = simulations(k);
    if isempty(regexp(file.name, '^measurement_simulation_data(_9(D1|E)_(circle|squar|triangular))?\.mat$', 'once'))
        continue
    end
    s = load(fullfile(file.folder,file.name), 'A4');
    assert(isequal(s.A4, expectedQuad), 'Unexpected A4 in %s.', file.name);
    quad = [quad; table(repmat(string(file.name),4,1), (1:4)', ...
        s.A4(:,1), s.A4(:,2), s.A4(:,3), ...
        'VariableNames', {'Archive','Element','X_cm','Y_cm','Z_cm'})]; %#ok<AGROW>
end
assert(height(quad) == 28);
writetable(coverage, fullfile(outputDir, 'R26_Hardware_Coverage.csv'));
writetable(phaseStats, fullfile(outputDir, 'R26_Logged_Phase_Summary.csv'));
writetable(phaseRows, fullfile(outputDir, 'R26_Logged_Phase_Samples.csv'));
writetable(phaseCorrelation, fullfile(outputDir, 'R26_Logged_Phase_Correlation.csv'));
writetable(quad, fullfile(outputDir, 'R26_Quadrilateral_Audit.csv'));
paperMethods = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", ...
    "WNLS-LM", "Gaussian-MAP", "Mixture-slide-window"];
hardware = ismember(metrics.Experiment, ["10A", "10B"]) & metrics.Output == "none" & ...
    metrics.DistanceBin == 0 & ismember(metrics.Method, paperMethods);
tails = metrics(hardware, {'Experiment','Method','Epochs','RMSE_cm','P95_cm','Unavailable'});
tails.Method(tails.Method == "Mixture-slide-window") = "MLTO-SW";
expected = { ["IV","VII","WNLS-LM","Gaussian-MAP","MLTO-SW"], ...
    ["III","V","VI","VIII","WNLS-LM","Gaussian-MAP","MLTO-SW"] };
for k = 1:2
    names = ["10A","10B"];
    actual = tails.Method(tails.Experiment==names(k));
    assert(numel(actual)==numel(expected{k}) && isequal(sort(actual),sort(expected{k}(:))), ...
        'Hardware tail method set is incomplete or duplicated.');
end
assert(height(tails)==12 && all(isfinite(tails.RMSE_cm)) && all(isfinite(tails.P95_cm)));
assert(all(tails.Unavailable == 0));
writetable(tails, ...
    fullfile(outputDir, 'R26_Hardware_Error_Tails.csv'));
exportgraphics(layout, fullfile(outputDir, 'r26_logged_phase_residuals.pdf'), 'ContentType', 'vector');
end

