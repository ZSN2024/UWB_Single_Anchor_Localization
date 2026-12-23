function validate_experiment_outputs(number,folder,indexRoot)
% Check output content as well as existence, independently of runner success.
if nargin<3, indexRoot = fileparts(mfilename('fullpath')); end
output = fullfile(folder,'output');
mapping = readtable(fullfile(indexRoot,'RESULTS_TO_CODE_DATA.csv'),'TextType','string');
paths = split(mapping.PrimaryOutputs(mapping.Number==number),'; ');
for path = paths'
    assert(isfile(fullfile(folder,path)) || isfolder(fullfile(folder,path)), ...
        'Missing mapped output: %s',path);
end
checks = dir(fullfile(output,'**','numeric_validation.csv'));
for file = checks'
    t = readtable(fullfile(file.folder,file.name));
    assert(height(t)>0 && all(t.AllStatisticsMatch==1),'Deterministic numeric check failed.');
end
if ismember(number,[2:7,9,10,14,16,17])
    t = readtable(fullfile(output,'table_metrics.csv'),'TextType','string');
    t = t(t.DistanceBin==0,:);
    keys = t.Experiment+"/"+t.Trajectory+"/"+t.Array+"/"+t.Method;
    assert(numel(unique(keys))==height(t),'Duplicate method/condition rows.');
    if ismember(number,[7,17])
        assert(height(unique(t(:,{'Experiment','Trajectory','Array'})))==27);
    end
    sets = unique(t(:,{'Experiment','Trajectory','Array'}),'rows');
    for k = 1:height(sets)
        use = t.Experiment==sets.Experiment(k) & t.Trajectory==sets.Trajectory(k) & t.Array==sets.Array(k);
        requireSet(t.Method(use),["WNLS-LM","Gaussian-MAP","Mixture-slide-window"],false);
        expected = mainMethods(sets.Experiment(k),sets.Array(k));
        requireSet(t.Method(use),expected,~ismember(number,[7,17]));
        assert(numel(unique(t.PosN(use)))==1 && all(t.PosN(use)>0));
    end
    assert(all(isfinite(t.PosSSE)) && all(t.PosN>0) && all(t.AzN>=0 & t.AzN<=t.PosN));
    counts = readtable(fullfile(output,'scoring_counts.csv'));
    assert(height(counts)==height(t),'Missing method-specific scoring counts.');
end
if ismember(number,[7,17])
    t = readtable(fullfile(output,'Table11_Rerun_Comparison.csv'),'TextType','string');
    assert(height(t)==30 && all(t.Matches_To_2dp==1));
    assert(height(unique(t(:,{'Experiment','Table11_Method'})))==30);
