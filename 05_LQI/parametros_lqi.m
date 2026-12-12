%% parametros_lqi.m
% LQI (LQR con accion integral) sobre el modelo LINEALIZADO e IDENTIFICADO de la
% planta Quanser Coupled Tanks (config. 2). Lo ejecuta el PostLoadFcn de
% coupled_tanks_lqi.mdl. Si se cambia algo: ejecutar -> Ctrl+B.
%
% Estado aumentado: xa = [dL1; dL2; xi],  xi = int(r - L2) dt
%   Aa = [A 0; -C 0],  Ba = [B; 0],  Ka = lqr(Aa,Ba,Qa,R) = [K1 K2 Ki]
% Ley (2 GDL: prealimentacion Nx/Nu + realimentacion + integral):
%   u = Vop + Nu*dr - K1*(L1 - L1op - Nx1*dr) - K2*(L2 - r) - Ki*xi,   dr = r - L2op
%   (Ki < 0: si L2 < r, xi crece y la tension sube)

parametros_planta;

%% ---------------- Diseno LQI (Bryson + peso de la integral) ----------------
dL1max = 5;  dL2max = 1;  dVmax = 3;
q_i = 0.005;            % peso de xi (usado en el informe). Barrido: 0.002 / 0.0025 / 0.01
Aa = [A_lin, zeros(2,1); -C_lin, 0];
Ba = [B_lin; 0];
Qa = diag([1/dL1max^2, 1/dL2max^2, q_i]);
R  = 1/dVmax^2;

[Ka, P_ric, polos] = lqr_base(Aa, Ba, Qa, R);
K1 = Ka(1);  K2 = Ka(2);  Ki = Ka(3);

NN  = [A_lin, B_lin; C_lin, 0] \ [0; 0; 1];
Nx  = NN(1:2);  Nu = NN(3);  Nx1 = Nx(1);
ff_lqi = 1;             % 1 = con prealimentacion (recomendado); 0 = LQI clasico

%% ---------------- Integral: anti-windup ----------------
z_int = 2;              % cm, solo integra si |r - L2| < z_int
dVaw  = 0.01;           % V, umbral para detectar que V esta limitada
ximax = 8/abs(Ki);      % cm*s, |Ki*xi| <= 8 V
% Se congela xi si la orden supera el limite aplicado (saturacion o anti-rebose)
% y el error empuja en el mismo sentido (anti-windup direccional, como el BSI).

%% ---------------- Referencia y gobernador (igual que BS v1m / BSI) ----------------
r0 = L2op;  t1 = 120; dr1 = +2;  t2 = 200; dr2 = -4;  t3 = 280; dr3 = +2;
r_manual = 0;  vr = 0.25;  kr = 2;  wn = 0.25;

%% ---------------- Actuador y protecciones ----------------
tauv = 0.05;  L1max = 24;  kg = 0.3;  Lcorte = 26;

%% ---------------- Ajuste de cero de sensores ----------------
dL1_cero = 0;
dL2_cero = 1.09;       % cm, ultimo valor medido (13-nov 16:15, RUN_cero_check). El cero de T2 DERIVA
                       % (~2 cm/h): medir regla vs scope ANTES DE CADA CORRIDA -> nuevo = actual + (regla - scope)

%% ---------------- Resumen ----------------
fprintf('\n== parametros_lqi ==  b = %.4f  (debe ser 0.2585)\n', b);
fprintf('Punto de operacion: L1op = %.2f cm, L2op = %.1f cm, Vop = %.3f V\n', L1op, L2op, Vop);
fprintf('Qa = diag(%.3g, %.3g, %.4g), R = %.4f\n', Qa(1,1), Qa(2,2), Qa(3,3), R);
fprintf('Ka = [%.3f  %.3f  %.3f]   (Nx = [%.3f 1], Nu = %.4f)\n', K1, K2, Ki, Nx1, Nu);
fprintf('Polos lazo cerrado: %s\n', mat2str(polos.', 4));
fprintf('Anti-windup: z_int = %.1f cm, ximax = %.1f cm*s | Ajuste cero T2 = %.2f cm\n\n', z_int, ximax, dL2_cero);
