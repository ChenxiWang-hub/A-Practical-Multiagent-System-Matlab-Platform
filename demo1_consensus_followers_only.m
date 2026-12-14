clear all
close all
clc
Adjacent = [0 1 0 1 0 1;
            1 0 1 0 1 0;
            1 1 0 1 0 1;
            0 0 1 0 0 1;
            0 1 0 1 0 0;
            1 0 1 0 1 0]   % 邻接矩阵
A = [0 0.08
     0 0];     % 状态矩阵
B = [0 0.1]';    % 输入矩阵
x1 = [100,0]';x2 = [110,0]';x3 = [0,0]';x4 = [80,0]';x5 = [-30,0]';x6 = [10,0]';  % 跟随者初值
my_mas = MAS(Adjacent,A,B);
my_mas.RankSet(1);
my_mas.DimensionSet(1);
my_mas.Set_InitValue_Followers(1,x1,x2,x3,x4,x5,x6);
my_mas.m_GainK = [-2,-6];
sim = SIMULATE(my_mas,"consensus","RungeKutta",0.1,15000);     % 龙格库塔法 （如果采用直接演化方法，请注释掉此行，并取消下一行注释）
% sim = SIMULATE(my_mas,"consensus","Direct_Evolve",0.005,70000);   % 直接演化差分方程方法
sim.Run();
draw = PLOT(my_mas,sim);
draw.Plot1D_multiply_t(sim.m_X);
draw.topology();
