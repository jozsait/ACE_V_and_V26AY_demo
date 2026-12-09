clc;
clear all;
close all;
 
%% 1. Computational domain
x0 = 0.5;
x1 = 1.1;
 
N = 10;                       % Number of intervals
dx = (x1-x0)/N;
 
x = linspace(x0,x1,N+1)';
 
%% 2. Dirichlet boundary conditions
u0 = 1.5;
uN = 1.2;
 
%% 3. Source term
% source for analytical test
S = @(x) -pi^2*sin(pi*x);
% constant source
% S = @(x) -1;

 
%% 4. Matrix assembly
 
% Initialize matrix
A = eye(N+1);

% Interior diagonal entries
A(2:N,2:N) = ...
    diag(-2*ones(N-1,1)) + ...
    diag(ones(N-2,1),1) + ...
    diag(ones(N-2,1),-1);

% Coupling to boundary points
A(2,1) = 1;
A(N,N+1) = 1;
 
% Scale interior finite-difference equations
A = A/dx^2;
 
% Boundary rows (Dirichlet BCs)
A(1,1) = 1;
A(end,end) = 1;
 
%% 5. Right-hand-side assembly
b = zeros(N+1,1);
 
% Boundary conditions
b(1) = u0;
b(end) = uN;
 
% Interior source terms
b(2:N) = S(x(2:N));
 
%% 6. Direct matrix inversion
u = A\b;
 
%% 7. Analytical solution
u_exact = sin(pi*x);
 
%% 8. Error calculation
error = max(abs(u-u_exact));
 
fprintf('Grid spacing = %.6f\n',dx);
fprintf('Maximum absolute error = %.8e\n',error);
 
%% 9. Plot
figure;
 
plot(x,u,'bo-','LineWidth',1.5);
hold on;
plot(x,u_exact,'r--','LineWidth',1.5);
 
xlabel('x');
ylabel('u(x)');
legend('Numerical','Analytical');
title('1D Poisson Equation');
grid on;