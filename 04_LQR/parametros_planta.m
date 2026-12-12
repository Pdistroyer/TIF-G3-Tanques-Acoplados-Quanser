%% parametros_planta.m  (v2)
% Parametros IDENTIFICADOS de la planta Quanser Coupled Tanks (config. 2,
% orificio mediano en T1 y T2). Fuente: ensayos ID_*.mat del 2026-11-10,
% procesados con procesar_identificacion.m (v2). Archivo unico para todos
% los controladores (backstepping v1m, integrador, LQR).

%% Geometria / constantes
g    = 981;                    % cm/s^2
Dt   = 4.445;                  % cm, diametro del tanque
At   = pi*Dt^2/4;              % cm^2 (15.518)
Lmax = 30;                     % cm, altura del tanque

%% Sensores:  L = Ks*(v - v0) + c   [cm]  (v = volts crudos de HIL Read)
v1_0 = -0.0330;  Ks1 = 5.606;  c1 =  0.142;   % T1 (AI0)
v2_0 = -0.1055;  Ks2 = 6.241;  c2 = -1.286;   % T2 (AI1)
tau_s = 0.1592;                % s, filtro de sensor (igual que v1)

%% Modelo no lineal identificado (valido para L1 > ~3 cm)
%   dL1/dt = b*max(V - Vdz,0) - a1*sqrt(L1)      (V con retardo th)
%   dL2/dt = a2*sqrt(L1)      - a3*sqrt(L2)
b    = 0.2585;                 % cm/(s*V)   -> Kp = b*At = 4.01 cm^3/(s*V)
Vdz  = 1.227;                  % V, zona muerta de la bomba
a1   = 0.4067;                 % cm^(1/2)/s
a2   = 0.3754;
a3   = 0.3291;
th   = 0.30;                   % s, retardo de la bomba (medido: inicio de subida de T1)
Kp   = b*At;

%% Actuador
Vmax   = 12;                   % V
Kamp   = 3;                    % VoltPAQ x3 (en el modelo: bloque 1/Kamp antes de AO0)

%% Punto de operacion y linealizacion (L2op = 15 cm)
L2op = 15;
L1op = (a3/a2)^2*L2op;                 % ~11.5 cm
Vop  = Vdz + a1*sqrt(L1op)/b;          % ~6.57 V
A_lin = [-a1/(2*sqrt(L1op)),             0;
          a2/(2*sqrt(L1op)), -a3/(2*sqrt(L2op))];
B_lin = [b; 0];
C_lin = [0 1];
tau1  = 2*sqrt(L1op)/a1;               % ~16.7 s
tau2  = 2*sqrt(L2op)/a3;               % ~23.5 s
Kdc   = b*a2*2*sqrt(L2op)/(a1*a3);     % ~5.62 cm/V
% G(s) = L2/V = Kdc*exp(-th*s)/((tau1*s+1)*(tau2*s+1))
