%% diseno_lq.m  - diseno y analisis lineal de LQR y LQI (MATLAB base)
% Modelo linealizado identificado en L2op = 15 cm (parametros_planta.m):
%   dx/dt = A dx + B du,  y = C dx,   x = [L1; L2],  u = V
% Pesos de Bryson: dL1 5 cm, dL2 1 cm, dV 3 V  ->  Q = diag(0.04, 1), R = 1/9
% Calcula: K, Nbar, polos, margenes con el retardo de la bomba (0,3 s) y el
% barrido del peso de la integral q_i del LQI.

clear; clc; close all;
parametros_planta;
A = A_lin; B = B_lin; C = C_lin;

fprintf('Modelo lineal en L2op = %.0f cm (L1op = %.2f cm, Vop = %.3f V)\n', L2op, L1op, Vop);
fprintf('A = [%.4f %.4f; %.4f %.4f], B = [%.4f; 0]\n', A(1,1), A(1,2), A(2,1), A(2,2), B(1));
fprintf('Polos de lazo abierto: %s  (tau1 = %.1f s, tau2 = %.1f s, Kdc = %.2f cm/V)\n\n', ...
        mat2str(eig(A).', 4), tau1, tau2, Kdc);

Q = diag([1/5^2, 1/1^2]);  R = 1/3^2;

%% ---------------- LQR ----------------
[K, P, pl] = lqr_base(A, B, Q, R);
NN = [A, B; C, 0] \ [0; 0; 1];  Nx = NN(1:2);  Nu = NN(3);
Nbar = Nu + K*Nx;
[wc, PM, w180, GM] = margenes(K, A, B, th);
fprintf('LQR: K = [%.3f %.3f], Nbar = %.3f, polos %s\n', K, Nbar, mat2str(pl.', 4));
fprintf('     wn = %.3f rad/s, zeta = %.2f\n', abs(pl(1)), -real(pl(1))/abs(pl(1)));
fprintf('     Lazo en la entrada de la planta con retardo %.2f s: wc = %.3f rad/s, MF = %.1f deg, MG = %.1f dB\n', ...
        th, wc, PM, GM);
fprintf('     Margen de retardo adicional: %.1f s\n\n', deg2rad(PM)/wc);

%% ---------------- LQI ----------------
Aa = [A, zeros(2,1); -C, 0];  Ba = [B; 0];
qi_lista = [0.002 0.0025 0.005 0.01];
fprintf('LQI (xi = int(r - L2)):\n  %-7s %-26s %-38s %s\n', 'q_i', 'Ka = [K1 K2 Ki]', 'polos', 'MF / MG');
for q_i = qi_lista
    [Ka, ~, pa] = lqr_base(Aa, Ba, diag([Q(1,1), Q(2,2), q_i]), R);
    [~, PMa, ~, GMa] = margenes(Ka, Aa, Ba, th);
    fprintf('  %-7.4g [%.3f %.3f %.3f]       %-38s %.1f deg / %.1f dB\n', q_i, Ka, mat2str(pa.', 3), PMa, GMa);
end
q_i = 0.005;
Ka = lqr_base(Aa, Ba, diag([Q(1,1), Q(2,2), q_i]), R);
fprintf('Usado: q_i = %.3f -> Ka = [%.3f %.3f %.3f]\n\n', q_i, Ka);

%% ---------------- Respuesta lineal a escalon de 1 cm (sin retardo) ----------------
dt = 0.02; T = 150; t = (0:dt:T)';
% LQR:  dx' = (A - BK) dx + B Nbar dr
Ad = expm((A - B*K)*dt);  Bd = (A - B*K) \ (Ad - eye(2)) * B * Nbar;
x = [0; 0]; yL = zeros(size(t)); uL = yL;
for k = 1:numel(t), yL(k) = C*x; uL(k) = Nbar - K*x; x = Ad*x + Bd; end
% LQI con prealimentacion: u = Nu dr - K1(dx1 - Nx1 dr) - K2(dx2 - dr) - Ki xi
Acl = [A - B*Ka(1:2), -B*Ka(3); -C, 0];
Bcl = [B*(Nu + Ka(1:2)*Nx); 1];
Ad = expm(Acl*dt);  Bd = Acl \ (Ad - eye(3)) * Bcl;
x = zeros(3,1); yI = zeros(size(t)); uI = yI;
for k = 1:numel(t), yI(k) = C*x(1:2); uI(k) = Nu + Ka(1:2)*Nx - Ka*x; x = Ad*x + Bd; end

figure('Name', 'Escalon lineal 1 cm', 'Color', 'w');
subplot(2,1,1); plot(t, yL, 'b', t, yI, 'r', [0 T], [1 1], 'k:'); grid on;
ylabel('\delta L_2 [cm]'); legend('LQR', 'LQI', 'Location', 'southeast'); title('Modelo lineal identificado');
subplot(2,1,2); plot(t, uL, 'b', t, uI, 'r'); grid on; ylabel('\delta V [V]'); xlabel('t [s]');

figure('Name', 'Polos', 'Color', 'w');
plot(real(eig(A)), imag(eig(A)), 'kx', real(pl), imag(pl), 'bo', ...
     real(eig(Acl)), imag(eig(Acl)), 'rs', 'MarkerSize', 9, 'LineWidth', 1.5); grid on;
xlabel('Re'); ylabel('Im'); legend('lazo abierto', 'LQR', 'LQI (q_i = 0.005)', 'Location', 'best');

%% ======================= funcion local =======================
function [wc, PM, w180, GM] = margenes(Kv, A, B, th)
% Lazo abierto cortado en la entrada de la planta: L(jw) = K (jwI - A)^-1 B e^{-jw th}
w = logspace(-3, 1, 20000);  n = size(A,1);  L = zeros(size(w));
for i = 1:numel(w), L(i) = Kv*((1j*w(i)*eye(n) - A)\B)*exp(-1j*w(i)*th); end
[~, i] = min(abs(abs(L) - 1));  wc = w(i);  PM = 180 + rad2deg(angle(L(i)));
ph = unwrap(angle(L));  [~, j] = min(abs(ph + pi));  w180 = w(j);  GM = -20*log10(abs(L(j)));
end
