function data_interp = chazhi(data)
%对1列数据中空缺的地方进行线性插值

    data(isnan(data)) = 0;
    % 找到数据中为0的位置
    zero_indices = find(data == 0);
    
    % 找到不为0的数据点的索引
    non_zero_indices = find(data ~= 0);
    
    % 对0值进行插值，使用interp1进行线性插值
    data_interp = data;  % 创建一个新的数据数组，初始化为原始数据
    
    % 对每个0值的位置进行插值
    for i = 1:length(zero_indices)
        idx = zero_indices(i);
        
        % 寻找该位置两端的最近非零数据点
        left_idx = max(non_zero_indices(non_zero_indices < idx));
        right_idx = min(non_zero_indices(non_zero_indices > idx));
        
        % 对该位置进行线性插值
        data_interp(idx) = interp1([left_idx, right_idx], [data(left_idx), data(right_idx)], idx);
    end

end