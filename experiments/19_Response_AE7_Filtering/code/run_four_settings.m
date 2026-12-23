function run_four_settings
% Matched 2x2 sensitivity study. Keep the published solver settings fixed.
base=fileparts(fileparts(mfilename('fullpath')));
root=fullfile(base,'data'); out=fullfile(base,'output_four_settings');
if ~isfolder(out), mkdir(out); end
old=path; restore=onCleanup(@()path(old));
addpath(fullfile(base,'code'),'-begin');
ref=table();
for n=2:6
    ref=[ref;readtable(fullfile(root,sprintf('reference_%02d.csv',n)),TextType='string')];
end
ref=ref(ref.DistanceBin==0,:);
assert(height(ref)==176 && all(ref.Unavailable==0));
assert(isequal(smoothChannels(ones(5,2),1e-6),ones(5,2)));
results=table();
for experiment = ["9C","9D","9E","10A","10B"]
    recorded = startsWith(experiment,"10");
    shapes = ["circle","squar","triangular"];
    modes = 1:4;
    if experiment=="9C", shapes = "distance"; modes = 1; end
    if recorded, shapes = "recorded"; modes = 3; end
    for shape = shapes
        if experiment=="9C"
            name = "measurement_simulation_data";
        elseif experiment=="10A"
            name = "measurement_data_car";
        elseif experiment=="10B"
            name = "measurement_data_UAV";
        elseif experiment=="9D"
            name = "measurement_simulation_data_9D1_"+shape;
        else
            name = "measurement_simulation_data_9E_"+shape;
        end
        s = load(fullfile(root,name+".mat"));
        for mode=modes
            q=1e-1;
            if experiment=="10A", q=8e-7; elseif experiment=="10B", q=5e-7; end
            rows=ref(ref.Experiment==experiment & ref.Trajectory==shape & ref.Array==mode,:);
            rows=rows(:,{'Experiment','Trajectory','Array','Method','Epochs','RMSE_cm'});
            rows.Properties.VariableNames{end}='Reference_cm';
            for filtered=[false true]
                data=s;
                if filtered
                    fields=["d","dphi"];
                    if ~recorded, fields=fields+mode; end
                    for field=fields
                        data.(field)=smoothChannels(s.(field),1e-6);
                    end
                end
                [~,~,panel]=compare_four_settings(data,experiment,shape,mode,recorded,false,30,5,true,false,true);
                [found,idx]=ismember(rows.Method,panel.keys);
                assert(all(found) && numel(unique(idx))==numel(panel.keys));
                assert(all(rows.Epochs==height(panel.truth)) && all(isfinite(panel.positions),'all'));
                P=panel.positions(:,:,idx);
                if filtered
                    rows.InputOnly_cm=score(P,panel.truth);
                    rows.Both_cm=score(smoothChannels(P,q),panel.truth);
                else
                    rows.Raw_cm=score(P,panel.truth);
                    assert(all(abs(rows.Raw_cm-rows.Reference_cm)<1e-7),'Raw mismatch');
                    rows.OutputOnly_cm=score(smoothChannels(P,q),panel.truth);
                end
            end
            results=[results;rows];
            fprintf('Matched %s %s A%d: %d rows complete\n',experiment,shape,mode,height(results));
        end
    end
end
assert(height(results)==height(ref));
writetable(results,fullfile(out,'matched_rmse.csv'));
summarize_four_settings(out);

end

function r=score(P,truth)
r=reshape(sqrt(mean(sum((P-truth).^2,2),1)),[],1);
end

function y=smoothChannels(x,q)
% Independent causal random-walk filters; columns share a scalar gain.
y=x; p=1; R=1e-4;
for i=1:size(x,1)
    pred=p+q; k=pred/(pred+R); p=(1-k)*pred;
    if i>1, y(i,:,:)=y(i-1,:,:)+k*(x(i,:,:)-y(i-1,:,:)); end
end
end
