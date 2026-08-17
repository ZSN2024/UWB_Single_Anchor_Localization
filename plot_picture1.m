


clear all
close all

a = 0.01;
plot_buildings([0,0,0], 5, 4, 3, 'k', a);
hold on 
plot_buildings([5,0,0], 8, 4, 3, 'k', a);
hold on 
plot_buildings([13,0,0], 2, 4, 3, 'k', a);
hold on 
plot_buildings([0,4,0], 15, 2, 3, 'k', 0.001);
hold on 
plot_buildings([0,6,0], 5, 4, 3, 'k', a);
hold on 
plot_buildings([5,6,0], 5, 4, 3, 'k', a);
hold on 
plot_buildings([10,6,0], 3, 4, 3, 'k', a);
hold on 
plot_buildings([13,6,0], 2, 4, 3, 'k', a);
hold on 


plot_buildings([0.1,4,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([4.1,4,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([5.1,4,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([12.1,4,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([13.1,4,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([0.1,6,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([4.1,6,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([5.1,6,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([9.1,6,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([10.1,6,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 
plot_buildings([13.1,6,0], 0.8, 0.1, 1.8, 'k', 0.02);
hold on 


p0 = [2,1.5,3];
plot_antenna(p0);
p0 = [6.5,1.5,3];
plot_antenna(p0);
p0 = [10.5,1.5,3];
plot_antenna(p0);
p0 = [13.5,1.5,3];
plot_antenna(p0);
p0 = [2,4.5,3];
plot_antenna(p0);
p0 = [7,4.5,3];
plot_antenna(p0);
p0 = [12,4.5,3];
plot_antenna(p0);
p0 = [2,7.5,3];
plot_antenna(p0);
p0 = [7,7.5,3];
plot_antenna(p0);
p0 = [11,7.5,3];
plot_antenna(p0);
p0 = [13.5,7.5,3];
plot_antenna(p0);





view(-20,35)
grid off
axis off

