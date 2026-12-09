clear all;
close all;
clc;

%% defining variables
syms L rho U S

Cl = L/(rho/2*U^2*S);

%% defining derivatives
dCl_dL = diff(Cl,L)
dCl_drho = diff(Cl,rho)
dCl_dU = diff(Cl,U)
dCl_dS = diff(Cl,S)

%% define quantities uncertainties
U_m = 9.8;
L_m = 56.9;
S_m = 2.45;
rho_m = 1.21;


u_L = 0.2;
u_S = 0.03;
u_U = 0.1;
u_rho = 0.01;

%% lift coefficient value and uncertainty
Cl_m = subs(Cl,[U,L,rho,S],[U_m,L_m,rho_m,S_m]);
disp('the measured lift coefficient is:')
disp(round(double(Cl_m),2))

u_Cl = abs(subs(dCl_dL,[U,L,rho,S],[U_m,L_m,rho_m,S_m]))*u_L +...
       abs(subs(dCl_dS,[U,L,rho,S],[U_m,L_m,rho_m,S_m]))*u_S +...
       abs(subs(dCl_dU,[U,L,rho,S],[U_m,L_m,rho_m,S_m]))*u_U +...
       abs(subs(dCl_drho,[U,L,rho,S],[U_m,L_m,rho_m,S_m]))*u_rho;
disp('the lift coefficient uncertainty is:')
disp(round(double(u_Cl),2))