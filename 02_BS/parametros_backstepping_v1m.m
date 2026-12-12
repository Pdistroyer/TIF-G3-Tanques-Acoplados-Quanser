%% parametros_backstepping_v1m.m
% Parametros del backstepping v1 MEJORADO (coupled_tanks_backstepping_v1m.mdl).
% Se ejecuta automaticamente al abrir el modelo.
% Despues de editar: ejecutar este script y volver a compilar (Ctrl+B).
% (Los valores que estan dentro de bloques Fcn solo cambian al recompilar.)

%% --- Planta identificada (archivo unico para todos los controladores) ---
parametros_planta;           % b, Vdz, a1, a2, a3, Ks1, v1_0, c1, Ks2, v2_0, c2, Vmax, ...

%% --- Ajuste de cero de los sensores (cm; se suma al nivel calibrado) ---
% Bloques Constant 'Ajuste cero T1/T2': se pueden cambiar EN VIVO (doble clic).
% Valor = regla - scope, leidos al mismo tiempo con el nivel quieto.
dL1_cero = 0;                % cm
dL2_cero = 1.9;              % cm  (2026-11-10 19:20: regla 16.55, sensor 14.65)

%% --- Backstepping ---
%   z2 = L2 - r            wd = (rdot - k2*z2 + a3*sqrt(L2))/a2
%   z1 = sqrt(L1) - wd     v  = dwd - k1*z1 - a2*z2
%   V  = Vdz + (a1*w + 2*w*v)/b        (w = sqrt(L1))
k1_bs    = 0.8;              % 1/s  ganancia del paso 2 (error z1)
k2_bs    = 0.25;             % 1/s  ganancia del paso 1 (error z2)
tau_v_bs = 0.05;             % s    filtro de la orden de tension

%% --- Gobernador de referencia ---
rate_r = 0.25;               % cm/s  pendiente maxima de la referencia
k_rl   = 5;                  % 1/s   ganancia del limitador de pendiente
wn_r   = 0.25;               % rad/s filtro de 2.o orden (da r, dr/dt, d2r/dt2)
zeta_r = 1;

%% --- Limites de seguridad ---
Vmax_bs  = Vmax;             % V   tension maxima en la bomba
L1seg    = 25;               % cm  tope del control virtual: wd <= sqrt(L1seg)
L1max_bs = 24;               % cm  nivel de T1 donde actua el limite anti-rebose
kg_bs    = 0.3;              % 1/s ganancia del limite anti-rebose
Lref_max = 24;               % cm  referencia maxima de T2

%% --- Experimento programado (tiempos en s desde el Run) ---
L2_ref0 = 15;                % cm  referencia inicial
t_r1 = 120;  dr_1 =  2;      % 15 -> 17 cm
t_r2 = 200;  dr_2 = -4;      % 17 -> 13 cm
t_r3 = 280;  dr_3 =  2;      % 13 -> 15 cm

%% --- Perturbacion programada (se suma a la tension de la bomba) ---
dV_pert    = -2;             % V   amplitud (0 = sin perturbacion)
t_pert_on  = 360;            % s   inicio
t_pert_off = 440;            % s   fin
