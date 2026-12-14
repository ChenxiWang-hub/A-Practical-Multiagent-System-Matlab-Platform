function [num, sequence, value, lambdar, gammar] = Event_DETM(varargin)
% Event_DETM_Template(varargin)动态事件触发函数模板。
% 输入:当前状态，时间戳信息、若清空请只输入"clear"
% 返回：触发次数、触发时刻序列、触发值序列、lambda变化序列、gamma变化序列
% trig_num:触发次数 trig_sequence:触发时刻序列 trig_value:触发值系列 xm:上一次触发的值
% !!!特别注意：程序中第一次使用该函数请复制该语句Event_DETM("clear");用以清除静态变量
    persistent trig_num trig_sequence trig_value xm lambda gamma t_last i lambda_record gamma_record;
    switch length(varargin)
        case 1
            if(varargin{1} == "clear")
                trig_num = 0;
                trig_sequence = [];
                trig_value = [];
                xm = [];
                lambda = [];
                t_last = 0;
                i = 1;
                lambda_record = [];
                gamma_record = [];
                return
            else
                disp("输入的命令不对，请输入“clear”")
            end
        case 2
            x = varargin{1};
            t = varargin{2};
        otherwise
            error("输入的参数数目不对！")
    end
    if(isempty(i))
        i = 1;
    end
    if (isempty(trig_num))
        trig_num = 0;
    end
    if (isempty(lambda))
        lambda = 0.2;  % lambda的初值，微分方程的初值
    end
    if (isempty(gamma))
        gamma = 0.2;   % gamma的初值，微分方程的初值
    end
    if (isempty(t_last))
        t_last = 0;
    end
    if (isempty(xm))
        xm = x;
    end
    if (length(varargin) > 2)
        error("输入的参数太多！")
    end

    e = xm - x;    % 计算误差

    % 更新阈值参数/辅助变量导数
    derivative = -0.1*lambda - (abs(e) - 0.2*abs(xm));  % 请修改这两行
    lambda = lambda + (t - t_last)*derivative;          % 请修改这两行    
    % 判断是否触发
    t_last = t;
    lambda_record(i) = lambda;
    gamma_record(i) = gamma;
    i = i + 1;
    if (g() > threshold())
        xm = x;
        trig_num = trig_num + 1;
        trig_sequence(trig_num) = t;
        trig_value(trig_num) = x;
    end
    
    % 输出
    num = trig_num; 
    sequence = trig_sequence;
    value = trig_value;
    lambdar = lambda_record;
    gammar = gamma_record;

    % 误差函数
    function result = g()   % 请修改该函数
        result = abs(e);
    end
    % 阈值函数
    function result = threshold()   % 请修改该函数
        result = 0.2 * abs(xm) + 0.5 * lambda;
    end

end