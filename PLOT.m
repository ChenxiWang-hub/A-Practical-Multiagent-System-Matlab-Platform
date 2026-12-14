classdef PLOT<handle
    % PLOT类,用于对MAS仿真结果绘图。
    %   创建方法：
    %        MAS(Arg1,Arg2)                       
    %           Arg1:MAS对象       
    %           Arg2:SIMULATE对象 
    %   属性：
    %        1. m_mas           MAS对象
    %        2. m_sim           SIMULATE对象
    %        3. m_Figurenum     建立的图窗个数    
    %   方法：
    %        1. Plot1D_singley_t         绘制单维y-t曲线。
    %        2. Plot1D_multiply_t        绘制多阶次、多维度y-t曲线
    %        3. Plot2D_Trajactory        关于系统变量x的2维运动轨迹(每一维为一个子图)
    %        4. Plot3D_Trajactory        关于系统变量x的3维运动轨迹(每一维为一个子图)
    %        5. Plot3D_xy_t              绘制关于系统变量x的2维轨迹-时间变化图(每一维为一个子图)
    %        6. topology                 绘制MAS拓扑图
    %        7. frame                    绘制凸包(顶点轮廓)
    properties
        m_mas;            % MAS对象
        m_sim;            % SIMULATE对象
        m_Figurenum;      % 建立的图窗个数。
    end

    methods
%% 此节为初始化方法       
        function obj = PLOT(mas,sim)        % 构造函数
            obj.m_mas = mas;    % 多智能体系统对象
            obj.m_sim = sim;    % 仿真对象
            obj.m_Figurenum = 1; % 图计数变量
        end
