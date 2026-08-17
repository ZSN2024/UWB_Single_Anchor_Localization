function plot_antenna(p0)
    p = [0.1,0.1,0; 0.1,0.6,0; 0.6,0.1,0; 0.6,0.6,0];
    % p0 = [2,1.5,3];
    plot_buildings(p0, 1, 1, 0.01, 'w', 0.05);
    hold on 
    plot_buildings(p0+p(1,:), 0.3, 0.3, 0, [1,1,0], 1);
    hold on 
    plot_buildings(p0+p(2,:), 0.3, 0.3, 0, [1,1,0], 1);
    hold on 
    plot_buildings(p0+p(3,:), 0.3, 0.3, 0, [1,1,0], 1);
    hold on 
    plot_buildings(p0+p(4,:), 0.3, 0.3, 0, [1,1,0], 1);
    hold on 
end