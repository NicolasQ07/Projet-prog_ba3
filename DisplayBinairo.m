
% Mya Bennani, later modified by Tetyana Kulakova

function DisplayBinairo(Original, Solution, file, feasible)

n = size(Original, 1);

% file can be the source image or the PDF, with or without its folder:
% the title shows only the file name, the PDF is always saved as .pdf next to it
[folder, name, ext] = fileparts(file);
pdfFile = fullfile(folder, [name '.pdf']);

% Create a figure
fig = figure('Visible', 'off', 'Color', 'white');
hold on;

% Draw the grid
k = [0:n; 0:n];                       
x = [zeros(1,n+1); n*ones(1,n+1)];  
plot([x k], [k x], 'k-', 'LineWidth', 1);

% Display the numbers
[C, R] = meshgrid(1:n);
X = C - 0.5;
Y = n - R + 0.5;

maskBlack = ~isnan(Original);                              
if feasible
    maskBlue = isnan(Original) & ~isnan(Solution);
else
    maskBlue = false(n);
end

% Original numbers in black
text(X(maskBlack), Y(maskBlack), string(Original(maskBlack)), ...
    'Color', 'black', ...
    'FontWeight', 'bold', ...
    'FontSize', 18, ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle');

% Solved numbers in blue
text(X(maskBlue), Y(maskBlue), string(Solution(maskBlue)), ...
    'Color', 'blue', ...
    'FontWeight', 'bold', ...
    'FontSize', 18, ...
    'HorizontalAlignment', 'center', ...
    'VerticalAlignment', 'middle');

% Display error message if no solution
if ~feasible
    text(n/2, n/2, '== Error ==', ...
        'Color', 'red', ...
        'FontSize', 22, ...
        'FontWeight', 'bold', ...
        'HorizontalAlignment', 'center', ...
        'BackgroundColor', 'white');
end

% Figure formatting
axis equal;
axis([0 n 0 n]);
axis off;

% Filename at top left
text(0, n + 0.25, [name ext], ...
    'FontSize', 10, ...
    'Interpreter', 'none', ...
    'HorizontalAlignment', 'left');

% Date and time at top right
text(n, n + 0.25, datestr(now), ...
    'FontSize', 10, ...
    'HorizontalAlignment', 'right');

% Export figure to PDF
exportgraphics(fig, pdfFile, 'ContentType', 'vector');

% Close figure
close(fig);

end
