function y = pulse(t,Pwidth,Pinstant,varargin)
% 输入参数：时间序列，脉冲宽度(绝对宽度)，脉冲时刻(绝对时刻),脉冲强度。
% 输出参数：指定的脉冲序列。
    switch length(varargin)
        case 0
            Amplitude = 1;
        case 1
            Amplitude = varargin{1};
        otherwise
            error("输入的参数太多！");
    end
    Num = length(t);
    StepLength = (t(end) - t(1))/(Num - 1);
    y = zeros(1,Num);
    PwidthStep = Pwidth/StepLength;
    PinstantStep = Pinstant/StepLength;
    i = PwidthStep;
    while i > 0
        y(PinstantStep + i) = Amplitude;
        i = i - 1;
    end
end