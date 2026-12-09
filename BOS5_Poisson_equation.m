clc;
clear all;
close all;
 
%% 1. Computational problem setup
x0 = 0;
x1 = 2;
 
N = 101;                       % Number of intervals
dx = (x1-x0)/N;
 
x = linspace(x0,x1,N+1)';

Smag = 12;
 
%% 2. Dirichlet boundary conditions
u_left = 0;
u_right = 0;
 
%% 3. Source term
% source for analytical test suggested by AI
S = @(x) -pi^2*sin(pi*x);
% constant source
% S = @(x) Smag;

 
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
b(1) = u_left;
b(end) = u_right;
 
% Interior source terms
b(2:N) = S(x(2:N));
 
%% 6. matrix inversion
tic;
% direct method 
% u = A\b;
% iterative method
A_inv = jacobi_inverse(A,5001);
toc;
u = A_inv * b;
 
%% 7. Analytical solution
% exact solution based on the suggestion of AI
u_exact = sin(pi*x);
% analytical solution based on integration
% C2 = u_left;
% C1 = u_right - Smag/2 - C2;
% u_exact = Smag*x.^2/2 + C1.*x + C2;
 
%% 8. Error calculation
error = std(u-u_exact);
inversion_residual = std(A*u-b);

fileID = fopen('Poisson_error_record.txt', 'a');  % Open file in append mode

fprintf(fileID, '%e\t', [N,dx,error,inversion_residual]);      % Write array elements separated by tabs
fprintf(fileID, '\n');            % Start a new line

fclose(fileID);
 
fprintf('Grid spacing = %.6f\n',dx);
fprintf('RMS error = %.8e\n',error);
fprintf('Matrix inversion residual = %.8e\n',inversion_residual);
 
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