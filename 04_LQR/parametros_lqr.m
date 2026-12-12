%% parametros_lqr.m
% LQR (regulador cuadratico lineal) sobre el modelo LINEALIZADO e IDENTIFICADO de
% la planta Quanser Coupled Tanks (config. 2, se controla L2). Lo ejecuta el
% PostLoadFcn de coupled_tanks_lqr.mdl. Si se cambia algo: ejecutar -> Ctrl+B.
%
% Ley de control (servo con prealimentacion, sin integral):
%   u = Vop + Nbar*(r - L2op) - K1*(L1 - L1op) - K2*(L2 - L2op)
%   K = lqr(A,B,Q,R) minimiza  J = int( dx'Q dx + du'R du ) dt
%   Nbar = Nu + K*Nx  ->  error nulo en regimen SOLO si el modelo es exacto

parametros_planta;                       % b, Vdz, a1..a3, sensores, A_lin, B_lin, ...

%% ---------------- Diseno LQR (pesos de Bryson) ----------------
dL1max = 5;     % cm, desviacion admisible de L1
dL2max = 1;     % cm, desviacion admisible de L2 (variable controlada)
dVmax  = 3;     % V,  desviacion admisible de la tension
Q = diag([1/dL1max^2, 1/dL2max^2]);      % diag(0.04, 1)
R = 1/dVmax^2;                           % 1/9

[K, P_ric, polos] = lqr_base(A_lin, B_lin, Q, R);
K1 = K(1);  K2 = K(2);

% Prealimentacion: [A B; C 0][Nx; Nu] = [0; 0; 1]
NN   = [A_lin, B_lin; C_lin, 0] \ [0; 0; 1];
Nx   = NN(1:2);  Nu = NN(3);  Nx1 = Nx(1);
Nbar = Nu + K*Nx;                        % = -1/(C (A-BK)^-1 B)

%% ---------------- Referencia y gobernador (igual que BS v1m / BSI) ----------------
% programa: 15 cm -> 17 (t1) -> 13 (t2) -> 15 (t3)
r0 = L2op;  t1 = 120; dr1 = +2;  t2 = 200; dr2 = -4;  t3 = 280; dr3 = +2;
r_manual = 0;          % cm, desplazamiento manual de la referencia (Constant, en vivo)
vr = 0.25;             % cm/s, velocidad maxima de la referencia
kr = 2;                % 1/s, ganancia del limitador de velocidad
wn = 0.25;             % rad/s, filtro de 2.o orden critico (dos retardos 1/wn)
                       % (los tres estados arrancan en el L2 medido)

%% ---------------- Actuador y protecciones ----------------
tauv   = 0.05;         % s, filtro de la orden de tension
L1max  = 24;           % cm, anti-rebose: V <= Vdz + (a1*sqrt(L1) + kg*(L1max-L1))/b
kg     = 0.3;          % 1/s
Lcorte = 26;           % cm, corte de bomba (seguridad)

%% ---------------- Ajuste de cero de sensores (regla - scope, nivel quieto) ----------------
dL1_cero = 0;
dL2_cero = 1.09;       % cm, ultimo valor medido (13-nov 16:15, RUN_cero_check). El cero de T2 DERIVA
                       % (~2 cm/h): medir regla vs scope ANTES DE CADA CORRIDA -> nuevo = actual + (regla - scope)

%% ---------------- Resumen ----------------
fprintf('\n== parametros_lqr ==  b = %.4f  (debe ser 0.2585)\n', b);
fprintf('Punto de operacion: L1op = %.2f cm, L2op = %.1f cm, Vop = %.3f V\n', L1op, L2op, Vop);
fprintf('Q = diag(%.3g, %.3g), R = %.4f\n', Q(1,1), Q(2,2), R);
fprintf('K = [%.3f  %.3f]   Nbar = %.3f   (Nx = [%.3f 1], Nu = %.4f)\n', K1, K2, Nbar, Nx1, Nu);
fprintf('Polos lazo cerrado: %s\n', mat2str(polos.', 4));
fprintf('Ajuste cero T2 = %.2f cm\n\n', dL2_cero);
