function P = parametros_comparacion()
% PARAMETROS_COMPARACION  Parametros comunes del gemelo digital y de los 5 controladores.
% Todos los valores son los mismos que usan los modelos QUARC (02_BS, 03_BSI, 04_LQR,
% 05_LQI, 07_BS_RBF) y parametros_planta.m (planta identificada, 2026-11-10).

%% Planta identificada (parametros_planta.m)
P.ID = struct('b',0.2585,'Vdz',1.227,'a1',0.4067,'a2',0.3754,'a3',0.3291);
P.At    = pi*4.445^2/4;          % cm^2
P.theta = 0.30;                  % s, retardo de la bomba
P.tau_s = 0.1592;                % s, filtro de sensor
P.ruido = 0.03;                  % cm, desviacion del ruido de medicion (por sensor)
P.Kamp  = 3;                     % VoltPAQ x3 (bomba al 80 %: 3.75)

%% Modelo de catalogo (parametros nominales Quanser, orificio mediano)
P.CAT = struct('b',3.3/P.At,'Vdz',0,'a1',0.508,'a2',0.508,'a3',0.508);

%% Simulacion
P.dt = 0.002;  P.T = 370;  P.seed = 1;
P.Lmin = 0.25;                   % cm, piso de L para sqrt()

%% Experimento estandar
P.L2_ref0 = 15;  P.t_esc = [120 200 280];  P.dr = [2 -4 2];   % 15 -> 17 -> 13 -> 15
P.Lref_max = 24;

%% Gobernador de referencia, seguridad y actuador (iguales para todos)
P.rate_r = 0.25;  P.k_rl = 5;  P.wn_r = 0.25;  P.zeta_r = 1;
P.Vmax = 12;  P.L1max_ar = 24;  P.kg = 0.3;  P.L1corte = 26;  P.L1seg = 25;
P.tau_v = 0.05;

%% Backstepping v1m
P.k1 = 0.8;  P.k2 = 0.25;
%% Backstepping integral V3
P.k0 = 0.05;  P.gam = 0.01;  P.z0max = 20;  P.z_int = 2;
%% LQR (Bryson Q = diag(0.04, 1), R = 1/9)
P.K_lqr = [0.923 2.153];
%% LQI (q_i = 0.005)
P.Ka_lqi = [1.156 3.533 -0.212];  P.ximax = 37.7;
P.L2op = 15;
%% BS-RBF (red RBF adaptativa, lazo externo)
P.rbf_C = 0:5:25;  P.rbf_s = 3.5;  P.rbf_G2 = 0.2;  P.rbf_sig2 = 0.01;
P.rbf_Wlim = 1.0;  P.rbf_zad = 2.0;  P.rbf_L1min = 3.0;

%% Escenarios
P.esc = struct( ...
  'clave',  {'sana',      'bomba80',     'catalogo',             'cat_bomba80',                  'robustez'}, ...
  'nombre', {'Planta sana','Bomba al 80\,\%','Modelo de cat\''alogo','Cat\''alogo + bomba 80\,\%','Retardo 0,6~s + ruido 0,1~cm'}, ...
  'corto',  {'Sana','Bomba','Cat','CatBomba','Rob'}, ...
  'modelo', {'ID',        'ID',          'CAT',                  'CAT',                          'ID'}, ...
  'kpump',  {1,           0.8,           1,                      0.8,                            1}, ...
  'theta',  {0.30,        0.30,          0.30,                   0.30,                           0.60}, ...
  'ruido',  {0.03,        0.03,          0.03,                   0.03,                           0.10});

P.ctrl     = {'BS','BSI','LQR','LQI','RBF'};
P.ctrl_nom = {'BS v1m','BSI','LQR','LQI','BS-RBF (IA)'};
end
