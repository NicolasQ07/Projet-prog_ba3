% SolveBinairo  solve a Binairo/Binoxxo/BinarySudoku/Takuzu/etc.
%
%   [SOLUTION, SOLVED] = SolveBinairo(PUZZLE) solves a Binairo PUZZLE recursively
%    by 1) checking all constraints and, when not sufficient,
%       2) making a guess [0,1] in the first empty cell and
%           continuing while valid until a solution is found
%           or backtracking to the previous state
%
%   Rules
%     1. each cell is '0' or '1'.
%     2. never 3x '0' nor 3x '1' consecutive (rows or col)
%     3. each row/col contains the same number of '0', '1'
%     4. each row/col are unique
%
%   Input
%     PUZZLE  n x n grid of floats (n MUST be even), NaN defines an empty cell
%
%   Output
%     SOLUTION  grid solved or last partially solved grid
%     SOLVED    true if a full and valid solution is found, false if the grid
%               has no solution or is not a Binairo (not square, odd size,
%               value other than 0, 1 or NaN, completely empty)
%
%   Mya Bennani, later modified by Tetyana Kulakova, v. 18.12.2026
%     07.10.2026, MB, solver and checks
%     23.11.2026, NQ, every row and column checked, also the full ones
%     24.11.2026, NQ, check of the input grid, printGrid, header
%     14.12.2026, TK, loops replaced by vector operations (CheckGridOk added)
%

%% ------------------------------------------------------------------------------------------------------
function [grid, valid] = SolveBinairo(grid)

n = size(grid, 1);

% A Binairo must be square, of even size, and only contain 0, 1 or NaN
% An empty one is refused: it has many solutions and takes forever from 14x14
if n == 0 || size(grid, 2) ~= n || mod(n, 2) ~= 0 || ...
        any(~isnan(grid(:)) & grid(:) ~= 0 & grid(:) ~= 1) || all(isnan(grid(:)))
    valid = false;
    return;
end

% First solve everything possible without guessing
[grid, valid] = DirectValues(grid, n);

% An error was found
if ~valid
    return;
end

% Check every row and column, also the ones that were already full
if ~CheckGridOk(grid, n)
    valid = false;
    return;
end

% No empty cells -> solved
if ~any(isnan(grid(:)))
    valid = true;
    return;
end

% Find the first empty cell
index = find(isnan(grid), 1);
[r,c] = ind2sub(size(grid), index);

% ----- Guess 0 -----
if CheckValidMove(grid, r, c, 0, n)

    newGrid = grid;
    newGrid(r,c) = 0;

    [newGrid, solved] = SolveBinairo(newGrid);

    if solved
        grid = newGrid;
        valid = true;
        return;
    end
end

% ----- Guess 1 -----
if CheckValidMove(grid, r, c, 1, n)

    newGrid = grid;
    newGrid(r,c) = 1;

    [newGrid, solved] = SolveBinairo(newGrid);

    if solved
        grid = newGrid;
        valid = true;
        return;
    end
end

% Neither guess gives a solution
valid = false;

end

%% ------------------------------------------------------------------------------------------------------
function [grid, ok] = DirectValues(grid, n)

ok = true;
changed = true;

% Continue while the grid is changing
while changed

    changed = false;

    % Go through the empty cells only
    for idx = find(isnan(grid)).'

        [r, c] = ind2sub([n n], idx);

        % Try 0 and 1
        zeroOk = CheckValidMove(grid, r, c, 0, n);
        oneOk  = CheckValidMove(grid, r, c, 1, n);

        % Neither 0 nor 1 is possible -> error
        if ~zeroOk && ~oneOk
            ok = false;
            return;

        % Only 0 is possible
        elseif zeroOk && ~oneOk
            grid(r,c) = 0;
            changed = true;

        % Only 1 is possible
        elseif ~zeroOk && oneOk
            grid(r,c) = 1;
            changed = true;
        end
    end
end

end


%% ------------------------------------------------------------------------------------------------------
function ok = CheckValidMove(grid, r, c, v, n)

    % Put the value v in the chosen cell
    grid(r,c) = v;

    % Check the row
    rowOk = CheckVectorOk(grid(r,:), n);

    % Check the column
    colOk = CheckVectorOk(grid(:,c), n);

    % Check that full rows and columns are unique
    uniqueOk = CheckVectorUniqueOk(grid, r, c, n);

    % The move is valid only if all conditions are valid
    ok = rowOk && colOk && uniqueOk;

end


%% ------------------------------------------------------------------------------------------------------
function ok = CheckVectorOk(vector, n)
ok = true;

    % Too many 0 or 1
    if sum(vector == 0) > n/2 || sum(vector == 1) > n/2
        ok = false;
        return;
    end

    % Three identical consecutive values
    if any((vector(1:end-2) == vector(2:end-1)) & ...
           (vector(2:end-1) == vector(3:end)))
        ok = false;
        return;
    end
end


%% ------------------------------------------------------------------------------------------------------
function ok = CheckVectorUniqueOk(grid, r, c, n) %#ok<INUSD> n kept for the same call as before

    ok = true;

    % Row r: compare it with every row at once
    if ~any(isnan(grid(r,:)))
        sameRows = all(grid == grid(r,:), 2);   % n x 1, true where row i equals row r
        ok = sum(sameRows) == 1;                % only row r itself may match
    end

    % Column c: same idea, along the other dimension
    if ok && ~any(isnan(grid(:,c)))
        sameCols = all(grid == grid(:,c), 1);   % 1 x n
        ok = sum(sameCols) == 1;
    end

end


%% ------------------------------------------------------------------------------------------------------
function ok = CheckGridOk(grid, n)

    % Rule 3: too many 0 or 1 in a row (dimension 2) or a column (dimension 1)
    tooMany = any(sum(grid == 0, 2) > n/2) || any(sum(grid == 1, 2) > n/2) || ...
              any(sum(grid == 0, 1) > n/2) || any(sum(grid == 1, 1) > n/2);

    % Rule 2: three identical consecutive values, in rows and in columns
    tripleRow = (grid(:,1:end-2) == grid(:,2:end-1)) & (grid(:,2:end-1) == grid(:,3:end));
    tripleCol = (grid(1:end-2,:) == grid(2:end-1,:)) & (grid(2:end-1,:) == grid(3:end,:));

    % Rule 4: full rows and full columns must be unique
    fullRows = grid(all(~isnan(grid), 2), :);
    fullCols = grid(:, all(~isnan(grid), 1));
    dupRows  = size(unique(fullRows,   'rows'), 1) < size(fullRows, 1);
    dupCols  = size(unique(fullCols.', 'rows'), 1) < size(fullCols, 2);

    ok = ~tooMany && ~any(tripleRow(:)) && ~any(tripleCol(:)) && ~dupRows && ~dupCols;

end

%% ------------------------------------------------------------------------------------------------------
function printGrid(grid)
    % print the current grid for debugging, '.' for an empty cell
    % (add printGrid(grid); anywhere in this file to follow the solver)
    s = string(grid);                        % n x n string array: "0", "1", "NaN"
    s(isnan(grid)) = ".";                    % empty cells -> "."
    fprintf('%s\n', join(" " + s, "", 2));   % one line per row
    fprintf('\n');
end
