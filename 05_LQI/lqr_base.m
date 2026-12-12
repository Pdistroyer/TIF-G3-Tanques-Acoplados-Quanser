function [K, P, e] = lqr_base(A, B, Q, R)
%LQR_BASE  Ganancia LQR continua  K = R^-1 B' P  (Riccati  A'P + PA - PBR^-1B'P + Q = 0)
% Usa lqr() del Control System Toolbox si existe; si no, resuelve la ecuacion
% de Riccati con los autovectores estables de la matriz hamiltoniana (MATLAB base).
if exist('lqr', 'file') == 2
    [K, P, e] = lqr(A, B, Q, R);
    return
end
n = size(A, 1);
H = [A, -B/R*B'; -Q, -A'];
[Vh, Dh] = eig(H);
s = real(diag(Dh)) < 0;                  % n autovalores estables
P = Vh(n+1:end, s) / Vh(1:n, s);
P = real((P + P')/2);
K = R \ (B'*P);
e = eig(A - B*K);
end
