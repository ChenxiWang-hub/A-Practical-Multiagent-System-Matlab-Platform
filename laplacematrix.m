function [L, D] = laplacematrix(matrix)
            % [L, D] = laplacematrix(matrix)
            % 功能:计算MAS的Laplace矩阵。
            % 参数：
            %       matrix:邻接矩阵。
            %       L: 邻接矩阵对应的Laplace矩阵。
            %       D: 邻接矩阵对应的入度矩阵。
    [m, n] = size(matrix);
    if m ~= n
        disp("矩阵不是方阵！")
        return
    else
        D = diag(sum(matrix, 2));
        L = D - matrix;
    end
end