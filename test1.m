

%基站天线坐标 正三角阵列
Anchors = [0 2 0;
           -sqrt(3) -1 0;
           sqrt(3) -1 0]*3;
%标签坐标
tag = [5 5 -5];
b = 2*sqrt(3);%天线间隔
namuda = 0.05;%波长在2.8-9.7cm
%中点坐标
middle = [(Anchors(1,:)+Anchors(2,:))/2;(Anchors(2,:)+Anchors(3,:))/2;(Anchors(1,:)+Anchors(3,:))/2];

%距离、距离差、相位差
d = Anchors - tag;
d = d.^2;
d = sum(d');
d = sqrt(d);
dd = d - [d(2:3),d(1)];
dphi = dd/namuda*2*pi;%计算相位差


close
figure
plot3(Anchors(:,1),Anchors(:,2),Anchors(:,3),'k.',MarkerSize=15);hold on
plot3(Anchors([1 2 3 1],1),Anchors([1 2 3 1],2),Anchors([1 2 3 1],3),'-',Color=[0.5 0.5 0.5],LineWidth=1);hold on
plot3(middle(:,1),middle(:,2),middle(:,3),'b.',MarkerSize=10);hold on
plot3(tag(:,1),tag(:,2),tag(:,3),'r.',MarkerSize=15);hold on
plot_surf(middle(1,:),Anchors(1,:)-Anchors(2,:),tag-middle(1,:),7,[1 0 0]);hold on
plot_surf(middle(2,:),-Anchors(2,:)+Anchors(3,:),tag-middle(2,:),6,[0 1 0]);hold on
plot_surf(middle(3,:),-Anchors(3,:)+Anchors(1,:),tag-middle(3,:),3,[0 0 1]);hold on

axis equal
grid on
% xlim([-10,10]);
% ylim([-10,10]);
% zlim([-10,10]);
% view(70,20);
axis off