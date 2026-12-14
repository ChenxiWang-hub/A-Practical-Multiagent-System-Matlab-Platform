clear all
close all
clc
Adjacent = [0 1 0 0 0 0 1 1;
            0 0 0 0 1 0 0 1;
            0 0 0 0 0 1 1 1;
            0 0 1 0 0 0 0 0;
            0 1 0 1 0 0 1 1;
            1 0 1 0 0 0 1 0;
            0 1 1 0 0 1 0 1;
            0 0 0 0 0 0 0 0]   % 邻接矩阵
A = [0 0.1
     0 0];     % 状态矩阵
B = [0 0.1]';    % 输入矩阵
x1_1 = [80,6]';x2_1 = [3,-2]';x3_1 = [50,8]';x4_1 = [30,8]';x5_1 = [40,2]';x6_1 = [10,20]'; x7_1 = [40,9]'; % 智能体初值
f1_1 = [50,1]';f2_1 = [40,1]';f3_1 = [30,1]';f4_1 = [20,1]';f5_1 = [60,1]';f6_1 = [70,1]'; f7_1 = [80,1]'; % 智能体编队队形
x1_2 = [20,3]';x2_2 = [10,-4]';x3_2 = [30,8]';x4_2 = [15,10]';x5_2 = [20,1]';x6_2 = [30,2]'; x7_2 = [40,40]'; % 智能体初值
f1_2 = [50,1]';f2_2 = [40,1]';f3_2 = [30,1]';f4_2 = [20,1]';f5_2 = [40,1]';f6_2 = [30,1]'; f7_2 = [20,1]'; % 智能体编队队形

x0_1 = [30,5]';x0_2 = [10,5]';
f0_1 = [50,1]';f0_2 = [30,1]';

my_mas = MAS(Adjacent,A,B);
my_mas.RankSet(2,7,1);
my_mas.DimensionSet(2);
my_mas.Set_InitValue_Followers(1,x1_1,x2_1,x3_1,x4_1,x5_1,x6_1,x7_1);
my_mas.Set_InitValue_Followers(2,x1_2,x2_2,x3_2,x4_2,x5_2,x6_2,x7_2);
my_mas.Set_InitValue_Leaders(1,x0_1);
my_mas.Set_InitValue_Leaders(2,x0_2);
my_mas.Set_InitValue_Formation(1,f1_1,f2_1,f3_1,f4_1,f5_1,f6_1,f7_1,f0_1);
my_mas.Set_InitValue_Formation(2,f1_2,f2_2,f3_2,f4_2,f5_2,f6_2,f7_2,f0_2);
my_mas.m_GainK = [-2,-6];
sim = SIMULATE(my_mas,"lead_formation","RungeKutta",0.01,15000);
sim.Input_Trajactory("5*sin(0.07*t)",1,2);  % 输入领导者轨迹u
sim.Run();
draw = PLOT(my_mas,sim);
draw.Plot2D_Trajactory(sim.m_X);
draw.Plot1D_multiply_t(sim.m_X);
draw.Plot3D_xy_t(sim.m_X);
draw.topology();
