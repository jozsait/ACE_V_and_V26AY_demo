
function A_inv = jacobi_inverse(A, n_iter)
% JACOBI_INVERSE Computes the inverse of a square matrix
% using a fixed number of Jacobi iterations.
%
% Inputs:
%   A       - Square input matrix
%   n_iter  - Number of Jacobi iterations
%
% Output:
%   A_inv   - Approximation of the inverse of A

    % Check input
    [n, m] = size(A);

    if n ~= m
        error('Input matrix must be square.');
    end

    if any(diag(A) == 0)
        error('Matrix must have non-zero diagonal elements.');
    end

    % Decompose A = D + L + U
    D = diag(diag(A));
    R = A - D;

    % Initialise solution
    X = zeros(n);

    % Jacobi iteration: X(k+1) = D^(-1)*(I - R*X(k))
    I = eye(n);

    for k = 1:n_iter
        X = D \ (I - R * X);
    end

    A_inv = X;

end
