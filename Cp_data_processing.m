clear all; close all; clc;

%% READ DATA

Chord = 0.2234;

% Specify the file name
sim_data_folder = 'C:\Users\tamas.jozsa\OneDrive - Cranfield University\Desktop\airfoil_sim_for_V_and_V\';
sim_file = 'CP_AoA_1_incompr_isothermal_SA_Re460e3_o1.csv';
exp_file = 'Experiment_Cp_AoA_1_Freestream.dat';

sim_file_var = fullfile(sim_data_folder, sim_file);
exp_file_var = fullfile(sim_data_folder, exp_file);

% Read simulation data, skipping the header row
sim_data = readtable(sim_file_var, 'Delimiter', ',', 'HeaderLines', 0);

% Read experimental data
exp_data = readmatrix(exp_file_var);
x_exp = exp_data(:,1);
Cp_exp = exp_data(:,2);



%% ORGANISE DATA
% Extract data
x_sim  = sim_data.x_coordinate(:);
y_sim  = sim_data.y_coordinate(:);
Cp_sim = sim_data.pressure_coefficient(:);

n = length(x_sim);
[~, le_idx] = min(x_sim);
pts = [x_sim, 5 * y_sim];
visited = false(n, 1);
visited(le_idx) = true;
% split based on the leading edge (y > y_LE)
cands = find(~visited & y_sim > y_sim(le_idx));
[~, idx] = min(vecnorm(pts(cands, :) - pts(le_idx, :), 2, 2));
curr = cands(idx);
upper_idx = [le_idx; curr];
visited(curr) = true;
% Parcours jusqu'au bord de fuite (x = max(x))
while x_sim(curr) < max(x_sim) - 1e-9
    cands = find(~visited & x_sim >= x_sim(curr) - 1e-6);
    [~, idx] = min(vecnorm(pts(cands, :) - pts(curr, :), 2, 2));
    curr = cands(idx);
    upper_idx(end+1, 1) = curr; %#ok<AGROW>
    visited(curr) = true;
end
% Les points restants (+ le bord d'attaque) forment l'autre face
lower_idx = [le_idx; find(~visited)];
[~, sort_low] = sort(x_sim(lower_idx));
lower_idx = lower_idx(sort_low);

x_lower = x_sim(lower_idx);
x_upper = x_sim(upper_idx);
Cp_lower = Cp_sim(lower_idx);
Cp_upper = Cp_sim(upper_idx);

x_sim = [x_lower; flip(x_upper)];
Cp_sim = [Cp_lower; flip(Cp_upper)];

%% PLOT
% plot(x_exp,Cp_exp,'kd','MarkerSize',10)
% hold on
% plot(x_sim/Chord, Cp_sim, '-ro', 'LineWidth',2, 'MarkerFaceColor','r')


% Figure dimensions
fig = figure('Units','centimeters',...
             'Position',[5 5 17 8],...
             'Color','w');

% Font size control
labelFontSize  = 11;  % Axis label font
axisFontSize   = 10;  % Axis tick-number font
legendFontSize = 10;  % Legend font

% Font family
fontName = 'Times New Roman';

% Tiled layout
t = tiledlayout(1,2,...
    'TileSpacing','compact',...
    'Padding','compact');

%% LEFT SUBPLOT: EXPERIMENTAL DATA

ax1 = nexttile;

p1 = plot(x_exp, Cp_exp, 'kd',...
    'MarkerSize',5,...
    'MarkerFaceColor','k',...
    'LineWidth',1.2);

hold(ax1,'on');
box(ax1,'on');
grid(ax1,'off');

xlabel(ax1,'$\frac{x}{C}$',...
    'Interpreter','latex',...
    'FontSize',labelFontSize);

ylabel(ax1,'$C_{p,\mathrm{exp}}$',...
    'Interpreter','latex',...
    'FontSize',labelFontSize);

% Subplot annotation
text(ax1,0.04,0.94,'(a)',...
    'Units','normalized',...
    'Interpreter','latex',...
    'FontSize',labelFontSize,...
    'FontName',fontName,...
    'FontWeight','bold',...
    'VerticalAlignment','top');

%% RIGHT SUBPLOT: SIMULATION DATA

ax2 = nexttile;

p2 = plot(x_sim/Chord, Cp_sim, '-ro',...
    'LineWidth',1.8,...
    'MarkerSize',3,...
    'MarkerFaceColor','r');

hold(ax2,'on');
box(ax2,'on');
grid(ax2,'off');

xlabel(ax2,'$\frac{x}{C}$',...
    'Interpreter','latex',...
    'FontSize',labelFontSize);

ylabel(ax2,'$C_{p,\mathrm{sim}}$',...
    'Interpreter','latex',...
    'FontSize',labelFontSize);

% Subplot annotation
text(ax2,0.04,0.94,'(b)',...
    'Units','normalized',...
    'Interpreter','latex',...
    'FontSize',labelFontSize,...
    'FontName',fontName,...
    'FontWeight','bold',...
    'VerticalAlignment','top');

%% AXES FORMATTING

set([ax1 ax2],...
    'FontName',fontName,...
    'FontSize',axisFontSize,...
    'LineWidth',1.0,...
    'TickDir','in',...
    'TickLength',[0.015 0.015],...
    'Layer','top');

% Optional: identical axis limits
xlim(ax1,[0 1]);
xlim(ax2,[0 1]);
ylim(ax1,[-1.5 1.5]);
ylim(ax2,[-1.5 1.5]);

%% COMMON LEGEND

lgd = legend([p1 p2],...
    {'Experimental','Numerical'},...
    'Orientation','horizontal',...
    'Interpreter','latex',...
    'FontSize',legendFontSize,...
    'Box','off');

lgd.Layout.Tile = 'north';

% EXPORT FIGURE

exportgraphics(fig,'Cp_comparison.png',...
    'Resolution',600);

