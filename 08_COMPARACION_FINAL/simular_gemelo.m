function S = simular_gemelo(ctrl, esc, P, opc)
% SIMULAR_GEMELO  Gemelo digital de los tanques acoplados (planta identificada) en lazo
% cerrado con uno de los 5 controladores, experimento estandar 0->15->17->13->15 cm.
%
%   S = simular_gemelo('RBF', P.esc(3), P)
%   ctrl: 'BS' (v1m) | 'BSI' (V3) | 'LQR' | 'LQI' | 'RBF' (BS + red RBF adaptativa)
%   esc : un elemento de P.esc (modelo del controlador, bomba, retardo, ruido)
%   opc : struct opcional (opc.W2_0 = pesos iniciales de la RBF)
%
% S tiene el MISMO formato que los RUN_*.mat reales (t, r, h1, h2, V, Vcmd) para medir
% ambos con metricas_corrida.m. Ademas: rc, d2, cond, W2 (solo RBF), x_int, controlador.
% Integracion de Euler con dt = 0,002 s (igual que QUARC: ode1, 0,002 s).

if nargin < 4, opc = struct(); end
rng(P.seed);
Pl = P.ID;                                   % planta "real" (identificada)
if strcmp(esc.modelo,'CAT'), M = P.CAT; else, M = P.ID; end   % modelo del controlador

dt = P.dt;  n = round(P.T/dt);
nd = max(1, round(esc.theta/dt));
buf = zeros(1, nd);  ib = 1;                 % retardo de la bomba (buffer circular)

% ---- punto de operacion lineal (LQR/LQI) con el modelo del controlador ----
L2op = P.L2op;  L1op = (M.a3/M.a2)^2*L2op;
Vop  = M.Vdz + M.a1*sqrt(L1op)/M.b;
A = [-M.a1/(2*sqrt(L1op)) 0; M.a2/(2*sqrt(L1op)) -M.a3/(2*sqrt(L2op))];  B = [M.b; 0];  C = [0 1];
K = P.K_lqr;  Nbar = -1/(C/(A - B*K)*B);
Nx1 = -A(2,2)/A(2,1);  Nu = -A(1,1)*Nx1/M.b;
Ka = P.Ka_lqi;

% ---- estados ----
L1 = 0; L2 = 0;                              % planta
y1 = 0; y2 = 0;                              % mediciones filtradas
r = 0; rd = 0; rl = 0;                       % gobernador (inicia en L2 medido = 0)
Vf = 0;                                      % filtro de la orden
z0 = 0; xi = 0;                              % integrales (BSI / LQI)
C_rbf = P.rbf_C;  W2 = zeros(size(C_rbf));
if isfield(opc,'W2_0'), W2 = opc.W2_0; end

