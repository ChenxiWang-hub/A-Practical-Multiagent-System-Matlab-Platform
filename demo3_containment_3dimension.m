clear
clc
Adjacent = [0 1 0 0 0 0, 0 0 0 1;
            0 0 0 0 1 0, 0 0 1 0;
            0 0 0 0 0 1, 0 1 0 0;
            0 0 1 0 0 0, 1 0 0 0;
            0 1 0 1 0 0, 0 0 0 0;
            1 0 1 0 0 0, 0 0 0 0;

            0 0 0 0 0 0, 0 0 0 0;
            0 0 0 0 0 0, 0 0 0 0;
            0 0 0 0 0 0, 0 0 0 0;
            0 0 0 0 0 0, 0 0 0 0;]   % 邻接矩阵
A = [0 0.1
     0 0];     % 状态矩阵
B = [0 0.1]';    % 输入矩阵
x1_1 = [80,6]';x2_1 = [3,-2]';x3_1 = [50,8]';x4_1 = [30,8]';x5_1 = [40,2]';x6_1 = [10,20]';  % 跟随者初值
x7_1 = [1 1]';x8_1 = [1 5]';x9_1 = [15,5]';x10_1 = [20,1]';  % 领导者初值
x1_2 = [30,5]';x2_2 = [35,-3]';x3_2 = [-5,9]';x4_2 = [10,-2]';x5_2 = [80,-3]';x6_2 = [50,30]';  % 跟随者初值
x7_2 = [2 3]';x8_2 = [0 3]';x9_2 = [10,-1]';x10_2 = [15,-1]';  % 领导者初值
x1_3 = [20,2]';x2_3 = [40,-6]';x3_3 = [10,20]';x4_3 = [40,2]';x5_3 = [80,2]';x6_3 = [-10,20]';  % 跟随者初值
x7_3 = [20 2]';x8_3 = [12 1]';x9_3 = [30,-1]';x10_3 = [1,-1]';  % 领导者初值

my_mas = MAS(Adjacent,A,B);
my_mas.RankSet(2,6,4);
my_mas.DimensionSet(3);
my_mas.Set_InitValue_Followers(1,x1_1,x2_1,x3_1,x4_1,x5_1,x6_1);
my_mas.Set_InitValue_Followers(2,x1_2,x2_2,x3_2,x4_2,x5_2,x6_2);
my_mas.Set_InitValue_Followers(3,x1_3,x2_3,x3_3,x4_3,x5_3,x6_3);
my_mas.Set_InitValue_Leaders(1,x7_1,x8_1,x9_1,x10_1);
my_mas.Set_InitValue_Leaders(2,x7_2,x8_2,x9_2,x10_2);
my_mas.Set_InitValue_Leaders(3,x7_3,x8_3,x9_3,x10_3);
my_mas.m_GainK = [-2,-6];
sim = SIMULATE(my_mas,"containment","RungeKutta",0.01,15000);
sim.Run();
draw = PLOT(my_mas,sim);
draw.Plot3D_Trajactory(sim.m_X);
draw.Plot1D_multiply_t(sim.m_X);
draw.topology();