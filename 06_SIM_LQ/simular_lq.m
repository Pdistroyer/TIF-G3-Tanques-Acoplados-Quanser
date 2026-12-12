%% simular_lq.m  - gemelo digital LQR / LQI (MATLAB base, sin Simulink)
% Reproduce paso a paso (Euler, 0,002 s) lo que hacen coupled_tanks_lqr.mdl y
% coupled_tanks_lqi.mdl conectados a la planta NO LINEAL identificada:
%   dL1/dt = b*max(V(t-th) - Vdz, 0) - a1*sqrt(L1),  dL2/dt = a2*sqrt(L1) - a3*sqrt(L2)
% con ruido de sensor, filtro tau_s, gobernador de referencia, filtro tau_v,
% anti-rebose, saturacion 0-12 V y anti-windup (LQI).
% Experimento (igual que BS v1m / BSI): arranque 0 -> 15; 17 (120 s) -> 13 (200 s)
% -> 15 (280 s); perturbacion -2 V en la bomba entre 360 y 440 s; fin 500 s.
% Casos: planta nominal y planta con b -10 %, a3 +8 % (incertidumbre parametrica).

clear; clc; close all;
parametros_planta;

%% Ganancias (mismas formulas que parametros_lqr.m / parametros_lqi.m)
Q  = diag([1/5^2, 1/1^2]);  R = 1/3^2;  q_i = 0.005;
K  = lqr_base(A_lin, B_lin, Q, R);
NN = [A_lin, B_lin; C_lin, 0] \ [0; 0; 1];  Nx = NN(1:2);  Nu = NN(3);
Nbar = Nu + K*Nx;
Aa = [A_lin, zeros(2,1); -C_lin, 0];  Ba = [B_lin; 0];
Ka = lqr_base(Aa, Ba, diag([Q(1,1), Q(2,2), q_i]), R);
fprintf('LQR: K = [%.3f %.3f], Nbar = %.3f | LQI: Ka = [%.3f %.3f %.3f]\n', K, Nbar, Ka);

C.Vop = Vop; C.L1op = L1op; C.L2op = L2op; C.K = K; C.Nbar = Nbar; C.Ka = Ka;
C.Nx1 = Nx(1); C.Nu = Nu; C.ff = 1; C.z_int = 2; C.dVaw = 0.01; C.ximax = 8/abs(Ka(3));
C.vr = 0.25; C.kr = 2; C.wn = 0.25; C.tauv = 0.05; C.L1max = 24; C.kg = 0.3; C.Lcorte = 26;
C.b = b; C.Vdz = Vdz; C.a1 = a1; C.tau_s = tau_s;

casos = {'nominal', 1.00, 1.00;  'b -10 %, a3 +8 %', 0.90, 1.08};
ctrl  = {'LQR', 'LQI'};
res = struct();  k = 0;
for ic = 1:size(casos,1)
    for jc = 1:2
        k = k + 1;
        Pl.b = b*casos{ic,2}; Pl.a1 = a1; Pl.a2 = a2; Pl.a3 = a3*casos{ic,3}; Pl.Vdz = Vdz; Pl.th = th;
        lg = gemelo(ctrl{jc}, C, Pl, 500, [360 440 -2], 0.03);
        M  = metricas(lg);
        res(k).ctrl = ctrl{jc}; res(k).caso = casos{ic,1}; res(k).log = lg; res(k).M = M;
    end
end

%% Tabla
fprintf('\n%-4s %-17s %7s %7s %18s %16s %16s %8s %8s %6s\n', 'ctrl', 'planta', 't14.7', 'L1max', ...
        'error reg (4) cm', 'sobrepico cm', 'ts(+-0.3) s', 'e -2V pk', 'e -2V', 'Vstd');
for k = 1:numel(res)
    M = res(k).M;
    fprintf('%-4s %-17s %7.1f %7.2f %18s %16s %16s %8.2f %8.2f %6.3f\n', res(k).ctrl, res(k).caso, M.t_arr, ...
        M.L1max, mat2str(round(100*M.err)/100), mat2str(round(100*M.os)/100), mat2str(round(10*M.ts)/10), M.pert_pk, M.pert_err, M.Vstd);
end

%% Figuras
for ic = 1:size(casos,1)
    figure('Name', ['LQR vs LQI - ' casos{ic,1}], 'Color', 'w');
    for jc = 1:2
        lg = res((ic-1)*2 + jc).log;
        subplot(2,2,jc);
        plot(lg.t, lg.r, 'k--', lg.t, lg.L2, 'r', lg.t, lg.L1, 'b'); grid on;
        ylabel('cm'); title([ctrl{jc} ' - ' casos{ic,1}]); ylim([0 25]);
        if jc == 1, legend('r', 'L2', 'L1', 'Location', 'southeast'); end
        subplot(2,2,jc+2);
        plot(lg.t, lg.Vcmd, 'Color', [0.6 0.6 0.6]); hold on; plot(lg.t, lg.V, 'm'); grid on;
        ylabel('V'); xlabel('t [s]'); ylim([0 12.5]); legend('V_{cmd}', 'V', 'Location', 'northeast');
    end
