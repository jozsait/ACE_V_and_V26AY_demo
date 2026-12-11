% 1. Lecture et nettoyage

sim_data_folder = 'C:\Users\tamas.jozsa\OneDrive - Cranfield University\Desktop\airfoil_sim_for_V_and_V\';
sim_file = 'CP_AoA_1_incompr_isothermal_SA_Re460e3_o1.csv';
exp_file = 'Experiment_Cp_AoA_1_Freestream.dat';


sim_file_var = fullfile(sim_data_folder, sim_file);
exp_file_var = fullfile(sim_data_folder, exp_file);


data = readmatrix(sim_file_var);
experiment = readmatrix(exp_file_var);
data = data(all(isfinite(data), 2), :);
experiment = experiment(all(isfinite(experiment), 2), :);
x  = data(:, 2);
y  = data(:, 3);
cp = data(:, 4);
xc = x / max(x);
% 2. Suivi du contour depuis le bord d'attaque (evite le melange au bord de fuite)
n = length(x);
[~, le_idx] = min(x);                 % Indice du bord d'attaque (x = 0)
pts = [x, 5 * y];                      % Echelle verticale x5 pour ne jamais sauter d'une face a l'autre
visited = false(n, 1);
visited(le_idx) = true;
% Premier point de la face superieure (y > y_LE)
cands = find(~visited & y > y(le_idx));
[~, idx] = min(vecnorm(pts(cands, :) - pts(le_idx, :), 2, 2));
curr = cands(idx);
upper_idx = [le_idx; curr];
visited(curr) = true;
% Parcours jusqu'au bord de fuite (x = max(x))
while x(curr) < max(x) - 1e-9
    cands = find(~visited & x >= x(curr) - 1e-6);
    [~, idx] = min(vecnorm(pts(cands, :) - pts(curr, :), 2, 2));
    curr = cands(idx);
    upper_idx(end+1, 1) = curr; %#ok<AGROW>
    visited(curr) = true;
end
% Les points restants (+ le bord d'attaque) forment l'autre face
lower_idx = [le_idx; find(~visited)];
[~, sort_low] = sort(x(lower_idx));
lower_idx = lower_idx(sort_low);
% 3. Trace
figure;
p1 = plot(xc(upper_idx), cp(upper_idx), '-b', 'LineWidth', 1.5);
hold on;
plot(xc(lower_idx), cp(lower_idx), '-b', 'LineWidth', 1.5);
p2 = plot(experiment(:,1), experiment(:,2), 'ro', 'MarkerSize', 5);
set(gca, 'YDir', 'reverse');
xlabel('x/c');
ylabel('C_p');
legend([p1, p2], {'cp\_AoA1', 'Experiment'}, 'Location', 'best');
grid on;
title('Pressure Coefficient Comparison at AoA = 1');