%% 此节为操作方法
function [handle_line,handle_axis] = Plot1D_singley_t(obj,x,varargin)      % 单维度变量随时间变化 
            % [handle_line,handle_axis] = Plot1D_singley_t(obj,x,varargin)
            % 功能:绘制单维y-t曲线。
            % 参数：
            %       x:要绘制的系统变量。
            %       varargin:分别为x轴、y轴、图标题、图例的文字注释。
            %       handle_line:线条句柄
            %       handle_axis:坐标系句柄
            n = length(varargin);
            gcf = figure(obj.m_Figurenum);
            obj.m_Figurenum = obj.m_Figurenum + 1;
            handle_line = plot(obj.m_sim.m_t(1:end-1),x,'r','LineWidth',2);  % 单图
            handle_axis = gca;
            grid on;
            box on;
            switch n
                case 1
                    xlabel(varargin{1});
                case 2
                    xlabel(varargin{1});
                    ylabel(varargin{2});
                case 3
                    xlabel(varargin{1});
                    ylabel(varargin{2});
                    title(varargin{3});
                case 4
                    xlabel(varargin{1});
                    ylabel(varargin{2});
                    title(varargin{3});
                    legend(handle_line,varargin{4})
                otherwise
                    error("输入参数太多！");
            end
        end
        
        function [handle_line,handle_axis] = Plot1D_multiply_t(obj,x)     % 多维度变量随时间变化 
            % [handle_line,handle_axis] = Plot1D_multiply_t(obj,x)
            % 功能:绘制多阶次、多维度y-t曲线。
            % 参数：
            %       x:要绘制的系统变量。
            %       handle_line:线条句柄
            %       handle_axis:坐标系句柄
            line_num = size(x,1)/obj.m_mas.m_order;   % 一张图中的曲线个数
            for order = [1:obj.m_mas.m_order]     % 不同阶次在不同的图中
                gcf(obj.m_Figurenum) = figure(obj.m_Figurenum)
                obj.m_Figurenum = obj.m_Figurenum + 1;
                for fig_num = [1:size(x,3)]     % 同阶不同维度在一张图中
                    subplot(1,size(x,3),fig_num);
                    handle_axis(order,fig_num) = gca;
                    for i = [1:line_num]        % 同一个子图中的不同线
                        handle_line(fig_num,i,order) = plot(obj.m_sim.m_t(1:end-1),x(obj.m_mas.m_order*(i-1)+order,1:end,fig_num),'linewidth',2);
                        hold on;
                    end
                    grid on;
                    box on;
                    hold off;
                    xlabel("t");
                    ylabel(["阶次:",num2str(order),"维数",num2str(fig_num)]);
                    title("x随t变化图");
                end
            end
        end

        function [handle_line,handle_dot1,handle_dot2,handle_axis] = Plot2D_Trajactory(obj,x,varargin)      % 双维度变量轨迹
            % [handle_line,handle_dot1,handle_dot2,handle_axis] = Plot2D_Trajactory(obj,x,varargin)
            % 功能:绘制关于系统变量x的2维运动轨迹(每一维为一个子图)。
            % 参数：
            %       x:要绘制的系统变量。
            %       varargin:该参数可以省略，为绘图时的分割点，最多有三个。
            %       handle_line:线条句柄
            %       handle_axis:坐标系句柄
            %       handle_dot1:初始位置句柄
            %       handle_dot2:终止位置句柄
            temp_rank = obj.m_mas.m_rank;
            if (length(varargin)>0 && length(varargin)<=3)
                temp_rank = "others";
            elseif (length(varargin)>3)
                error("输入的参数太多！");
            end
            line_num = size(x,1)/obj.m_mas.m_order;   % 一张图中的曲线个数
            gcf = figure(obj.m_Figurenum)
            obj.m_Figurenum = obj.m_Figurenum + 1;
            for order =[1:obj.m_mas.m_order]    % 每一阶
                subplot(1,obj.m_mas.m_order,order)
                handle_axis(order) = gca;
                for i = [1:line_num]
                    handle_line(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1:end,1),x(obj.m_mas.m_order*(i-1)+order,1:end,2),'linewidth',2)
                    hold on;
                end

                switch temp_rank  % 绘制初始位置
                    case  "followers and leaders"
                        for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                            if (i <= obj.m_mas.m_Followers)                                
                                handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                            else
                                handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                            end
                        end
                    case  "followers"
                        for i = [1:line_num]    % 绘制初始位置(全是跟随者)
                            handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                        end
                    case  "others"
                        switch length(varargin)
                            case 1
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                                    else
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                                    end
                                end
                            case 2
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                                    else
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'bv','markerfacecolor','b','MarkerSize',10)
                                    end
                                end
                            case 3
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                                    elseif (i > varargin{2} && i <= varargin{3})
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'bv','markerfacecolor','b','MarkerSize',10)
                                    else
                                        handle_dot1(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'kv','markerfacecolor','k','MarkerSize',10)
                                    end
                                end                                
                        end
                end

                switch temp_rank  % 绘制终止位置
                    case  "followers and leaders"
                        for i = [1:line_num]    % 绘制终止位置(领导者、跟随者)
                            if (i <= obj.m_mas.m_Followers)
                                handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'gs','markerfacecolor','g','MarkerSize',10)
                            else
                                handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                            end
                        end
                    case  "followers"
                        for i = [1:line_num]    % 绘制终止位置(全是跟随者)
                            handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                        end
                    case  "others"
                        switch length(varargin)
                            case 1
                                for i = [1:line_num]    % 绘制终止位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'gs','markerfacecolor','g','MarkerSize',10)
                                    else
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                                    end
                                end
                            case 2
                                for i = [1:line_num]    % 绘制终止位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'gs','markerfacecolor','g','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                                    else
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'ms','markerfacecolor','m','MarkerSize',10)
                                    end
                                end
                            case 3
                                for i = [1:line_num]    % 绘制终止位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'gs','markerfacecolor','g','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                                    elseif (i > varargin{2} && i <= varargin{3})
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'ms','markerfacecolor','m','MarkerSize',10)
                                    else
                                        handle_dot2(order,i) = plot(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'ks','markerfacecolor','k','MarkerSize',10)
                                    end
                                end                                
                        end                    
                end

                xlabel(["阶次:",num2str(order),"维数",1]);
                ylabel(["阶次:",num2str(order),"维数",2]);
                title("x-y轨迹图");
                grid on;
                box on;
                hold off;
            end
        end

        function [handle_line,handle_dot1,handle_dot2,handle_axis] = Plot3D_Trajactory(obj,x)      % 三维度变量轨迹
            % [handle_line,handle_dot1,handle_dot2,handle_axis] = Plot3D_Trajactory(obj,x)
            % 功能:绘制关于系统变量x的3维运动轨迹(每一维为一个子图)。
            % 参数：
            %       x:要绘制的系统变量。
            %       handle_line:线条句柄
            %       handle_axis:坐标系句柄
            %       handle_dot1:初始位置句柄
            %       handle_dot2:终止位置句柄
            line_num = size(x,1)/obj.m_mas.m_order;   % 一张图中的曲线个数
            gcf = figure(obj.m_Figurenum);
            obj.m_Figurenum = obj.m_Figurenum + 1;
            for order =[1:obj.m_mas.m_order]    % 每一阶
                subplot(1,obj.m_mas.m_order,order)
                handle_axis(order) = gca;
                for i = [1:line_num]
                    handle_line(order,i) = plot3(x(obj.m_mas.m_order*(i-1)+order,1:end,1),x(obj.m_mas.m_order*(i-1)+order,1:end,2),x(obj.m_mas.m_order*(i-1)+order,1:end,3),'linewidth',2)
                    hold on;
                end

                switch obj.m_mas.m_rank  % 绘制初始位置
                    case  "followers and leaders"
                        for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                            if (i <= obj.m_mas.m_Followers)                                
                               handle_dot1(order,i) = plot3(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),x(obj.m_mas.m_order*(i-1)+order,1,3),'bv','markerfacecolor','b','MarkerSize',10)
                            else
                               handle_dot1(order,i) = plot3(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),x(obj.m_mas.m_order*(i-1)+order,1,3),'mv','markerfacecolor','m','MarkerSize',10)
                            end
                        end
                    case  "followers"
                        for i = [1:line_num]    % 绘制初始位置(全是跟随者)
                            handle_dot1(order,i) = plot3(x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),x(obj.m_mas.m_order*(i-1)+order,1,3),'mv','markerfacecolor','m','MarkerSize',10)
                        end
                end

                switch obj.m_mas.m_rank  % 绘制终止位置
                    case  "followers and leaders"
                        for i = [1:line_num]    % 绘制终止位置(领导者、跟随者)
                            if (i <= obj.m_mas.m_Followers)
                                handle_dot2(order,i) = plot3(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),x(obj.m_mas.m_order*(i-1)+order,end,3),'gs','markerfacecolor','g','MarkerSize',10)
                            else
                                handle_dot2(order,i) = plot3(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),x(obj.m_mas.m_order*(i-1)+order,end,3),'rs','markerfacecolor','r','MarkerSize',10)
                            end
                        end
                    case  "followers"
                        for i = [1:line_num]    % 绘制终止位置(全是跟随者)
                            handle_dot2(order,i) = plot3(x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),x(obj.m_mas.m_order*(i-1)+order,end,3),'gs','markerfacecolor','g','MarkerSize',10)
                        end
                end

                xlabel(["阶次:",num2str(order),"维数",1]);
                ylabel(["阶次:",num2str(order),"维数",2]);
                zlabel(["阶次:",num2str(order),"维数",3]);
                title("x-y-z轨迹图");
                grid on;
                box on;
                hold off;
            end
        end

        function [handle_line,handle_dot1,handle_dot2,handle_axis] = Plot3D_xy_t(obj,x,varargin)         % 双维度变量随时间变化
            % [handle_line,handle_dot1,handle_dot2,handle_axis] = Plot3D_xy_t(obj,x,varargin)
            % 功能:绘制关于系统变量x的2维轨迹-时间变化图(每一维为一个子图)。
            % 参数：
            %       x:要绘制的系统变量。
            %       varargin:该参数可以省略，为绘图时的分割点，最多有三个。
            %       handle_line:线条句柄
            %       handle_axis:坐标系句柄
            %       handle_dot1:初始位置句柄
            %       handle_dot2:终止位置句柄        
            temp_rank = obj.m_mas.m_rank;
            if (length(varargin)>0 && length(varargin)<=3)
                temp_rank = "others";
            elseif (length(varargin)>3)
                error("输入的参数太多！");
            end
            line_num = size(x,1)/obj.m_mas.m_order;   % 一张图中的曲线个数
            line_num = size(x,1)/obj.m_mas.m_order;   % 一张图中的曲线个数
            gcf = figure(obj.m_Figurenum)
            obj.m_Figurenum = obj.m_Figurenum + 1;
            for order =[1:obj.m_mas.m_order]    % 每一阶
                subplot(1,obj.m_mas.m_order,order)
                handle_axis(order) = gca;
                for i = [1:line_num]
                    handle_line(order,i) = plot3(obj.m_sim.m_t(1:end-1),x(obj.m_mas.m_order*(i-1)+order,1:end,1),x(obj.m_mas.m_order*(i-1)+order,1:end,2),'linewidth',2)
                    hold on;
                end  

                switch temp_rank  % 绘制初始位置
                    case  "followers and leaders"
                        for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                            if (i <= obj.m_mas.m_Followers)
                                handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                            else
                                handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                            end
                        end
                    case  "followers"
                        for i = [1:line_num]    % 绘制初始位置(全是跟随者)
                            handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                        end
                    case "others"
                        switch length(varargin)
                            case 1
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                                    else
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                                    end
                                end
                            case 2
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                                    else
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'bv','markerfacecolor','b','MarkerSize',10)
                                    end
                                end
                            case 3
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'rv','markerfacecolor','r','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'mv','markerfacecolor','m','MarkerSize',10)
                                    elseif (i > varargin{2} && i <= varargin{3})
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'bv','markerfacecolor','b','MarkerSize',10)
                                    else
                                        handle_dot1(order,i) = plot3(obj.m_sim.m_t(1),x(obj.m_mas.m_order*(i-1)+order,1,1),x(obj.m_mas.m_order*(i-1)+order,1,2),'kv','markerfacecolor','k','MarkerSize',10)
                                    end
                                end                                
                        end
                end

                switch temp_rank  % 绘制终止位置
                    case  "followers and leaders"
                        for i = [1:line_num]    % 绘制终止位置(领导者、跟随者)
                            if (i <= obj.m_mas.m_Followers)
                                handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'gs','markerfacecolor','g','MarkerSize',10)
                            else
                                handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                            end
                        end
                    case  "followers"
                        for i = [1:line_num]    % 绘制终止位置(全是跟随者)
                            handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                        end
                    case "others"
                        switch length(varargin)
                            case 1
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'rs','markerfacecolor','r','MarkerSize',10)
                                    else
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'ms','markerfacecolor','m','MarkerSize',10)
                                    end
                                end
                            case 2
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'rs','markerfacecolor','r','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'ms','markerfacecolor','m','MarkerSize',10)
                                    else
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                                    end
                                end
                            case 3
                                for i = [1:line_num]    % 绘制初始位置(领导者、跟随者)
                                    if (i <= varargin{1})                                
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'rs','markerfacecolor','r','MarkerSize',10)
                                    elseif (i > varargin{1} && i <= varargin{2})
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'ms','markerfacecolor','m','MarkerSize',10)
                                    elseif (i > varargin{2} && i <= varargin{3})
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'bs','markerfacecolor','b','MarkerSize',10)
                                    else
                                        handle_dot2(order,i) = plot3(obj.m_sim.m_t(end-1),x(obj.m_mas.m_order*(i-1)+order,end,1),x(obj.m_mas.m_order*(i-1)+order,end,2),'ks','markerfacecolor','k','MarkerSize',10)
                                    end
                                end                                
                        end
                end
               
                xlabel("t");
                ylabel(["阶次:",num2str(order),"维数",1]);
                zlabel(["阶次:",num2str(order),"维数",2]);
                title("x-y随t变化图");
                grid on;
                box on;
                hold off;
            end
        end

        function topology(obj)              % 绘制MAS拓扑图
            % topology(obj)
            % 功能:绘制MAS拓扑图。
            A = obj.m_mas.m_topology.A;
            if (obj.m_mas.m_rank == "followers")
                num_follower = obj.m_mas.m_agentSize;
                num_leader = 0;
            else
                num_follower = obj.m_mas.m_Followers;
                num_leader = obj.m_mas.m_Leaders;
            end
            r_block = 0.2;  % 智能体半径
            
            r_leader = 4;   % 领导者分布半径
            r_follwer = 8;  % 跟随者分布半径
            
            position_leader = r_leader*[cos(deg2rad([0:360/num_leader:360-360/num_leader]));sin(deg2rad([0:360/num_leader:360-360/num_leader]))];    % 领导者位置
            position_follower = r_follwer*[cos(0.1+deg2rad([0:360/num_follower:360-360/num_follower]));sin(0.2+deg2rad([0:360/num_follower:360-360/num_follower]))];  % 跟随者位置
            
            gcf = figure(obj.m_Figurenum);
            obj.m_Figurenum = obj.m_Figurenum + 1;
            gca = newplot;
            axis equal;box off;grid off;axis off;
            for i = [1:num_leader]
                rectangle('Position',[position_leader(1,i:i)-r_block,position_leader(2,i:i)-r_block,2*r_block,2*r_block],'Curvature',[1,1],'EdgeColor','r','FaceColor','r');
                text(position_leader(1,i:i)+r_block,position_leader(2,i:i)+r_block,['Leader ',num2str(i)]);
            end
            hold on;
            for i = [1:num_follower]
                rectangle('Position',[position_follower(1,i:i)-r_block,position_follower(2,i:i)-r_block,2*r_block,2*r_block],'Curvature',[1,1],'EdgeColor','g','FaceColor','g');
                text(position_follower(1,i:i)+r_block,position_follower(2,i:i)+r_block,['Follower ',num2str(i)]);
            end
            
            position = [position_follower,position_leader];
            
            for i = [1:num_leader+num_follower]
                for j = [1:num_leader+num_follower]
                    if(A(i,j) == 1)
                        if(j<=num_follower & j<=num_follower)
                            arrow(gca,[position(1,j:j),position(1,i:i)],[position(2,j:j),position(2,i:i)],'blue','--');  
                        else
                            arrow(gca,[position(1,j:j),position(1,i:i)],[position(2,j:j),position(2,i:i)],'magenta');
                        end
                    end
                end
            end
            title("Topology of the System");

                function arrow(obj,x,y,color,linestyle)
                    % 获取 Axes 位置
                    axis_pos = get(obj,'Position');
                    axis_x = axis_pos(1);
                    axis_y = axis_pos(2);
                    axis_w = axis_pos(3);
                    axis_h = axis_pos(4);
                    % 获取 Axes 范围
                    limX = get(obj,'xlim');
                    limY = get(obj,'ylim');
                    minX = limX(1);
                    maxX = limX(2);
                    minY = limY(1);
                    maxY = limY(2); 
                    % 坐标转换
                    xnew = axis_x + (x-minX)/(maxX-minX) * axis_w;
                    ynew = axis_y + (y-minY)/(maxY-minY) * axis_h;
                            % 画箭头
                    if nargin == 5
                        annotation('arrow',xnew,ynew,'color',color,'LineStyle',linestyle,'LineWidth',1.2);
                    elseif nargin == 4
                        annotation('arrow',xnew,ynew,'color',color,'LineWidth',2.4);    
                    end
                end
        end

        function series = frame(obj,Axis_handle,dimension,varargin)
            % series = frame(obj,Axis_handle,dimension,varargin)用于绘制简单的凸包(本轮廓绘制算法还未开发完整)。
            % 输入参数：Axis_handle:目标坐标轴的句柄；dimension：坐标系的维度；varargin为节点坐标
            % 输出参数：series为线段的顶点序列
            % 数据预处理
            if isempty(varargin)
                temp = [obj.m_sim.m_X(obj.m_mas.m_order*obj.m_mas.m_Followers+1:2:end,end,1),obj.m_sim.m_X(obj.m_mas.m_order*obj.m_mas.m_Followers+1:2:end,end,2)];
                for i = 1:obj.m_mas.m_Leaders
                    varargin{i} = [temp(i,:)];
                end
            end
            varargin = [varargin,varargin{1}];
            l = length(varargin);
            dot = zeros(2,l);
            for i = 1:l
                temp = varargin{i};
                if size(temp,1) > 2 || size(temp,2) > 2
                    error("维数不对！frame函数只能处理2维数据！");
                end
                if size(temp,2) > 1
                    dot(:,i) = temp';
                else
                    dot(:,i) = temp;
                end
            end
            clear temp;
            % 节点编号
            for i = 1:l
                vertex(i).xy = dot(:,i);    % 节点坐标(vertex(...).xy)
                vertex(i).NO = i;           % 节点编号(vertex(...).NO)
                vertex(i).edge = 0;         % 以节点为端点的边的个数
            end
            vertex_notconnect = 1:l;        % 未连节点
            vertex_connected = [];          % 已连节点
            vertex_current = 1;             % 当前节点
            connectBase = {};               % 连线库

            % 逻辑过程
            % 开始连线
            connectBase = [connectBase,[vertex_notconnect(1),vertex_notconnect(2)]];
            vertex_connected = [vertex_connected,vertex_notconnect(1)];
            vertex_notconnect = vertex_notconnect(~ismember(vertex_notconnect,vertex_notconnect(1)));
            vertex_current = vertex_notconnect(1);
            while length(vertex_notconnect) ~= 1
                [Iscross, CrossSegment] = iscrossAll([vertex_current, vertex_notconnect(2)]);
                % 判断是否相交
                if Iscross == 0     % 无相交
                    connectBase = [connectBase,[vertex_notconnect(1),vertex_notconnect(2)]];
                    vertex_connected = sort([vertex_connected,vertex_current]);
                    vertex_notconnect = sort(vertex_notconnect(~ismember(vertex_notconnect,vertex_current)));   % sort只是排了一下序号
                    vertex_current = vertex_notconnect(1);
                else                % 有相交
                    connectBase = deleteElement(connectBase,CrossSegment);              % 在库中删掉该线段
                    connectBase = [connectBase,[min(CrossSegment),vertex_current]];     % 连接新的线段
                    vertex_connected = sort([vertex_connected,vertex_current]);         % 更新节点参数
                    vertex_notconnect = vertex_notconnect(~ismember(vertex_notconnect,vertex_current));
                    vertex_notconnect = [max(CrossSegment),vertex_notconnect];
                    vertex_current = vertex_notconnect(1);
                end
                % 连线，并判断是否相交
            end
            connectBase{end}(2) = 1;

            % 绘图
            hold(Axis_handle,'on');
            num = length(connectBase);
            switch dimension
                case 2
                    plot(Axis_handle,dot(1,:),dot(2,:),'bs','MarkerSize',10,'marker','s','markerfacecolor','b');   % 顶点
                    for i = 1:num                                                % 轮廓
                        plotDot = connectBase{i};
                        line(Axis_handle,[vertex(plotDot(1)).xy(1),vertex(plotDot(2)).xy(1)],[vertex(plotDot(1)).xy(2),vertex(plotDot(2)).xy(2)],'LineStyle','--','LineWidth',2,'Color','b');
                    end
                case 3
                    plot3(Axis_handle,obj.m_sim.m_h*obj.m_sim.m_iteral*ones(1,size(dot(1,:),2)),dot(1,:),dot(2,:),'bs','MarkerSize',10,'marker','s','markerfacecolor','b');   % 顶点
                    for i = 1:num                                                % 轮廓
                        plotDot = connectBase{i};
                        line(Axis_handle,obj.m_sim.m_h*obj.m_sim.m_iteral*ones(1,2),[vertex(plotDot(1)).xy(1),vertex(plotDot(2)).xy(1)],[vertex(plotDot(1)).xy(2),vertex(plotDot(2)).xy(2)],'LineStyle','--','LineWidth',2,'Color','b');
                    end
            end
            hold(Axis_handle,'off');
            
            % 参数返回
            series = connectBase;

            % 逻辑函数
            function connectBase = deleteElement(connectBase,deletedata)
                % 删掉连线库中的某条线段
                deletedata1 = deletedata;
                deletedata2 = [deletedata(2),deletedata(1)];
                for o = 1:length(connectBase)
                    if isequal(connectBase{o},deletedata1) || isequal(connectBase{o},deletedata1') || isequal(connectBase{o},deletedata2) || isequal(connectBase{o},deletedata2')
                        connectBase(o) = [];
                        return
                    end
                end
            end

            function dist = user_distance(a1,a2,dot)
                % 返回点dot到直线a1-a2的距离
                x1 = a1(1);
                x2 = a2(1);
                y1 = a1(2);
                y2 = a2(2);
                k = (y2 - y1)/(x2 - x1 + eps);
                b = -k*x1 + y1;
                dist = abs(k*dot(1)-dot(2)+b)/sqrt(k^2+1);
            end

            function  [ISCROSS, crossSegment] = iscrossAll(currentSegment)
                % 判断当前线段是否与已绘制的线段有交点。如果有，则iscross=1,且返回相交的线段端点序号；
                % 如果无，则iscross=0,crossSegment为空
                crossSegment = [];
                dist = [];
                crossNum = 0;
                for o = 1:length(connectBase)
                    tempSegment = connectBase{o};
                    a1 = vertex(currentSegment(1)).xy;
                    a2 = vertex(currentSegment(2)).xy;
                    b1 = vertex(tempSegment(1)).xy;
                    b2 = vertex(tempSegment(2)).xy;
                    if iscross(a1,a2,b1,b2)     % 相交事件处理
                        crossNum = crossNum + 1;
                        dist(crossNum).dist = user_distance(b1,b2,a1);
                        dist(crossNum).segment = tempSegment;
                    end
                end
                % 判断后处理
                if crossNum == 0
                    ISCROSS = 0;
                else
                    ISCROSS = 1;
                    % 判断最先相交的线段
                    ttemp = [];
                    for o = 1:crossNum
                        ttemp = [ttemp,dist(o).dist];
                    end
                    [minValue, position] = min(ttemp);
                    crossSegment = dist(position).segment;
                    clear ttemp minValue position;
                end
            end

            function CROSS = iscross(a1,a2,b1,b2)
                % 判断线段ab和线段cd是否相交，如果相交，返回1，否则返回0
                % 注意：每个点的坐标必须是列向量！如果ab的一个顶点在cd线段之上，则算相交；如果ab的一个顶点与cd的一个顶点重合，则不算相交
                % 预处理
                temp1 = [a1,a2,b1,b2];
                for j = [1:3]
                    for k = [j+1:4]
                        if isequal(temp1(:,j),temp1(:,k))
                            CROSS = 0;
                            if (isequal(a1,b1) && isequal(a2,b2)) || (isequal(a1,b2) && isequal(a2,b1)) % 判断是否线段相同
                                error("两条线段相同！")
                            end
                            if isequal(a1,a2) || isequal(b1,b2)
                                error("请检查输入的线段的坐标，出现单个点！")
                            end
                            return
                        end
                    end
                end
                clear temp1;

                % 基准1
                x1 = a1(1);
                x2 = a2(1);
                y1 = a1(2);
                y2 = a2(2);
                k = (y2 - y1)/(x2 - x1 + eps);
                b = -k*x1 + y1;
                judge1 = sign(-k*b1(1) + b1(2) - b);
                judge2 = sign(-k*b2(1) + b2(2) - b);

                clear x1 x2 y1 y2 k b;
                % 基准2
                x1 = b1(1);
                x2 = b2(1);
                y1 = b1(2);
                y2 = b2(2);
                k = (y2 - y1)/(x2 - x1 + eps);
                b = -k*x1 + y1;
                judge3 = sign(-k*a1(1) + a1(2) - b);
                judge4 = sign(-k*a2(1) + a2(2) - b);

                % 判断相交性
                if judge1 * judge2 == 1 || judge3 * judge4 == 1
                    CROSS = 0;
                else
                    CROSS = 1;
                end
            end

        end
    end
end