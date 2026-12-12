%% parametros_backstepping_v2.m  (revision 2: ajustado con run_integral_integrador.mat)
% Datos reales: tiempo muerto de la bomba ~0.5-0.8 s -> oscilacion de ~5 s en V.
% Por eso se bajo k1, tau_v y wn_r.
% Parametros de coupled_tanks_backstepping_v2.mdl
% Backstepping integral (2 pasos) - nivel del tanque 2 - Quanser Coupled Tanks
% El modelo ejecuta este script al abrirse (PostLoadFcn) si esta en el path.
% Si cambias algun valor: ejecuta el script otra vez y vuelve a hacer Build.

%% ---------------- Planta (Quanser Coupled Tanks) ----------------
Kpump  = 3.8;            % constante de la bomba [cm^3/(s*V)] (identificada de tus datos; nominal 3.3)
D_t    = 4.445;          % diametro interno de los tanques [cm]
Atank  = pi*D_t^2/4;     % area de cada tanque [cm^2]
D_o1   = 0.47625;        % diametro del orificio de salida del TANQUE 1 [cm]
D_o2   = 0.47625;        % diametro del orificio de salida del TANQUE 2 [cm]
                         % -> revisa que orificios tiene montados la planta
                         %    (tipicos Quanser: 0.3175 / 0.47625 / 0.5556 cm; confirma en el manual)
Aorif1 = pi*D_o1^2/4;    % area orificio T1 [cm^2]
Aorif2 = pi*D_o2^2/4;    % area orificio T2 [cm^2]
g_cm   = 981;            % gravedad [cm/s^2]

%% ---------------- Sensores de presion ----------------
Ks_L1  = 30/4.8;         % ganancia del sensor T1 [cm/V]
Ks_L2  = 30/4.8;         % ganancia del sensor T2 [cm/V]
L1_off = 0;              % offset del sensor T1 [cm] (posible ~+0.9; CALIBRAR con bomba apagada)
L2_off = -0.9;           % offset del sensor T2 [cm] (tus datos: T2 vacio marcaba -0.9 cm; CONFIRMAR)
% Calibracion de offsets: con L1_off = L2_off = 0 y los dos tanques VACIOS,
% corre el modelo (sin bombear, Operating Level = 0) y anota lo que marcan
% los scopes de nivel. Pon esos valores aqui (ej. L1_off = 0.35).
tau_s  = 0.1592;         % filtro de medicion de 1er orden [s] (corte 1 Hz)

%% ---------------- Controlador backstepping integral ----------------
k1_bs  = 0.5;            % ganancia del lazo interno z1 = w - wd   (v2: 0.7 -> 0.5 por el retardo de la bomba)
k2_bs  = 0.3;            % ganancia del lazo externo z2 = L2 - r
ki_bs  = 0.05;           % ganancia integral (antes 0.02) -> polos de (xi,z2): s^2 + k2 s + ki
c_bs   = Aorif1*sqrt(2*g_cm)/Atank;  % = a21 (informativo: el bloque c ya usa esta formula)
tau_v  = 0.15;           % filtro pasa-bajos del voltaje [s]  (debe ser > 0; v2: 0.3 -> 0.15)

%% ---------------- Referencia ----------------
wn_r   = 0.4;            % filtro de referencia de 2o orden [rad/s] (v2: 0.8 -> 0.4, arranque mas suave)
zeta_r = 1;

%% ---------------- Limites y antiwindup ----------------
Vmax_bs   = 12;          % voltaje maximo de la bomba [V] (antes del amplificador x3)
L1min     = 0.5;         % piso de L1 para w = sqrt(L1) y limite inferior de wd [cm]
L2min     = 0.5;         % piso de L2 en la derivada analitica de wd [cm]
L1seg     = 25;          % nivel maximo permitido en T1 (limite superior de wd = sqrt(L1seg)) [cm]
Lref_max  = 24;          % referencia maxima para T2 [cm]
xi_max_bs = 40;          % limite del integrador [cm*s]
z_int_bs  = 2;           % solo integra si |z2| < z_int_bs [cm]

%% ---------------- Chequeo rapido ----------------
Veq = Aorif2*sqrt(2*g_cm*5)/Kpump;   % voltaje de equilibrio teorico para L2 = 5 cm
fprintf('Backstepping v2 cargado. c_bs = %.4f, V equilibrio (L2=5 cm) = %.2f V\n', c_bs, Veq);
