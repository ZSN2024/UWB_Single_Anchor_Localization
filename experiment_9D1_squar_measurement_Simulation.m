
close
%波长
namuda = 6;
%天线坐标
A1 = [0,0,0;  5,0,0;  0,5,0;  5,5,0];
A2 = [0,0,0;  5,0,0;  10,0,0;  0,5,0];
A3 = [0,0,0;  -5/sqrt(3),5,0;  5/sqrt(3),5,0];
A4 = [0,0,0;  8,0,0;  -2,5,0;  4,3,0];

%生成序列轨迹，共包含4个轨迹
x = [linspace(-100,100,100),100*ones(1,100),linspace(100,-100,100),-100*ones(1,100)];
y = [-100*ones(1,100),linspace(-100,100,100),100*ones(1,100),linspace(100,-100,100)];
z = 250*ones(1,400);
Pr = [x',y',z'];
n = height(Pr);

% dp = [(rand(100,2)-0.5)*50,(rand(100,1)-0)*1];
% p0 = (rand(1,3)-0.5)*100;
% for i=1:100
%     Pr(i,:) = p0+sum(dp(1:i,:));
% end
plot3(Pr(:,1),Pr(:,2),Pr(:,3),'k.');
% hold on
% plot3(A_Rectangle(:,1),A_Rectangle(:,2),A_Rectangle(:,3),'.',Color=[1 1 0]);%
% grid on
% axis equal
% set(gca, 'ZDir', 'reverse');
% set(gca, 'YDir', 'reverse');
% xlabel("x");
% ylabel("y");
% zlabel("z");

[dr1,d1,dphir1,dphi1] = fun_of_Measurement_Simulation(Pr,A1,namuda);
[dr2,d2,dphir2,dphi2] = fun_of_Measurement_Simulation(Pr,A2,namuda);
[dr3,d3,dphir3,dphi3] = fun_of_Measurement_Simulation(Pr,A3,namuda);
[dr4,d4,dphir4,dphi4] = fun_of_Measurement_Simulation(Pr,A4,namuda);

% d1 = dr1; dphi1 = dphir1;
% d2 = dr2; dphi2 = dphir2;
% d3 = dr3; dphi3 = dphir3;
% d4 = dr4; dphi4 = dphir4;

plot(1:n,dr1(:,1),1:n,d1(:,1),1:n,dr1(:,2),1:n,d1(:,2));hold on
plot(1:n,dr1(:,3),1:n,d1(:,3),1:n,dr1(:,4),1:n,d1(:,4));
figure
plot(1:n,dr2(:,1),1:n,d2(:,1),1:n,dr2(:,2),1:n,d2(:,2));hold on
plot(1:n,dr2(:,3),1:n,d2(:,3),1:n,dr2(:,4),1:n,d2(:,4));
figure
plot(1:n,dr3(:,1),1:n,d3(:,1),1:n,dr3(:,2),1:n,d3(:,2));hold on
plot(1:n,dr3(:,3),1:n,d3(:,3));
figure
plot(1:n,dr4(:,1),1:n,d4(:,1),1:n,dr4(:,2),1:n,d4(:,2));hold on
plot(1:n,dr4(:,3),1:n,d4(:,3),1:n,dr4(:,4),1:n,d4(:,4));



figure
plot(1:n,dphir1(:,1),1:n,dphi1(:,1),1:n,dphir1(:,2),1:n,dphi1(:,2));hold on
plot(1:n,dphir1(:,3),1:n,dphi1(:,3),1:n,dphir1(:,4),1:n,dphi1(:,4));
figure
plot(1:n,dphir2(:,1),1:n,dphi2(:,1),1:n,dphir2(:,2),1:n,dphi2(:,2));hold on
plot(1:n,dphir2(:,3),1:n,dphi2(:,3),1:n,dphir2(:,4),1:n,dphi2(:,4));
figure
plot(1:n,dphir3(:,1),1:n,dphi3(:,1),1:n,dphir3(:,2),1:n,dphi3(:,2));hold on
plot(1:n,dphir3(:,3),1:n,dphi3(:,3));
figure
plot(1:n,dphir4(:,1),1:n,dphi4(:,1),1:n,dphir4(:,2),1:n,dphi4(:,2));hold on
plot(1:n,dphir4(:,3),1:n,dphi4(:,3),1:n,dphir4(:,4),1:n,dphi4(:,4));

save("measurement_simulation_data_9D1_squar.mat","dr1","d1","dphir1","dphi1", "dr2","d2","dphir2","dphi2", ...
      "dr3","d3","dphir3","dphi3", "dr4","d4","dphir4","dphi4",'Pr','A1','A2','A3','A4');


