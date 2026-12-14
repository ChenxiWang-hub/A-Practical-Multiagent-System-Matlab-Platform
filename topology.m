function topology(A,num_follower,num_leader)
            % topology(A,num_follower,num_leader)
            % 功能:绘制MAS的拓扑图。
            % 参数：
            %       A:邻接矩阵
            %       num_follower:跟随者数量
            %       num_leader:领导者数量
    r_block = 0.2;  % 智能体半径
    
    r_leader = 1;   % 领导者分布半径
    r_follwer = 150;  % 跟随者分布半径
    
    position_leader = r_leader*[cos(deg2rad([0:360/num_leader:360-360/num_leader]));sin(deg2rad([0:360/num_leader:360-360/num_leader]))]    % 领导者位置
    position_follower = r_follwer*[cos(0.1+deg2rad([0:360/num_follower:360-360/num_follower]));sin(0.2+deg2rad([0:360/num_follower:360-360/num_follower]))]  % 跟随者位置
    
    gcf = figure(1)
    gca = newplot;
    axis equal;box off;grid off;axis off;
    for i = [1:num_leader]
        rectangle('Position',[position_leader(1,i:i)-r_block,position_leader(2,i:i)-r_block,2*r_block,2*r_block],'Curvature',[1,1],'EdgeColor','r','FaceColor','r')
        text(position_leader(1,i:i)+r_block,position_leader(2,i:i)+r_block,['Leader ',num2str(i)]);
    end
    hold on;
    for i = [1:num_follower]
        rectangle('Position',[position_follower(1,i:i)-r_block,position_follower(2,i:i)-r_block,2*r_block,2*r_block],'Curvature',[1,1],'EdgeColor','g','FaceColor','g')
        text(position_follower(1,i:i)+r_block,position_follower(2,i:i)+r_block,['Follower ',num2str(i)]);
    end
    
    position = [position_follower,position_leader];
    
    for i = [1:num_leader+num_follower]
        for j = [1:num_leader+num_follower]
            A(i,j)
            if(A(i,j) == 1)
                if(j<=num_follower & j<=num_follower)
                    arrow(gca,[position(1,j:j),position(1,i:i)],[position(2,j:j),position(2,i:i)],'blue','--')  
                else
                    arrow(gca,[position(1,j:j),position(1,i:i)],[position(2,j:j),position(2,i:i)],'magenta')
                end
            end
        end
    end
    
        function arrow(obj,x,y,color,linestyle)
            % 获取 Axes 位置
            axis_pos = get(obj,'Position');
            axis_x = axis_pos(1);
            axis_y = axis_pos(2);
            axis_w = axis_pos(3);
            axis_h = axis_pos(4);
            % 获取 Axes 范围
            limX = get(obj,'xlim')
            limY = get(obj,'ylim')
            minX = limX(1);
            maxX = limX(2);
            minY = limY(1);
            maxY = limY(2); 
            % 坐标转换
            xnew = axis_x + (x-minX)/(maxX-minX) * axis_w
            ynew = axis_y + (y-minY)/(maxY-minY) * axis_h
                    % 画箭头
            if nargin == 5
                annotation('arrow',xnew,ynew,'color',color,'LineStyle',linestyle);
            elseif nargin == 4
                annotation('arrow',xnew,ynew,'color',color);    
            end
        end
    hold off
end