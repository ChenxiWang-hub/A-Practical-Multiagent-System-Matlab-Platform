classdef SIMULATE<handle
    % SIMULATE类,用于构建一个多智能体系统。
    %   创建方法：            
    %       1.MAS(Arg1,Arg2,Arg3)         
    %       2.MAS(Arg1,Arg2,Arg3,Arg4,Arg5)            
    %           Arg1:一个MAS对象       
    %           Arg2:系统的控制目标。具体可填:
    %                   "containment"
    %                   "formation"
    %                   "consensus"
    %                   "containment_formation"
    %                   "lead_formation"
    %                   "follower_containmation"
    %           Arg3:计算方法。具体可填：
    %                   "RungeKutta"
    %                   "Direct_Evolve"
    %           Arg4:仿真采样周期，如果不填默认为0.01
    %           Arg5:仿真循环次数，如果不填默认为15000
    %   属性：
    %       1.m_mas;        多智能体系统对象
    %       2.m_h;          采样周期
    %       3.m_iteral;     循环次数
    %       4.m_t;          仿真时间序列
    %       5.m_X;          状态大向量
    %       6.m_E;          误差大向量
    %       7.m_U;          控制值大向量    
    %       8.m_objective;  控制目标
    %       9.m_CalManner;  求解算法
    %   方法：
    %       1. Run                启动仿真
    %       2. Input_Trajactory   输入预定轨迹
    properties
        m_mas;      % 多智能体系统
        m_h;          % 采样周期
        m_iteral;     % 迭代次数
        m_t;          % 仿真时间序列
        m_X;          % 状态大向量
        m_E;          % 误差大向量
        m_U;          % 控制值大向量 
        m_trajactory; % 给定轨迹
        m_objective;  % 控制目标
        m_CalManner;  % 求解算法
        m_waitbar;    % 进度条句柄
    end

%% 公有方法
    methods       
        function obj = SIMULATE(mas,objective,CalManner,varargin)     % 构造函数
            obj.m_mas = mas;
            obj.m_objective = objective;
            obj.m_CalManner = CalManner;
            obj.m_waitbar = waitbar(0,"等待中...");
            if (length(varargin) > 2)
                error("输入的参数太多");
            end
            if (length(varargin) == 0)
                obj.m_h = 0.01;
                obj.m_iteral = 15000;            
            else
                obj.m_h = varargin{1};
                obj.m_iteral = varargin{2};
            end
            obj.m_t = [0: obj.m_h: obj.m_h*obj.m_iteral];
            obj.m_X = zeros(length(obj.m_mas.m_x),obj.m_iteral,obj.m_mas.m_dimension);
            obj.m_E = zeros(length(obj.m_mas.m_x),obj.m_iteral,obj.m_mas.m_dimension);
            obj.m_U = zeros(size(obj.m_mas.m_model.B,2)*obj.m_mas.m_agentSize,obj.m_iteral);
            obj.m_trajactory = zeros(obj.m_mas.m_inputOrder,obj.m_iteral,obj.m_mas.m_dimension);
            for i = [1:obj.m_mas.m_dimension]
                obj.m_X(:,1,i) = obj.m_mas.m_x(:,i);    % 大矩阵赋第一列状态
            end
        end

        function Run(obj)       % 启动仿真
            % Run(obj)
            % 功能:启动仿真过程。
            switch obj.m_CalManner
                case "RungeKutta"
                    obj.RungeKutta();
                case "Direct_Evolve"
                    obj.Direct_Evolve();  
                otherwise
                    error("无该方法！");
            end
        end

        function result = Input_Trajactory(obj,string,inputOrder,dimension)      % 输入领导者的给定轨迹
            % result = Input_Trajactory(obj,string,order,dimension)
            % 功能:输入参考轨迹。
            % 参数：    
            %          1.result:返回值，返回当前的轨迹矩阵            
            %          2.string:输入字符串，即轨迹的函数表达式，可用t、X、k作为变量 
            %          3.iputOrder:作为第几阶输入的轨迹
            %          4.dimension:作为第几维的轨迹
            t = obj.m_t(1:end-1);
            x = obj.m_t(1:end-1);
            k = obj.m_t(1:end-1);
            if (inputOrder > obj.m_mas.m_inputOrder | dimension > obj.m_mas.m_dimension)
                error("输入的维数和阶数超出范围！");
            end
            obj.m_trajactory(inputOrder,:,dimension) = eval(string);
            result = obj.m_trajactory;
        end

    end
