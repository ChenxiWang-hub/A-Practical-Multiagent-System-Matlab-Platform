classdef MAS <handle
    % MAS类,用于构建一个多智能体系统。
    %   创建方法：
    %       1.MAS(Arg1,Arg2)              
    %       2.MAS(Arg1,Arg2,Arg3)         
    %       3.MAS(Arg1,Arg2,Arg3,Arg4)    
    %       4.MAS(Arg1,Arg2,Arg3,Arg4,Arg5)            
    %           Arg1:邻接矩阵       
    %           Arg2:系统矩阵A       
    %           Arg3:输入矩阵B       
    %           Arg4:输出矩阵C
    %           Arg5:扰动矩阵E
    %   属性：
    %        1. m_model         模型信息
    %        2. m_topology      拓扑信息
    %        3. m_order         系统阶数
    %        4. m_agentSize     智能体总数
    %        5. m_rank          智能体属性
    %        6. m_xl            领导者初值
    %        7. m_xf            跟随者初值
    %        8. m_x             所有智能体初值(先跟随者,后领导者)
    %        9. m_xformation    编队队形      
    %        10.m_dimension     系统维数
    %        11.m_Followers     跟随者个数
    %        12.m_Leaders       领导者个数
    %        13.m_GainK         增益矩阵K(需要通过外部设定!)
    %        14.m_inputOrder;   输入阶数
    %   方法：
    %        1. RankSet         设置Agent身份种类
    %        2. DimensionSet    设置维数
    %        3. Set_InitValue_Followers         设置跟随者初值
    %        4. Set_InitValue_Leaders           设置领导者初值
    %        5. Set_InitValue_Formation         设置编队队形信息
    %        6. Display_Properties              打印所有属性
    %        7. State_Connect                   状态连接函数
    %        8. Cal_formation                   队形生成函数 
    %        9. Update                          信息更新函数
    properties
        m_model;         % 模型信息
        m_topology;      % 拓扑信息
        m_order;         % 阶数
        m_agentSize;     % 智能体个数
        m_rank;          % 智能体属性列表
        m_xl;            % 领导者初值
        m_xf;            % 跟随者初值
        m_x;             % 所有智能体初值(先跟随者，后领导者)
        m_xformation     % 编队队形
        m_dimension;     % 维度
        m_Followers;     % 跟随者个数   
        m_Leaders;       % 领导者个数
        m_GainK;         % 增益K(需要通过外部设定！)
        m_inputOrder;    % 输入阶数
    end

    methods
