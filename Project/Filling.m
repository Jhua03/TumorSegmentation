function OutputMask = Filling(InputMask, centerx, centery)
%Filling - Recursive flood fill from (centerx, centery)
% Input:
%   InputMask - Binary mask to fill (0 = unfilled, 1 = filled)
%   centerx, centery - Starting point (row, column)
% Output:
%   OutputMask - Updated binary mask with filled region

    [rows, cols] = size(InputMask);
    
    % Base case: out of bounds or already filled
    if centerx < 1 || centerx > rows || centery < 1 || centery > cols
        OutputMask = InputMask;
        return;
    end
    
    if InputMask(centerx, centery) ~= 1
        % Fill current pixel
        InputMask(centerx, centery) = 1;
        
        % Recursive calls in 4 directions
        InputMask = Filling(InputMask, centerx + 1, centery);
        InputMask = Filling(InputMask, centerx - 1, centery);
        InputMask = Filling(InputMask, centerx, centery + 1);
        InputMask = Filling(InputMask, centerx, centery - 1);
    end

    % Output the updated mask
    OutputMask = InputMask;
end
