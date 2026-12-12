%% parametros_backstepping_int.m
% Parametros del backstepping INTEGRADOR (coupled_tanks_backstepping_int.mdl).
% Misma estructura que el v1 mejorado (v1m) + accion integral z0 = int(z2).
% Ejecutar ANTES de abrir/compilar el modelo. Despues de editar: ejecutar
% este script y volver a compilar (Ctrl+B).
% (Fcn: solo cambian al recompilar. Gain y Constant: en vivo.)

%% --- Planta identificada (archivo unico para todos los controladores) ---
parametros_planta;           % b, Vdz, a1, a2, a3, Ks1, v1_0, c1, Ks2, v2_0, c2, Vmax, ...

%% --- Ajuste de cero de los sensores (Constant, en vivo) ---
% valor nuevo = valor actual + (regla - scope), con el nivel quieto
dL1_cero = 0;                % cm
dL2_cero = 1.40;       % cm, ultimo valor medido (13-nov 16:15, RUN_cero_check). El cero de T2 DERIVA
                       % (~2 cm/h): medir regla vs scope ANTES DE CADA CORRIDA -> nuevo = actual + (regla - scope)

%% --- Backstepping integrador ---
%   z0 = int(z2) dt          z2 = L2 - r          e2 = z2 + k0*z0
%   wd = (rdot - k2*e2 - k0*z2 - gam*z0 + a3*sqrt(L2))/a2
%   z1 = sqrt(L1) - wd       v  = dwd - k1*z1 - a2*e2
%   V  = Vdz + (a1*w + 2*w*v)/b                     (w = sqrt(L1))
%   Lyapunov: W = gam/2*z0^2 + 1/2*e2^2 + 1/2*z1^2
%             dW/dt = -k0*gam*z0^2 - k2*e2^2 - k1*z1^2  (sin saturacion)
%   Lazo de error lineal: s^2 + (k2+k0)s + (k2*k0+gam) = 0  -> (s+0.15)^2
k1_bs    = 0.8;              % 1/s   paso 2 (error z1)       (= v1m)
k2_bs    = 0.25;             % 1/s   paso 1 (error e2)       (= v1m)
k0_bs    = 0.05;             % 1/s   peso de z0 en e2        (Gain, en vivo)
gam_bs   = 0.01;             % 1/s^2 ganancia integral       (Gain, en vivo)
z0max    = 20;               % cm*s  limite de |z0| (anti-windup; ~1.2 cm^0.5 en wd)
tau_v_bs = 0.05;             % s     filtro de la orden de tension
% Nota: k0_bs y gam_bs tambien aparecen en el Fcn "dwd analitico":
% si se cambian en vivo, recompilar despues para que dwd quede coherente.

%% --- Gobernador de referencia (= v1m) ---
rate_r = 0.25;               % cm/s
k_rl   = 5;                  % 1/s
wn_r   = 0.25;               % rad/s
zeta_r = 1;

%% --- Limites de seguridad (= v1m) ---
Vmax_bs  = Vmax;             % V
L1seg    = 25;               % cm  wd <= sqrt(L1seg)
L1max_bs = 24;               % cm  limite anti-rebose de T1
kg_bs    = 0.3;              % 1/s
Lref_max = 24;               % cm

%% --- Experimento programado (= v1m, para comparar) ---
L2_ref0 = 15;                % cm
t_r1 = 120;  dr_1 =  2;      % 15 -> 17 cm
t_r2 = 200;  dr_2 = -4;      % 17 -> 13 cm
t_r3 = 280;  dr_3 =  2;      % 13 -> 15 cm

%% --- Perturbacion ---
% No hay perturbacion programada: se usa la valvula de perturbacion fisica
% (45 grados, abrir a los 150 s y cerrar a los 380 s, a mano).

fprintf('parametros_backstepping_int: b = %.4f (debe ser 0.2585), k0 = %.3f, gam = %.3f\n', b, k0_bs, gam_bs);
