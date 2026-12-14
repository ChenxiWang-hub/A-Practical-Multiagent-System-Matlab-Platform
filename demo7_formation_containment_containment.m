clear all
close all
clc
A = [0 0.3
     0 0];     % 状态矩阵
B = [0 0.3]';    % 输入矩阵

Adjacent_Leaders_Assistances = ...
           [0 1 0 0 0 0, 0 0 0 1 0;
            0 0 0 0 1 0, 0 0 1 0 1;
            0 1 0 1 0 0, 0 0 0 0 1; 
            0 0 -1 0 0 0, 1 0 0 0 1;            
            1 0 1 0 0 0, 0 1 0 0 0;
            0 0 0 0 0 1, 0 1 0 0 1;

            0 0 0 0 0 0, 0 1 0 1 0;
            0 0 0 0 0 0, 1 0 0 0 1;
            0 0 0 0 0 0, 0 0 1 0 1;
            0 0 0 0 0 0, 1 0 0 1 0;
            0 0 0 0 0 0, 0 1 0 1 0]   % Leaders和Assistances之间的邻接矩阵


Adjacent_Cluster1_FF = ...
            [ 0 1 1;
              1 0 0;
              0 1 0]  % 簇1内部Followers之间的邻接矩阵

Adjacent_Cluster2_FF = ...
            [ 0 1 1;
              1 0 0;
              0 1 0]  % 簇2内部Followers之间的邻接矩阵

Adjacent_Cluster1_FR = ...
            [ 1 0 1;
              1 1 0;
              1 1 0]  % 簇1Assistances和Followers之间的邻接矩阵

Adjacent_Cluster2_FR = ...
            [ 1 0 1;
              1 1 0;
              1 1 0]  % 簇2Assistances和Followers之间的邻接矩阵

%% 邻接矩阵合并
Adjacent = zeros(size(Adjacent_Leaders_Assistances,1) + size(Adjacent_Cluster1_FF,1) + size(Adjacent_Cluster2_FF,1))

cursor_x_l = 1;
cursor_y_l = 1;
cursor_x_r = cursor_x_l + size(Adjacent_Cluster1_FF,2) - 1;
cursor_y_r = cursor_y_l + size(Adjacent_Cluster1_FF,1) - 1;
Adjacent(cursor_y_l:cursor_y_r,cursor_x_l:cursor_x_r) = Adjacent_Cluster1_FF

cursor_x_l = cursor_x_r + 1;
cursor_y_l = cursor_y_r + 1;
cursor_x_r = cursor_x_l + size(Adjacent_Cluster2_FF,2) - 1;
cursor_y_r = cursor_y_l + size(Adjacent_Cluster2_FF,1) - 1;
Adjacent(cursor_y_l:cursor_y_r,cursor_x_l:cursor_x_r) = Adjacent_Cluster2_FF

cursor_x_l = cursor_x_r + 1;
cursor_y_l = 1;
cursor_x_r = cursor_x_l + size(Adjacent_Cluster1_FR,2) - 1;
cursor_y_r = cursor_y_l + size(Adjacent_Cluster1_FR,1) - 1;
Adjacent(cursor_y_l:cursor_y_r,cursor_x_l:cursor_x_r) = Adjacent_Cluster1_FR

cursor_x_l = cursor_x_r + 1;
cursor_y_l = cursor_y_r + 1;
cursor_x_r = cursor_x_l + size(Adjacent_Cluster2_FR,2) - 1;
cursor_y_r = cursor_y_l + size(Adjacent_Cluster2_FR,1) - 1;
Adjacent(cursor_y_l:cursor_y_r,cursor_x_l:cursor_x_r) = Adjacent_Cluster2_FR

cursor_x_l = size(Adjacent_Cluster1_FF,2) + size(Adjacent_Cluster2_FF,2) + 1;
cursor_y_l = size(Adjacent_Cluster1_FF,1) + size(Adjacent_Cluster2_FF,1) + 1;
cursor_x_r = size(Adjacent,2);
cursor_y_r = size(Adjacent,1);
Adjacent(cursor_y_l:cursor_y_r,cursor_x_l:cursor_x_r) = Adjacent_Leaders_Assistances
%% 赋初值
x1_1 = [80,6]';x2_1 = [3,-2]';x3_1 = [50,8]';x4_1 = [30,8]';x5_1 = [40,2]';x6_1 = [10,20]';x7_1 = [50,20]';x8_1 = [20,-5]';x9_1 = [3,20]';x10_1 = [-10,40]';x11_1 = [0,-5]';x12_1 = [-10,30]';  % 跟随者初值
x1_2 = [30,5]';x2_2 = [35,-3]';x3_2 = [-5,9]';x4_2 = [10,-2]';x5_2 = [80,-3]';x6_2 = [50,30]';x7_2 = [20,20]';x8_2 = [-3,-5]';x9_2 = [-8,20]';x10_2 = [-10,20]';x11_2 = [10,23]';x12_2 = [60,20]'; % 跟随者初值
f1_1 = [60,0]';f2_1 = [40,0]';f3_1 = [80,0]';f4_1 = [50,0]';f5_1 = [70,0]'; % 领导者编队队形
f1_2 = [60,0]';f2_2 = [40,0]';f3_2 = [40,0]';f4_2 = [20,0]';f5_2 = [20,0]';   % 领导者编队队形
x13_1 = [1 5]';x14_1 = [15,5]';x15_1 = [20,1]';x16_1 = [3,1]';x17_1 = [1 1]';  % 领导者初值
x13_2 = [20 3]';x14_2 = [10,-1]';x15_2 = [15,-1]';x16_2 = [10,2]';x17_2 = [2 3]';  % 领导者初值
my_mas = MAS(Adjacent,A,B);
my_mas.RankSet(2,12,5);
my_mas.DimensionSet(2);
my_mas.Set_InitValue_Followers(1,x1_1,x2_1,x3_1,x4_1,x5_1,x6_1,x7_1,x8_1,x9_1,x10_1,x11_1,x12_1);
my_mas.Set_InitValue_Followers(2,x1_2,x2_2,x3_2,x4_2,x5_2,x6_2,x7_2,x8_2,x9_2,x10_2,x11_2,x12_2);
my_mas.Set_InitValue_Leaders(1,x13_1,x14_1,x15_1,x16_1,x17_1);
my_mas.Set_InitValue_Leaders(2,x13_2,x14_2,x15_2,x16_2,x17_2);
my_mas.Set_InitValue_Formation(1,f1_1,f2_1,f3_1,f4_1,f5_1);
my_mas.Set_InitValue_Formation(2,f1_2,f2_2,f3_2,f4_2,f5_2);
my_mas.m_GainK = [-2,-6];
%% 仿真
sim = SIMULATE(my_mas,"containment_formation","RungeKutta",0.01,15000);
sim.Run();
%% 绘图
draw = PLOT(my_mas,sim);
draw.Plot2D_Trajactory(sim.m_X,3,6,12);
draw.Plot1D_multiply_t(sim.m_X);
draw.Plot3D_xy_t(sim.m_X,3,6,12);
draw.topology();