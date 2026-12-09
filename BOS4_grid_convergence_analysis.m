clear all;
close all;
clc;

%% define measured parameters and variables
A = 76;

N = [inf, 18000, 8000, 4500];
L = [0, 6.063, 5.972, 5.863];
p = 1.53;

L_lin_extrap = L;

%% GCA
h = sqrt(A./N);
r21 = h(3)/h(2);
r32 = h(4)/h(3);

L(1) = (r21^p*L(2)-L(3) ) / (r21^p-1);

eps21 = abs((L(3)-L(2))/L(2));
eps32 = abs((L(4)-L(3))/L(3));

GCI21 = 1.25*eps21 / (r21^p-1);
GCI32 = 1.25*eps32 / (r32^p-1);

AR = r21^p*GCI21/GCI32;

%% linear extrapolation
coeff = polyfit(h(2:end), L(2:end), 1);
L_lin_extrap(1) = polyval(coeff, h(1));

%% plotting the results
NGS = h/h(2);

fig = figure;
fig.Units = 'centimeters';
fig.Position = [2 2 15 10];  % Width = 15 cm, Height = 10 cm

plot(NGS(2:end),L(2:end),'-ks','LineWidth',2,'MarkerFaceColor','k')
hold on
plot(NGS(1),L(1),'rd','MarkerFaceColor','r')
plot(NGS(1:2),L(1:2),'r--','LineWidth',2)
plot(NGS,L_lin_extrap,'b:','LineWidth',2)
xlabel('Normalise grid spacing')
ylabel('Reattachment length [m]')


% Export as PNG with 300 DPI
exportgraphics(fig, 'GCA.png', 'Resolution', 300);