end
save('sim_lq_resultados.mat', 'res', 'C', 'casos');
fprintf('\nResultados guardados en sim_lq_resultados.mat\n');

%% ======================= funciones locales =======================
function lg = gemelo(tipo, C, Pl, T, pert, ruido)
dt = 0.002;  n = round(T/dt);  nd = round(Pl.th/dt);
buf = zeros(nd,1);  bi = 1;
L1 = 0; L2 = 0; y1 = 0; y2 = 0; vf = 0; xi = 0;
lg.t = zeros(n,1); lg.r = lg.t; lg.L1 = lg.t; lg.L2 = lg.t; lg.V = lg.t; lg.Vcmd = lg.t; lg.xi = lg.t;
rng(0);
for k = 1:n
    t  = (k-1)*dt;
    m1 = L1 + ruido*randn;  m2 = L2 + ruido*randn;      % sensores calibrados
    if k == 1, g = m2; r1 = m2; rf = m2; end              % gobernador arranca en L2 medido
    rt = 15 + 2*(t >= 120) - 4*(t >= 200) + 2*(t >= 280);
    r  = rf;
    if strcmp(tipo, 'LQR')
        u = C.Vop + C.Nbar*(r - C.L2op) - C.K(1)*(y1 - C.L1op) - C.K(2)*(y2 - C.L2op);
    else
        dr = r - C.L2op;
        u = C.Vop + C.ff*C.Nu*dr - C.Ka(1)*(y1 - C.L1op - C.ff*C.Nx1*dr) ...
            - C.Ka(2)*(y2 - C.L2op - C.ff*dr) - C.Ka(3)*xi;
    end
    vcmd = vf;
    lim  = C.Vdz + (C.a1*sqrt(max(y1,0)) + C.kg*(C.L1max - y1))/C.b;   % anti-rebose
    v    = min(max(min(vcmd, lim), 0), 12) * (y1 < C.Lcorte);
    dV   = 0;  if ~isempty(pert) && t >= pert(1) && t < pert(2), dV = pert(3); end
    vd = buf(bi);  buf(bi) = v + dV;  bi = mod(bi, nd) + 1;          % retardo de la bomba
    lg.t(k) = t; lg.r(k) = r; lg.L1(k) = L1; lg.L2(k) = L2; lg.V(k) = v; lg.Vcmd(k) = vcmd; lg.xi(k) = xi;
    % ---- integracion (Euler) ----
    e = r - y2;
    if strcmp(tipo, 'LQI')
        en = (abs(e) < C.z_int) * (1 - (vcmd > v + C.dVaw)*(e > 0)) * (1 - (vcmd < v - C.dVaw)*(e < 0));
        xi = min(max(xi + dt*e*en, -C.ximax), C.ximax);
    end
    vf = vf + dt/C.tauv*(u - vf);
    y1 = y1 + dt/C.tau_s*(m1 - y1);  y2 = y2 + dt/C.tau_s*(m2 - y2);
    g  = g + dt*min(max(C.kr*(rt - g), -C.vr), C.vr);
    r1 = r1 + dt*C.wn*(g - r1);  rf = rf + dt*C.wn*(r1 - rf);
    q  = Pl.b*max(vd - Pl.Vdz, 0);
    dL1 = q - Pl.a1*sqrt(max(L1,0));
    dL2 = Pl.a2*sqrt(max(L1,0)) - Pl.a3*sqrt(max(L2,0));
    L1 = min(max(L1 + dt*dL1, 0), 30);  L2 = min(max(L2 + dt*dL2, 0), 30);
end
end

function M = metricas(lg)
t = lg.t; r = lg.r; L2 = lg.L2; V = lg.V;
i = find(L2 >= 14.7, 1);  M.t_arr = t(i);
M.L1max = max(lg.L1);
tf = [120 200 280 360];  M.err = zeros(1,4);
for j = 1:4, m = t > tf(j)-15 & t < tf(j);  M.err(j) = mean(L2(m) - r(m)); end
pasos = [120 17 15; 200 13 17; 280 15 13];
M.os = zeros(1,3); M.ts = zeros(1,3);
for j = 1:3
    m = t >= pasos(j,1) & t < pasos(j,1) + 75;  tm = t(m);  y = L2(m);
    s = sign(pasos(j,2) - pasos(j,3));
    M.os(j) = max(0, max(s*(y - pasos(j,2))));
    ib = find(abs(y - pasos(j,2)) > 0.3, 1, 'last');
    if isempty(ib), M.ts(j) = 0; else, M.ts(j) = tm(ib) - pasos(j,1); end
end
m = t >= 360 & t < 480;  M.pert_pk = min(L2(m) - 15);
m = t >= 420 & t < 440;  M.pert_err = mean(L2(m) - 15);
m = t > 300 & t < 355;   M.Vstd = std(V(m));
end
