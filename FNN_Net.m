function [Net] = FNN_Net(X_train,Y_train,hiddenLayerSize)


  
 %% 学习得到计算误差的模型
% 准备数据

% % 创建神经网络模型
inputSize = height(X_train); % 输入特征的数量
outputSize = height(Y_train); % 输出的维度
% hiddenLayerSize = [50,30,20]; % 隐藏层神经元数量

Net = feedforwardnet(hiddenLayerSize); % 创建前馈神经网络
Net = configure(Net, X_train, Y_train); % 配置网络的输入和输出层

% 设置训练参数
Net.trainParam.epochs = 1000; % 迭代次数
Net.trainParam.lr = 0.01; % 学习率
Net.trainParam.showWindow = true; % 显示训练进度窗口

% 训练神经网络
[Net] = train(Net, X_train, Y_train);


% 评估模型
Y_pred_train = Net(X_train); % 使用训练数据进行预测

% 计算训练数据的均方误差
trainMSE = immse(Y_pred_train, Y_train);

% 输出均方误差
fprintf('训练数据均方误差: %.4f\n', trainMSE);

plot(1:length(Y_pred_train),Y_pred_train,1:length(Y_pred_train),Y_train);



end