end
if number==13
    t = readtable(fullfile(output,'seed_metrics.csv'),'TextType','string');
    requireSet(unique(t.Seed),(6211:6214)',true);
    assert(height(t)==300 && all(t.Unavailable==0));
    for seed = 6211:6214
        use = t.Seed==seed;
        condition = t.Experiment(use)+"/"+t.Trajectory(use)+"/"+t.Array(use);
        assert(numel(unique(condition))==25 && nnz(use)==75);
        for key = unique(condition)'
            methods = t.Method(use); requireSet(methods(condition==key), ...
                ["WNLS-LM","Gaussian-MAP","Mixture-slide-window"],true);
        end
    end
    assert(height(readtable(fullfile(output,'Table_12_per_seed.csv')))==36);
    assert(height(readtable(fullfile(output,'Table_12_summary.csv')))==9);
end
if number==16
    t = readtable(fullfile(output,'R26_Hardware_Error_Tails.csv'),'TextType','string');
    assert(height(t)==12 && all(t.Unavailable==0));
    for experiment = ["10A","10B"]
        expected = mainMethods(experiment,3); expected(expected=="Mixture-slide-window")="MLTO-SW";
        requireSet(t.Method(t.Experiment==experiment),expected,true);
    end
end
if number==1
    gaussian=fullfile(output,'gaussian_temporal');
    results=readtable(fullfile(gaussian,'gaussian_temporal_comparison.csv'),'TextType','string');
    assert(height(results)==6 && all(results.Seed==25) && all(results.Frames==720) && all(results.Pairs==2160));
    assert(isfile(fullfile(output,'phase_resolution_full_track.pdf')));
    fig=readtable(fullfile(output,'figure6_comparison.csv'),'TextType','string');
    track=readtable(fullfile(output,'figure6_range_track.csv'));
    assert(height(fig)==9 && height(track)==7200);
    labels=["Gaussian 0.5 cm","Gaussian 2 cm","Mixed"];
    for j=1:3
        bars=fig(fig.Condition==labels(j),:);
        requireSet(bars.Series,["raw phase differences","raw ranges","unwrapped phase differences"],true);
        r=track(track.Condition==j,:); mid=bars(bars.Series=="raw ranges",:);
        assert(height(r)==720*(1+7*(j==3)) && height(unique(r(:,{'Seed','Frame'})))==height(r));
        assert(abs(rms(r.PositionError_cm)-mid.PositionRMSE_cm)<1e-8);
        assert(abs(rms(reshape(r{:,7:9},[],1))-mid.PhaseRMSE_deg)<1e-8);
    end
    for sigma=[0.5,2]
        s=results(results.RangeSigma_cm==sigma,:);
        requireSet(s.Method,["Principal","OriginalTwoScan","TemporalHypotheses"],true);
        prefix=sprintf('gaussian_%g_temporal',sigma);
        frames=readtable(fullfile(gaussian,[prefix,'_positions.csv']),'TextType','string');
        pairs=readtable(fullfile(gaussian,[prefix,'_pairs.csv']),'TextType','string');
        assert(height(frames)==2160 && height(pairs)==6480);
        for i=1:3
            f=frames(frames.Method==s.Method(i),:); p=pairs(pairs.Method==s.Method(i),:);
            assert(isequal(f.Frame,(1:720)') && height(p)==2160 && height(unique(p(:,{'Frame','Element'})))==2160);
            assert(nnz(f.Fused)==s.FusedFrames(i) && nnz(p.ReferenceCycle==p.SelectedCycle)==s.CorrectPairs(i));
            assert(abs(rms(f.PositionError_cm)-s.PositionRMSE_cm(i))<1e-8 && abs(rms(p.UnwrappedError_deg)-s.PhaseRMSE_deg(i))<1e-8);
        end
    end
    temporal = readtable(fullfile(output,'temporal_ambiguity_summary.csv'),'TextType','string');
    assert(height(temporal)==24 && all(temporal.Frames==720) && all(temporal.Pairs==2160));
    requireSet(unique(temporal.Seed),(6211:6218)',true);
    for seed = 6211:6218
        requireSet(temporal.Method(temporal.Seed==seed), ...
            ["Principal","OriginalTwoScan","TemporalHypotheses"],true);
    end
    assert(all(isfinite(temporal.PositionRMSE_cm)) && all(isfinite(temporal.PhaseRMSE_deg)));
    frame = readtable(fullfile(output,'temporal_ambiguity_positions.csv'),'TextType','string');
    pair = readtable(fullfile(output,'temporal_ambiguity_pairs.csv'),'TextType','string');
    assert(height(frame)==17280 && height(pair)==51840);
    assert(all(isfinite(frame.PositionError_cm)) && all(isfinite(pair.UnwrappedError_deg)));
    for k = 1:height(temporal)
        t = temporal(k,:);
        f = frame(frame.Seed==t.Seed & frame.Method==t.Method,:);
        p = pair(pair.Seed==t.Seed & pair.Method==t.Method,:);
        assert(height(f)==720 && numel(unique(f.Frame))==720 && height(p)==2160);
        assert(abs(sqrt(mean(f.PositionError_cm.^2))-t.PositionRMSE_cm)<1e-8);
        assert(abs(sqrt(mean(p.UnwrappedError_deg.^2))-t.PhaseRMSE_deg)<1e-8);
        assert(nnz(p.ReferenceCycle==p.SelectedCycle)==t.CorrectPairs);
    end
end
if number==1
    t = readtable(fullfile(output,'mixed_noise_full_track_summary.csv'));
    requireSet(t.Seed,(6211:6214)',true);
    assert(height(t)==4 && all(t.Frames==720) && all(t.FullTrackCoverage==1));
    assert(all(t.Lag_samples==1) && all(t.FusedFrames>0));
    assert(all(t.AcceptedPairs>t.WrongAcceptedPairs) && all(t.SuccessfulNonzeroCorrections>0));
    assert(all(t.FusedFrames+t.FallbackFrames==t.Frames));
    assert(all(isfinite(t.FullTrackRMSE_cm)) && all(t.FusedFrames+t.FallbackFrames==t.Frames));
    p = readtable(fullfile(output,'mixed_noise_full_track_positions.csv'));
    assert(height(p)==2880 && all(isfinite(p.Error_cm)));
    assert(all(isfinite(p.PrincipalFullTrackError_cm)));
    for seed = 6211:6214
        phasePairs = readtable(fullfile(output,sprintf('mixed_noise_phase_pairs_%d.csv',seed)));
        assert(height(phasePairs)==2160 && all(phasePairs.Seed==seed));
        assert(nnz(phasePairs.Accepted)==t.AcceptedPairs(t.Seed==seed));
        assert(nnz(phasePairs.Accepted & ...
            (phasePairs.ReferenceCycle~=phasePairs.SelectedCycle))==t.WrongAcceptedPairs(t.Seed==seed));
    end
end
if number==18
    t = readtable(fullfile(output,'covariance_sensitivity.csv'),'TextType','string');
    assert(height(t)==60 && all(isfinite(t.RMSE_cm)) && all(t.FiniteOutputs==t.Scored));
    assert(height(unique(t(:,{'Seed','Correlation','Method'})))==60);
    requireSet(unique(t.Seed),(7311:7314)',true);
    requireSet(unique(t.Correlation),[0;0.4;0.8],true);
    requireSet(unique(t.Method),["WNLS-diagonal","WNLS-full","MAP-diagonal","MAP-full","MLTO-SW"],true);
    calibration = readtable(fullfile(output,'calibration_audit.csv'));
    assert(height(calibration)==12 && all(calibration.CalibrationN==4000) && ...
        all(calibration.TestN==180) && all(calibration.MinEigenvalue>0));
end
if number==19
    for subfolder=["output","output_four_settings"]
        folderOutput=fullfile(folder,subfolder);
        t=readtable(fullfile(folderOutput,'matched_rmse.csv'),'TextType','string');
        assert(height(t)==176 && all(abs(t.Raw_cm-t.Reference_cm)<1e-7));
        assert(height(unique(t(:,{'Experiment','Trajectory','Array'})))==27);
        fields=["Raw_cm","OutputOnly_cm"];
        if subfolder=="output_four_settings", fields=[fields,"InputOnly_cm","Both_cm"]; end
        assert(all(isfinite(t{:,fields}),'all'));
        r=readtable(fullfile(folderOutput,'condition_ranks.csv'),'TextType','string');
        assert(height(r)==27*numel(fields));
        assert(nnz(r.Setting=="Raw" & r.Rank==1)==27);
        assert(nnz(r.Setting=="OutputOnly" & r.Rank==1)==25);
        if subfolder=="output_four_settings"
            assert(nnz(r.Setting=="InputOnly" & r.Rank==1)==3);
            assert(nnz(r.Setting=="Both" & r.Rank==1)==3);
        end
    end
end
files = dir(fullfile(output,'**','solver_diagnostics.csv'));
if ismember(number,[2:7,9,10,13,14,16:18]), assert(~isempty(files),'Missing solver diagnostics.'); end
states = table();
for file = files'
    t = readtable(fullfile(file.folder,file.name),'TextType','string');
    assert(height(t)>0 && all(ismember(t.FiniteOutput,[0,1])) && all(ismember(t.Converged,[0,1])));
    assert(all(strlength(t.StopReason)>0) && all(~t.Converged | t.FiniteOutput));
    groups = unique(t.Method);
    for method = groups'
        use = t.Method==method;
        states = [states;table(string(erase(fullfile(file.folder,file.name),output)),method, ...
            nnz(use),nnz(t.FiniteOutput(use)),nnz(t.Converged(use)), ...
            nnz(t.StopReason(use)=="cost_tolerance"),nnz(t.StopReason(use)=="iteration_limit"), ...
            nnz(t.StopReason(use)=="damping_limit"),'VariableNames', ...
            {'File','Method','Solves','FiniteOutputs','Converged','CostTolerance','IterationLimit','DampingLimit'})]; %#ok<AGROW>
    end
end
if ~isempty(states), writetable(states,fullfile(output,'solver_summary.csv')); end
end

function requireSet(actual,expected,exact)
assert(numel(unique(actual))==numel(actual),'Duplicate items in required set.');
assert(all(ismember(expected,actual)),'Required platform, method, or seed is missing.');
if exact, assert(numel(actual)==numel(expected),'Unexpected platform, method, or seed.'); end
end

function names = mainMethods(experiment,array)
if ismember(experiment,["9D","10A"])
    names = ["II","IV","VII"];
else
    names = ["I","III","V","VI","VIII"];
end
if array>2, names = names(2:end); end
names = [names,"WNLS-LM","Gaussian-MAP","Mixture-slide-window"];
end
