
%矩形阵列实验

close all

%加载数据

clear
load measurement_simulation_data_9E_squar.mat
wavelength = 6;
anchor_pos = [0.65, 0.65, 0.16, 0.16];
axis_choose = [-200 200 -200 200 -50 300];
isreal = 0;
limit_VI = [10,10,10,10];
limit_VIII = [100000,100000,5.2*10e8,1.2*10e7];
A = A1;
mode = 1;
[E11,EA11,Time11,EE1] = fun_exp_plot_3D(A,d1,dphi1,1,wavelength,Pr,["1";"2"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A2;
mode = 2;
[E12,EA12,Time12,EE2] = fun_exp_plot_3D(A,d2,dphi2,2,wavelength,Pr,["3";"4"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A3;
mode = 3;
[E13,EA13,Time13,EE3] = fun_exp_plot_3D(A,d3,dphi3,3,wavelength,Pr,["5";"6"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A4;
mode = 4;
[E14,EA14,Time14,EE4] = fun_exp_plot_3D(A,d4,dphi4,4,wavelength,Pr,["7";"8"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);

ET1 = ([EE1;EE2;EE3;EE4]);
% ET1(:,1:end-1) = round(ET1(:,1:end-1)*100)/100;


load measurement_simulation_data_9E_circle.mat
limit_VI = [10,10,10,10];
limit_VIII = [100000,100000,5.2*10e8,1.2*10e7];
wavelength = 6;
anchor_pos = [0.65, 0.65, 0.16, 0.16];
axis_choose = [-200 200 -200 200 -50 300];
A = A1;
mode = 1;
[E15,EA15,Time15,EE5] = fun_exp_plot_3D(A,d1,dphi1,1,wavelength,Pr,["9";"10"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A2;
mode = 2;
[E16,EA16,Time16,EE6] = fun_exp_plot_3D(A,d2,dphi2,2,wavelength,Pr,["11";"12"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A3;
mode = 3;
[E17,EA17,Time17,EE7] = fun_exp_plot_3D(A,d3,dphi3,3,wavelength,Pr,["13";"14"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A4;
mode = 4;
[E18,EA18,Time18,EE8] = fun_exp_plot_3D(A,d4,dphi4,4,wavelength,Pr,["15";"16"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
ET2 = ([EE5;EE6;EE7;EE8]);
% ET2(:,1:end-1) = round(ET2(:,1:end-1)*100)/100;


load measurement_simulation_data_9E_triangular.mat
limit_VI = [10,10,10,10];
limit_VIII = [100000,100000,5.2*10e8,1.2*10e8];
wavelength = 6;
anchor_pos = [0.65, 0.65, 0.16, 0.16];
axis_choose = [-200 200 -200 200 -50 300];
A = A1;
mode = 1;
[E19,EA19,Time19,EE9] = fun_exp_plot_3D(A,d1,dphi1,1,wavelength,Pr,["17";"18"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A2;
mode = 2;
[E20,EA20,Time20,EE10] = fun_exp_plot_3D(A,d2,dphi2,2,wavelength,Pr,["19";"20"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A3;
mode = 3;
[E21,EA21,Time21,EE11] = fun_exp_plot_3D(A,d3,dphi3,3,wavelength,Pr,["21";"22"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
A = A4;
mode = 4;
[E22,EA22,Time22,EE12] = fun_exp_plot_3D(A,d4,dphi4,4,wavelength,Pr,["23";"24"],anchor_pos,axis_choose,limit_VI,limit_VIII,isreal);
ET3 = ([EE9;EE10;EE11;EE12]);
% ET3(:,1:end-1) = round(ET3(:,1:end-1)*100)/100;

ET = (ET1+ET2+ET3)/3;
ET(:,1:end-1) = round(ET(:,1:end-1)*100)/100;
