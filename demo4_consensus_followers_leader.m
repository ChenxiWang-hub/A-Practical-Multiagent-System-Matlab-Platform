clear all
close all
clc
Adjacent = [0 0 0 0 0 0 0 0 0 0 0 1;
            0 0 0 0 0 0 0 0 0 0 0 1;
            0 0 0 0 0 0 0 0 0 0 0 1;
            0 0 1 0 0 0 0 0 0 0 0 0;
            0 0 1 0 0 0 0 0 0 0 0 0;
            0 0 0 0 1 0 0 0 0 0 0 0;
            0 0 0 0 1 0 0 0 0 0 0 0;
            0 0 0 0 0 0 1 0 0 0 0 0;
            0 0 0 0 0 0 1 0 0 0 0 0;
            0 0 0 0 0 0 0 0 1 0 0 0;
            0 0 0 0 0 0 0 0 1 0 0 0;
            0 0 0 0 0 0 0 0 0 0 0 0]   % 邻接矩阵
A = [0 0.08;
     0 0];     % 状态矩阵
B = [0 0.1]';    % 输入矩阵
x1 = [80,0]';x2 = [3,0]';x3 = [50,0]';x4 = [30,0]';x5 = [40,0]';x6 = [10,0]';  % 跟随者初值
x7 = [20,0]';x8 = [-3,0]';x9 = [-50,0]';x10 = [-30,0]';x11 = [-40,0]';
x_leader = [70,0]';
my_mas = MAS(Adjacent,A,B);
my_mas.RankSet(2,11,1);
my_mas.DimensionSet(1);
my_mas.Set_InitValue_Followers(1,x1,x2,x3,x4,x5,x6,x7,x8,x9,x10,x11);
my_mas.Set_InitValue_Leaders(1,x_leader);
my_mas.m_GainK = [-2,-6];
sim = SIMULATE(my_mas,"consensus","RungeKutta",0.1,3000);
sim.Run();
draw = PLOT(my_mas,sim);
draw.Plot1D_multiply_t(sim.m_X);
draw.topology();