%% 私有方法 差分方程处理方法
    methods(Access = 'private') 
       % 这是我们程序的重中之重！！！
       % 我们每有一个新的想法，都要创建一个新的以控制目标为名字的函数，用于具体的仿真实现。
        function Direct_Evolve(obj)     % 直接迭代差分方程求解
            switch obj.m_objective
                case "consensus"
                    obj.Direct_Evolve_Consensus();
                otherwise
                    error("无该控制目标！");
            end
        end

        function RungeKutta(obj)    % 龙格库塔法求解
            switch obj.m_objective      
                case "containment"      % 1. 包含控制
                    obj.RungeKutta_Containment();
                case "consensus"        % 2. 一致性
                    obj.RungeKutta_Consensus();
                case "formation"        % 3. 编队
                    obj.RungeKutta_Formation();
                case "containment_formation"    % 4. 包含编队
                     obj.RungeKutta_Containment_Formation();
                case "lead_formation"   % 5. 领导编队
                     obj.RungeKutta_Lead_Formation();
                case "follower_containmation"  % 6. 跟随者包含编队
                     obj.RungeKutta_Follower_Containmation();
                otherwise
                    error("无该控制目标！");
            end
        end
        
    end
%% 私有方法 具体控制目标   
    methods(Access = 'private')
        
        function Direct_Evolve_Consensus(obj)       % 直接迭代求一致性控制
            A = obj.m_mas.m_model.A;
            B = obj.m_mas.m_model.B;
            h = obj.m_h;
            I = eye(obj.m_mas.m_order);
            for k = [1:obj.m_iteral-1]
                waitbar(i/obj.m_iteral,obj.m_waitbar,"等待中...");
                for i = [1:obj.m_mas.m_agentSize]
                    x = obj.m_mas.m_x(obj.m_mas.m_order*(i-1)+1:obj.m_mas.m_order*i);
                    u = corperate(i);             % 控制作用
                    x =  (h*A + I)*x + h*B*u;     % 闭环系统
                    obj.m_mas.m_x(obj.m_mas.m_order*(i-1)+1:obj.m_mas.m_order*i) = x;
                    for j = [1:obj.m_mas.m_dimension]
                        obj.m_X(:,k+1,j) = obj.m_mas.m_x(:,j);    % 记录进大矩阵
                    end
                end
            end
            delete(obj.m_waitbar);
            function y = corperate(i)   % 控制协议
                xi = obj.m_mas.m_x(obj.m_mas.m_order*(i-1)+1:obj.m_mas.m_order*i);
                Adjacent = obj.m_mas.m_topology.A;
                y = 0;
                for j = [1:obj.m_mas.m_agentSize]
                    xj = obj.m_mas.m_x(obj.m_mas.m_order*(j-1)+1:obj.m_mas.m_order*j);
                    y = y + Adjacent(i,j)*(xi - xj);
                end
                    y = obj.m_mas.m_GainK * y;
            end
        end

        function RungeKutta_Lead_Formation(obj)     % 龙格库塔法求领导编队控制
            for i = [1:obj.m_iteral-1]
                waitbar(i/obj.m_iteral,obj.m_waitbar,"等待中...");
                k_1 = f(obj.m_mas.m_x,i);
                k_2 = f(obj.m_mas.m_x + k_1*obj.m_h/2,i);
                k_3 = f(obj.m_mas.m_x + k_2*obj.m_h/2,i);
                k_4 = f(obj.m_mas.m_x + k_3*obj.m_h/2,i);
                obj.m_mas.m_x = obj.m_mas.m_x + obj.m_h*(k_1 + 2*k_2 + 2*k_3 + k_4)/6;              
                for j = [1:obj.m_mas.m_dimension]
                    obj.m_X(:,i+1,j) = obj.m_mas.m_x(:,j);    % 记录进大矩阵
                end
            end
            delete(obj.m_waitbar);
            function y = f(x,i)
                y = zeros(obj.m_mas.m_agentSize * obj.m_mas.m_order,obj.m_mas.m_dimension);
                tra_temp = reshape(obj.m_trajactory(1:obj.m_mas.m_inputOrder,i,:),obj.m_mas.m_inputOrder,obj.m_mas.m_dimension);
                y1 = kron(eye(obj.m_mas.m_agentSize),obj.m_mas.m_model.A) * x;
                y1(end-1:end,:) = obj.m_mas.m_model.A * x(end-1:end,:) + obj.m_mas.m_model.B * tra_temp; % 给定轨迹赋值
                y2 = kron(obj.m_mas.m_topology.L, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * (x + obj.m_mas.m_xformation);
                y = y1 + y2;
            end
        end

        function RungeKutta_Containment(obj)       % 龙格库塔法求包含控制
            for i = [1:obj.m_iteral-1]
                waitbar(i/obj.m_iteral,obj.m_waitbar,"等待中...");
                k_1 = f(obj.m_mas.m_x);
                k_2 = f(obj.m_mas.m_x + k_1*obj.m_h/2);
                k_3 = f(obj.m_mas.m_x + k_2*obj.m_h/2);
                k_4 = f(obj.m_mas.m_x + k_3*obj.m_h/2);
                obj.m_mas.m_x = obj.m_mas.m_x + obj.m_h*(k_1 + 2*k_2 + 2*k_3 + k_4)/6;              
                for j = [1:obj.m_mas.m_dimension]
                    obj.m_X(:,i+1,j) = obj.m_mas.m_x(:,j);    % 记录进大矩阵
                end
            end
            delete(obj.m_waitbar);
            function y = f(x)
                y = zeros(obj.m_mas.m_agentSize * obj.m_mas.m_order,obj.m_mas.m_dimension);
                y1 = kron(eye(obj.m_mas.m_agentSize),obj.m_mas.m_model.A) * x;
                y2 = kron(obj.m_mas.m_topology.L, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * x;
                y = y1 + y2;
            end
        end

        function RungeKutta_Follower_Containmation(obj)       % 龙格库塔法求跟随者包含编队
            for i = [1:obj.m_iteral-1]
                waitbar(i/obj.m_iteral,obj.m_waitbar,"等待中...");
                k_1 = f(obj.m_mas.m_x);
                k_2 = f(obj.m_mas.m_x + k_1*obj.m_h/2);
                k_3 = f(obj.m_mas.m_x + k_2*obj.m_h/2);
                k_4 = f(obj.m_mas.m_x + k_3*obj.m_h/2);
                obj.m_mas.m_x = obj.m_mas.m_x + obj.m_h*(k_1 + 2*k_2 + 2*k_3 + k_4)/6;              
                for j = [1:obj.m_mas.m_dimension]
                    obj.m_X(:,i+1,j) = obj.m_mas.m_x(:,j);    % 记录进大矩阵
                end
            end
            delete(obj.m_waitbar);
            function y = f(x)
                y = zeros(obj.m_mas.m_agentSize * obj.m_mas.m_order,obj.m_mas.m_dimension);
                x_follower = x(1:obj.m_mas.m_order*obj.m_mas.m_Followers,:); 
                x_leader = x(obj.m_mas.m_order*obj.m_mas.m_Followers+1:end,:);
                y1 = kron(eye(obj.m_mas.m_agentSize),obj.m_mas.m_model.A) * x;
                y2 = kron(obj.m_mas.m_topology.L_f, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * (x_follower + obj.m_mas.m_xformation);
                y3 = kron(-sum(obj.m_mas.m_topology.LFR(1,:)),obj.m_mas.m_model.B*obj.m_mas.m_GainK) * x_follower(1:obj.m_mas.m_order,:) + kron(obj.m_mas.m_topology.LFR(1,:), obj.m_mas.m_model.B*obj.m_mas.m_GainK) * x_leader;
                y(1:obj.m_mas.m_order,:) = y1(1:obj.m_mas.m_order,:) + y2(1:obj.m_mas.m_order,:) + y3;
                y(obj.m_mas.m_order+1:obj.m_mas.m_order*obj.m_mas.m_Followers,:) = y1(obj.m_mas.m_order+1:obj.m_mas.m_order*obj.m_mas.m_Followers,:) + y2(obj.m_mas.m_order+1:end,:);
                y(obj.m_mas.m_order*obj.m_mas.m_Followers+1:end,:) = y1(obj.m_mas.m_order*obj.m_mas.m_Followers+1:end,:);
            end
        end 

        function RungeKutta_Consensus(obj)       % 龙格库塔法求一致性
            for i = [1:obj.m_iteral-1]
                waitbar(i/obj.m_iteral,obj.m_waitbar,"等待中...");
                k_1 = f(obj.m_mas.m_x);
                k_2 = f(obj.m_mas.m_x + k_1*obj.m_h/2);
                k_3 = f(obj.m_mas.m_x + k_2*obj.m_h/2);
                k_4 = f(obj.m_mas.m_x + k_3*obj.m_h/2);
                obj.m_mas.m_x = obj.m_mas.m_x + obj.m_h*(k_1 + 2*k_2 + 2*k_3 + k_4)/6;              
                for j = [1:obj.m_mas.m_dimension]
                    obj.m_X(:,i+1,j) = obj.m_mas.m_x(:,j);    % 记录进大矩阵
                end
            end
            delete(obj.m_waitbar);
            function y = f(x)
                y = zeros(obj.m_mas.m_agentSize * obj.m_mas.m_order,obj.m_mas.m_dimension);
                y1 = kron(eye(obj.m_mas.m_agentSize),obj.m_mas.m_model.A) * x;
                y2 = kron(obj.m_mas.m_topology.L, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * x;
                y = y1 + y2;
            end
        end

        function RungeKutta_Formation(obj)       % 龙格库塔法求编队
            for i = [1:obj.m_iteral-1]
                waitbar(i/obj.m_iteral,obj.m_waitbar,"等待中...");
                k_1 = f(obj.m_mas.m_x);
                k_2 = f(obj.m_mas.m_x + k_1*obj.m_h/2);
                k_3 = f(obj.m_mas.m_x + k_2*obj.m_h/2);
                k_4 = f(obj.m_mas.m_x + k_3*obj.m_h/2);
                obj.m_mas.m_x = obj.m_mas.m_x + obj.m_h*(k_1 + 2*k_2 + 2*k_3 + k_4)/6;              
                for j = [1:obj.m_mas.m_dimension]
                    obj.m_X(:,i+1,j) = obj.m_mas.m_x(:,j);    % 记录进大矩阵
                end
            end
            delete(obj.m_waitbar);
            function y = f(x)
                y = zeros(obj.m_mas.m_agentSize * obj.m_mas.m_order,obj.m_mas.m_dimension);
                y1 = kron(eye(obj.m_mas.m_agentSize),obj.m_mas.m_model.A) * x;
                y2 = kron(obj.m_mas.m_topology.L, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * (x + obj.m_mas.m_xformation);
                y = y1 + y2;
            end
        end        

        function RungeKutta_Containment_Formation(obj)      % 龙格库塔法求包含编队
            for i = [1:obj.m_iteral-1]
                waitbar(i/obj.m_iteral,obj.m_waitbar,"等待中...");
                k_1 = f(obj.m_mas.m_x);
                k_2 = f(obj.m_mas.m_x + k_1*obj.m_h/2);
                k_3 = f(obj.m_mas.m_x + k_2*obj.m_h/2);
                k_4 = f(obj.m_mas.m_x + k_3*obj.m_h/2);
                obj.m_mas.m_x = obj.m_mas.m_x + obj.m_h*(k_1 + 2*k_2 + 2*k_3 + k_4)/6;              
                for j = [1:obj.m_mas.m_dimension]
                    obj.m_X(:,i+1,j) = obj.m_mas.m_x(:,j);    % 记录进大矩阵
                end
            end
            delete(obj.m_waitbar);
            function y = f(x)
                y = zeros(obj.m_mas.m_agentSize * obj.m_mas.m_order,obj.m_mas.m_dimension);
                x_follower = x(1:obj.m_mas.m_order*obj.m_mas.m_Followers,:); 
                x_leader = x(obj.m_mas.m_order*obj.m_mas.m_Followers+1:end,:);
                y1 = kron(eye(obj.m_mas.m_agentSize),obj.m_mas.m_model.A) * x;  % 自由演化
                y2 = kron(obj.m_mas.m_topology.LFF, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * x_follower + kron(obj.m_mas.m_topology.LFR, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * x_leader;       % 包含控制作用
                y3 = kron(obj.m_mas.m_topology.LRR, obj.m_mas.m_model.B*obj.m_mas.m_GainK) * (x_leader + obj.m_mas.m_xformation);  % 编队控制作用
                y = y1 + [y2;y3];
            end
        end

    end
end