X = zeros(n, 9);  W2log = zeros(n, numel(C_rbf));
for i = 1:n
    t = (i-1)*dt;
    % ---------- medicion ----------
    y1 = y1 + dt/P.tau_s*(L1 + esc.ruido*randn - y1);
    y2 = y2 + dt/P.tau_s*(L2 + esc.ruido*randn - y2);
    h1 = max(y1, P.Lmin);  h2 = max(y2, P.Lmin);
    w = sqrt(h1);  s2 = sqrt(h2);
    % ---------- referencia: secuencia + gobernador ----------
    rc = P.L2_ref0 + sum(P.dr(t >= P.t_esc));
    rc = min(rc, P.Lref_max);
    rl  = rl + dt*max(min(P.k_rl*(rc - rl), P.rate_r), -P.rate_r);
    rdd = P.wn_r^2*(rl - r) - 2*P.zeta_r*P.wn_r*rd;
    z2 = y2 - r;
    d2 = 0; cond = 0;
    % ---------- leyes de control ----------
    switch ctrl
        case {'BS','BSI','RBF'}
            L2dm = M.a2*w - M.a3*s2;                     % dL2/dt del modelo
            if strcmp(ctrl,'BSI'), k0 = P.k0; gam = P.gam; else, k0 = 0; gam = 0; end
            e2 = z2 + k0*z0;
            if strcmp(ctrl,'RBF')
                g  = exp(-(h2 - C_rbf).^2/(2*P.rbf_s^2));  ph = g/sum(g);
                d2 = W2*ph';
                cond = double(abs(z2) < P.rbf_zad && y1 > P.rbf_L1min);
                W2d = cond*P.rbf_G2*(ph*z2 - P.rbf_sig2*W2);
                d2d = W2d*ph';
            else
                W2d = 0; d2d = 0;
            end
            wd_raw = (rd - P.k2*e2 - k0*z2 - gam*z0 - d2 + M.a3*s2)/M.a2;
            wd = min(max(wd_raw, 0), sqrt(P.L1seg));
            gate = (wd_raw > 0)*(wd_raw < sqrt(P.L1seg));
            wdd = ((rdd + (P.k2+k0)*(rd - L2dm - d2) - (P.k2*k0+gam)*z2 ...
                   + M.a3*(L2dm + d2)/(2*s2) - d2d)/M.a2)*gate;
            z1 = w - wd;
            v = wdd - P.k1*z1 - M.a2*e2;
            Vraw = M.Vdz + (M.a1*w + 2*w*v)/M.b;
        case 'LQR'
            Vraw = Vop + Nbar*(r - L2op) - K(1)*(y1 - L1op) - K(2)*(y2 - L2op);
        case 'LQI'
            dr = r - L2op;
            Vraw = Vop + Nu*dr - Ka(1)*(y1 - L1op - Nx1*dr) - Ka(2)*(y2 - r) - Ka(3)*xi;
    end
    % ---------- anti-rebose, saturacion, corte ----------
    Vsup = M.Vdz + (M.a1*w + P.kg*(P.L1max_ar - y1))/M.b;
    Vcmd = min(max(min(Vraw, Vsup), 0), P.Vmax);
    if y1 > P.L1corte, Vcmd = 0; end
    sat_hi = Vraw >= min(Vsup, P.Vmax);  sat_lo = Vraw <= 0;
    % ---------- integrales con anti-windup direccional ----------
    if strcmp(ctrl,'BSI')
        ok = abs(z2) < P.z_int && gate && ~(sat_hi && z2 < 0) && ~(sat_lo && z2 > 0);
        if ok, z0 = min(max(z0 + dt*z2, -P.z0max), P.z0max); end
    elseif strcmp(ctrl,'LQI')
        e = r - y2;
        ok = abs(e) < P.z_int && ~(sat_hi && e > 0) && ~(sat_lo && e < 0);
        if ok, xi = min(max(xi + dt*e, -P.ximax), P.ximax); end
    elseif strcmp(ctrl,'RBF')
        W2 = min(max(W2 + dt*W2d, -P.rbf_Wlim), P.rbf_Wlim);
    end
    Vf = Vf + dt/P.tau_v*(Vcmd - Vf);
    % ---------- planta (retardo, amplificador, zona muerta) ----------
    Vp = buf(ib);  buf(ib) = Vf;  ib = mod(ib, nd) + 1;
    Vbomba = Vp*esc.kpump;
    q = Pl.b*max(Vbomba - Pl.Vdz, 0);
    dL1 = q - Pl.a1*sqrt(max(L1,0));
    dL2 = Pl.a2*sqrt(max(L1,0)) - Pl.a3*sqrt(max(L2,0));
    L1 = max(L1 + dt*dL1, 0);  L2 = max(L2 + dt*dL2, 0);
    r = r + dt*rd;  rd = rd + dt*rdd;
    xint = z0 + xi;
    X(i,:) = [t, r, y1, y2, Vf, Vcmd, d2, cond, xint];
    W2log(i,:) = W2;
end
S = struct('t',X(:,1),'r',X(:,2),'h1',X(:,3),'h2',X(:,4),'V',X(:,5),'Vcmd',X(:,6), ...
           'd2',X(:,7),'cond',X(:,8),'x_int',X(:,9),'W2',W2log,'rc',[], ...
           'controlador',ctrl,'escenario',esc.clave,'modelo',esc.modelo);
S.rc = P.L2_ref0 + (S.t >= P.t_esc(1))*P.dr(1) + (S.t >= P.t_esc(2))*P.dr(2) + (S.t >= P.t_esc(3))*P.dr(3);
end
