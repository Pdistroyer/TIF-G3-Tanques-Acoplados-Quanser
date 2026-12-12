%% parametros_backstepping.m
% Se ejecuta automaticamente al abrir coupled_tanks_backstepping.mdl.
% Despues de editar, ejecuta este script en la ventana de comandos y
% vuelve a compilar (Ctrl+B) para que los cambios pasen al modelo.

%% --- Planta (manual Quanser, Tabla 3.1; Configuracion #2) ---
Kpump = 3.3;                 % cm^3/s/V   constante de flujo de la bomba
D_t   = 4.445;               % cm         diametro interno de los tanques
Atank = pi*D_t^2/4;          % cm^2       area de cada tanque
D_o   = 0.47625;             % cm         orificio de salida MEDIO (0.3175 pequeno, 0.55563 grande)
Aorif = pi*D_o^2/4;          % cm^2       area del orificio
g_cm  = 981;                 % cm/s^2

%% --- Backstepping (sintonizar aqui) ---
k1_bs    = 1.0;              % 1/s  ganancia del paso 1 (error z1 = sqrt(L1) - w_d)
k2_bs    = 0.3;              % 1/s  ganancia del paso 2 (error z2 = L2 - r)
tau_d_bs = 0.05;             % s    filtro de la derivada de w_d (mas grande = menos ruido)
c_bs     = Aorif*sqrt(2*g_cm)/Atank;   % acoplamiento, se calcula solo

%% --- Referencia ---
wn_r   = 0.8;                % rad/s  prefiltro de la referencia (suaviza el escalon)
zeta_r = 1;                  % amortiguamiento del prefiltro

%% --- Limites de seguridad ---
Vmax_bs  = 12;               % V en la bomba (continuo 12 V, pico 22 V)
L1seg    = 25;               % cm  nivel maximo permitido en el Tanque 1
Lref_max = 24;               % cm  referencia maxima del Tanque 2
