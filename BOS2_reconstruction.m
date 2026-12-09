clear all;
close all;
clc;

%% signal definition
t0 = 0;
t1 = 10;
n = 21;
t = linspace(t0,t1,n);
f = sin(t);

%% reconstruction
t0_poly = 0;
t1_poly = 10;
n_poly = 101;
t_poly = linspace(t0_poly,t1_poly,n_poly);
poly_order = 15;
Coeff = polyfit(t,f,poly_order);
f_poly = polyval(Coeff,t_poly);

%% visualisation
plot(t,f,'-ok','LineWidth',2,"MarkerFaceColor",'k')
hold on
plot(t_poly,f_poly,'--r','LineWidth',2)
