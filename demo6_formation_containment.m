clear all
close all
clc
Adjacent = [0 1 0 0 0 0, 0 0 0 1 0;
            0 0 0 0 1 0, 0 0 1 0 1;
            0 1 0 1 0 0, 0 0 0 0 1; 
            0 0 1 0 0 0, 1 0 0 0 1;            
            1 0 1 0 0 0, 0 1 0 0 0;
            0 0 0 0 0 1, 0 1 0 0 1;

            0 0 0 0 0 0, 0 1 0 1 0;
            0 0 0 0 0 0, 1 0 0 0 1;
            0 0 0 0 0 0, 0 0 1 0 1;
            0 0 0 0 0 0, 1 0 0 1 0;
            0 0 0 0 0 0, 0 1 0 1 0]   % 邻接矩阵
A = [0 0.3
     0 0];     % 状态矩阵
B = [0 0.3]';    % 输入矩阵
x1_1 = [80,6]';x2_1 = [3,-2]';x3_1 = [50,8]';x4_1 = [30,8]';x5_1 = [40,2]';x6_1 = [10,20]';  % 跟随者初值
x1_2 = [30,5]';x2_2 = [35,-3]';x3_2 = [-5,9]';x4_2 = [10,-2]';x5_2 = [80,-3]';x6_2 = [50,30]';  % 跟随者初值
f1_1 = [60,0]';f2_1 = [40,0]';f3_1 = [80,0]';f4_1 = [50,0]';f5_1 = [70,0]'; % 领导者编队队形
f1_2 = [60,0]';f2_2 = [40,0]';f3_2 = [40,0]';f4_2 = [20,0]';f5_2 = [20,0]';   % 领导者编队队形
x7_1 = [1 1]';x8_1 = [1 5]';x9_1 = [15,5]';x10_1 = [20,1]';x11_1 = [3,1]'  % 领导者初值
x7_2 = [2 3]';x8_2 = [20 3]';x9_2 = [10,-1]';x10_2 = [15,-1]';x11_2 = [10,2]'  % 领导者初值
my_mas = MAS(Adjacent,A,B);
my_mas.RankSet(2,6,5);
my_mas.DimensionSet(2);
my_mas.Set_InitValue_Followers(1,x1_1,x2_1,x3_1,x4_1,x5_1,x6_1);
my_mas.Set_InitValue_Followers(2,x1_2,x2_2,x3_2,x4_2,x5_2,x6_2);
my_mas.Set_InitValue_Leaders(1,x7_1,x8_1,x9_1,x10_1,x11_1);
my_mas.Set_InitValue_Leaders(2,x7_2,x8_2,x9_2,x10_2,x11_2);
my_mas.Set_InitValue_Formation(1,f1_1,f2_1,f3_1,f4_1,f5_1);
my_mas.Set_InitValue_Formation(2,f1_2,f2_2,f3_2,f4_2,f5_2);
my_mas.m_GainK = [-2,-6];
sim = SIMULATE(my_mas,"containment_formation","RungeKutta",0.01,15000);
sim.Run();
draw = PLOT(my_mas,sim);
[Line,Dot1,Dot2,Axis] = draw.Plot2D_Trajactory(sim.m_X);
draw.frame(Axis(1),2);
draw.Plot1D_multiply_t(sim.m_X);
[Line,Dot1,Dot2,Axis] = draw.Plot3D_xy_t(sim.m_X);
draw.frame(Axis(1),3);
draw.topology();