%% 这一段是跟赋初值相关的
        function obj = MAS(adjacent, varargin) % 构造函数
            num = size(varargin,2);
            obj.m_topology.A = adjacent;
            obj.m_agentSize = size(adjacent,1);
            obj.m_order = size(varargin{1},1);
            [obj.m_topology.L,obj.m_topology.D] = laplacematrix(adjacent);
            switch num
                case 1
                    obj.m_model.A = varargin{1};
                case 2
                    obj.m_model.A = varargin{1};
                    obj.m_model.B = varargin{2};
                    obj.m_inputOrder = size(obj.m_model.B,2);
                case 3
                    obj.m_model.A = varargin{1};
                    obj.m_model.B = varargin{2};
                    obj.m_model.C = varargin{3};
                    obj.m_inputOrder = size(obj.m_model.B,2);
                case 4
                    obj.m_model.A = varargin{1};
                    obj.m_model.B = varargin{2};
                    obj.m_model.C = varargin{3};
                    obj.m_model.E = varargin{4};
                    obj.m_inputOrder = size(obj.m_model.B,2);
                otherwise
                    error("输入的参数太多！");
            end
        end

        function RankSet(obj,flag,varargin)  % 设置属性
            % RankSet(obj,flag,Arg1,Arg2)
            % 功能:设置智能体属性。
            % 参数：
            %       flag:取1,代表系统只含follower;取2代表系统有follower和leader。
            %       Arg1、2: 如果flag取1,可以不用设置;如果flag取2,则Arg1为跟随者个数，Arg2为领导者个数。
            n = length(varargin);
            if (flag == 1)
                obj.m_rank = "followers";
                obj.m_Followers = obj.m_agentSize;
            elseif (flag == 2)
                obj.m_rank = "followers and leaders";
                obj.m_Followers = varargin{1};  % 跟随者个数
                obj.m_Leaders = varargin{2};  % 领导者个数
            end
        end

        function DimensionSet(obj,dimension)  % 设置维度
            % DimensionSet(obj,dimension)
            % 功能:设置MAS维数。
            % 参数：
            %       dimension:维数。
            obj.m_dimension = dimension;
            obj.m_xf = zeros(obj.m_Followers * obj.m_order,dimension);
            if (obj.m_rank == "followers and leaders")
                obj.m_xl = zeros(obj.m_Leaders * obj.m_order,dimension);
                obj.m_topology.LFF = obj.m_topology.L(1:obj.m_Followers, 1:obj.m_Followers);
                obj.m_topology.LFR = obj.m_topology.L(1:obj.m_Followers, obj.m_Followers+1:end);
                obj.m_topology.LRR = obj.m_topology.L(obj.m_Followers+1:end, obj.m_Followers+1:end);
                [obj.m_topology.L_f,obj.m_topology.D_f] = laplacematrix(obj.m_topology.A(1:obj.m_Followers,1:obj.m_Followers));
            end
        end

        function Set_InitValue_Followers(obj,dimension,varargin)  % 跟随者初值
            % Set_InitValue_Followers(obj,dimension,varargin)
            % 功能:设置跟随者初值。
            % 参数：
            %       dimension:表示该初值列表为第dimension维的初值。
            %       varargin: 列向量序列，如[1,2]',[2,3]',...。
            if (dimension > obj.m_dimension)
                error("维数不对！")
            end
            n = size(varargin,2);       
            temp = [];
            for i = [1:n]
                temp = [temp;varargin{i}];
            end
            obj.m_xf(:,dimension:dimension) = temp;
            obj.m_x = obj.State_Connect(obj.m_xf,obj.m_xl); 
        end

        function Set_InitValue_Leaders(obj,dimension,varargin)    % 领导者初值
            % Set_InitValue_Leaders(obj,dimension,varargin)
            % 功能:设置领导者初值。
            % 参数：
            %       dimension:表示该初值列表为第dimension维的初值。
            %       varargin: 列向量序列，如[1,2]',[2,3]',...。
            if (dimension > obj.m_dimension)
                error("维数不对！")
            end
            n = size(varargin,2);
            temp = [];
            for i = [1:n]
                temp = [temp;varargin{i}];
            end
            obj.m_xl(:,dimension:dimension) = temp;
            obj.m_x = obj.State_Connect(obj.m_xf,obj.m_xl);
        end

        function Set_InitValue_Formation(obj,dimension,varargin)  % 队形
            % Set_InitValue_Formation(obj,dimension,varargin)
            % 功能:设置编队队形值。
            % 参数：
            %       dimension:表示该初值列表为第dimension维的初值。
            %       varargin: 列向量序列，如[1,2]',[2,3]',...。
            if (dimension > obj.m_dimension)
                error("维数不对！")
            end 
            n = length(varargin);
            temp = [];
            for i = [1:n]
                temp = [temp;varargin{i}];
            end
            obj.m_xformation(:,dimension:dimension) = temp;
        end

        function Update(obj,varargin)
            % Update(obj,varargin)
            % 功能:更新系统参数。
            % 参数：
            %       varargin:
            %       1个参数：新邻接矩阵
            %       2个参数：+系统矩阵A
            %       3个参数：+输入矩阵B
            %       4个参数：+输出矩阵C
            %       5个参数：+扰动矩阵E
            switch length(varargin)
                case 1
                    obj.m_topology.A = varargin{1};
                case 2
                    obj.m_topology.A = varargin{1};
                    obj.m_model.A = varargin{2};
                case 3
                    obj.m_topology.A = varargin{1};
                    obj.m_model.A = varargin{2};
                    obj.m_model.B = varargin{3};
                case 4
                    obj.m_topology.A = varargin{1};
                    obj.m_model.A = varargin{2};
                    obj.m_model.B = varargin{3};
                    obj.m_model.C = varargin{4};
                case 5
                    obj.m_topology.A = varargin{1};
                    obj.m_model.A = varargin{2};
                    obj.m_model.B = varargin{3};
                    obj.m_model.C = varargin{4};
                    obj.m_model.E = varargin{5};
                otherwise
                    error("输入的参数太多！");
            end
            % 更新拓扑信息
            [obj.m_topology.L, obj.m_topology.D] = laplacematrix(obj.m_topology.A);
            obj.m_topology.LFF = obj.m_topology.L(1:obj.m_Followers, 1:obj.m_Followers);
            obj.m_topology.LFR = obj.m_topology.L(1:obj.m_Followers, obj.m_Followers+1:end);
            obj.m_topology.LRR = obj.m_topology.L(obj.m_Followers+1:end, obj.m_Followers+1:end);
            [obj.m_topology.L_f,obj.m_topology.D_f] = laplacematrix(obj.m_topology.A(1:obj.m_Followers,1:obj.m_Followers));
            obj.m_topology.Invlff_lfr = inv(obj.m_topology.LFF)*obj.m_topology.LFR;
        end

        function Display_Properties(obj)
            % Display_Properties(obj)
            % 功能:打印对象的属性。
              disp("-----------------MAS信息------------------")
              disp(["系统矩阵A","=",mat2str(obj.m_model.A)])
              disp(["输入矩阵B","=",mat2str(obj.m_model.B)])
              disp("Laplace矩阵：")
              obj.m_topology.L 
              disp(["系统阶数","=",obj.m_order])
              disp(["系统维数","=",obj.m_dimension])
              disp(["智能体总数","=",obj.m_agentSize])
              disp(["系统类型",obj.m_rank])
              disp(["领导者个数","=",obj.m_Leaders])
              disp(["跟随者个数","=",obj.m_Followers])
              disp("领导者状态初值")
              obj.m_xl
              disp("跟随者状态初值")
              obj.m_xf
              disp("编队信息")
              obj.m_xformation
              disp("增益矩阵")
              obj.m_GainK
              disp("--------------------------------------")
        end
