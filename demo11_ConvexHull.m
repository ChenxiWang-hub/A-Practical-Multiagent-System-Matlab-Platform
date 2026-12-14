clear all
close all
clc
% frame([1,1],[1,2]',[2,1],[2,2]',[1.7,0],[1.3,0]);
% frame([83,46],[103,66]',[63,66],[93,86]',[73,86]);
% frame([1,1],[2,2],[2,1],[1,2]);
frame([123,46],[103,66]',[63,66],[10,86]',[73,86],[30,50],[100,20],[60,60]);


function series = frame(varargin)
    %% 数据预处理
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
    %% 逻辑过程
    % 开始连线
    connectBase = [connectBase,[vertex_notconnect(1),vertex_notconnect(2)]]
    vertex_connected = [vertex_connected,vertex_notconnect(1)];
    vertex_notconnect = vertex_notconnect(~ismember(vertex_notconnect,vertex_notconnect(1)));
    vertex_current = vertex_notconnect(1);
    while length(vertex_notconnect) ~= 1
        [Iscross, CrossSegment] = iscrossAll([vertex_current, vertex_notconnect(2)]);
%         connectBase
%         vertex_current
%         vertex_notconnect
%         vertex_connected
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
    %% 绘图
    plot(dot(1,:),dot(2,:),'rs','MarkerFaceColor','r','markersize',10);   % 顶点
    num = length(connectBase);
    for i = 1:num
        plotDot = connectBase{i};
        line([vertex(plotDot(1)).xy(1),vertex(plotDot(2)).xy(1)],[vertex(plotDot(1)).xy(2),vertex(plotDot(2)).xy(2)],'LineStyle','--','LineWidth',2,'Color','b');
    end

    % 参数返回
    series = connectBase;
    %% 逻辑函数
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