%% 这一段是跟操作有关的
        function result = State_Connect(~,varargin)   % 向量连接
            % result = State_Connect(~,varargin)
            % 功能:对varargin中的矩阵进行拼接。
            % 举例：
            %       varargin为:[1,2;3,4],[-1,-2;-3,-4];
            %       那么result为:[1,2;3,4;-1,-2;-3,-4]。
            n = length(varargin);
            result = [];
            for i = [1:n]
                result = [result;varargin{i}];
            end
        end

        function [x_formation_x, x_formation_y]  = Cal_formation(~,position,num,r)    % 返回虚拟编队队形
            % [x_formation_x, x_formation_y] = Cal_formation(~,position,num,r)
            % 功能:自动以position为中心生成队形坐标。
            % 参数：
            %       position:平面中心坐标。
            %       num:队形中,节点个数。
            %       r:队形半径。
            %       x_formation_x:x轴队形。
            %       x_formation_y:y轴队形。
            position = position';
            temp = r * [cos(0.1+deg2rad([0:360/num:360-360/num]));sin(0.2+deg2rad([0:360/num:360-360/num]))];
            for i = [1:size(temp,2)]
                x_formation_x(2*i-1,1) = position(1) + temp(1,i);   % 第1维第一阶
                x_formation_x(2*i,1) = 1;                         % 第1维第二阶
                x_formation_y(2*i-1,1) = position(2) + temp(2,i);   % 第2维
                x_formation_y(2*i,1) = 1;
            end
        end

    end
end