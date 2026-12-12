%% procesar_identificacion.m  (v2)
% Identificacion de la planta Quanser Coupled Tanks (config. 2) a partir de
% los ensayos ID_*.mat (lazo abierto, ct_openloop.mdl).
%   1) Offset de sensores (tanques vacios)
%   2) Calibracion de sensores: L = Ks*(v - v0) + c  (lecturas de regla)
%   3) Ajuste del modelo no lineal con las curvas de llenado:
%        dL1/dt = b*max(V - Vdz,0) - a1*sqrt(L1)
%        dL2/dt = a2*sqrt(L1)      - a3*sqrt(L2)
%      Cada curva se usa desde que L1 > L1min y la simulacion parte del
%      estado medido en ese instante. Asi el arranque desde vacio (donde la
%      descarga no sigue sqrt(L)) no sesga los parametros.
%      El retardo de la bomba NO se ajusta: se mide directamente como el
%      instante en que T1 empieza a subir tras el Run.
%   4) Validacion (RMS por ensayo) y graficas
%   5) Linealizacion y FT L2/V en el punto de operacion
% Solo usa MATLAB base (fminsearch). Ejecutar en la carpeta IDENTIFICACION.

clear; clc; close all;

%% ---------------- 1) Offset ----------------
O   = load('ID_vacio_offset.mat');
v10 = mean(O.v1);  v20 = mean(O.v2);
fprintf('Offset: v1_0 = %.4f V, v2_0 = %.4f V\n', v10, v20);

%% ---------------- 2) Calibracion de sensores ----------------
% {archivo, Vp, regla L1 [cm], regla L2 [cm]}
ens = { 'ID_eq_5V.mat',   5.0,  6.0,  7.5;
        'ID_eq_6V.mat',   6.0,  9.4, 11.8;
        'ID_eq_7V.mat',   7.0, 13.9, 17.8;
        'ID_eq_7p5V.mat', 7.5, 15.9, 20.6;
        'ID_eq_8V.mat',   8.0, 18.3, 24.0 };
nE = size(ens,1);
dv1 = zeros(nE,1); dv2 = zeros(nE,1);
for k = 1:nE
    S = load(ens{k,1});
    S.t = S.t(:); S.v1 = S.v1(:); S.v2 = S.v2(:);
    m = S.t >= S.t(end) - 15;            % ultimos 15 s (equilibrio)
    dv1(k) = mean(S.v1(m)) - v10;
    dv2(k) = mean(S.v2(m)) - v20;
end
R1 = cell2mat(ens(:,3));  R2 = cell2mat(ens(:,4));
p1 = polyfit(dv1, R1, 1);  p2 = polyfit(dv2, R2, 1);
fprintf('Sensor T1: L1 = %.3f*(v1 - v1_0) %+.3f  | max resid %.2f cm\n', ...
        p1(1), p1(2), max(abs(R1 - polyval(p1,dv1))));
fprintf('Sensor T2: L2 = %.3f*(v2 - v2_0) %+.3f  | max resid %.2f cm\n', ...
        p2(1), p2(2), max(abs(R2 - polyval(p2,dv2))));
cal1 = @(v) max(polyval(p1, v - v10), 0);
cal2 = @(v) max(polyval(p2, v - v20), 0);

%% ---------------- 3) Ajuste del modelo no lineal ----------------
dec   = 50;                              % 0.002 s * 50 = 0.1 s
wfil  = 250;                             % media movil de 0.5 s
L1min = 3;                               % cm, inicio del tramo de ajuste
D = struct('Vp',{},'t',{},'L1',{},'L2',{});
tini = zeros(nE,1);
for k = 1:nE
    S = load(ens{k,1});
    S.t = S.t(:); S.v1 = S.v1(:); S.v2 = S.v2(:);
    % retardo: instante en que T1 empieza a subir
    iu = find(S.v1 > mean(S.v1(1:100)) + 0.03, 1);
    tini(k) = S.t(iu) - S.t(1);
    % niveles filtrados y decimados
    l1  = movmean(cal1(S.v1), wfil);
    l2  = movmean(cal2(S.v2), wfil);
    idx = 1:dec:numel(S.t);
    tt  = S.t(idx) - S.t(1);  l1 = l1(idx);  l2 = l2(idx);
    i0  = find(l1 > L1min, 1);
    fin = numel(tt) - 5;
    D(k).Vp = ens{k,2};
    D(k).t  = tt(i0:fin) - tt(i0);
    D(k).L1 = l1(i0:fin);
    D(k).L2 = l2(i0:fin);
end
th = median(tini);
fprintf('\nInicio de subida de T1 por ensayo [s]: %s -> th = %.2f s\n', mat2str(tini',3), th);

% p = [b Vdz a1 a2 a3]
p0  = [0.25 1.4 0.38 0.36 0.32];
lb  = [0.05 0   0.10 0.10 0.10];
ub  = [1.00 4   1.00 1.00 1.00];
% fminsearch sin restricciones: se optimiza en variable acotada (seno)
toP = @(z) lb + (ub-lb).*(sin(z)+1)/2;
toZ = @(p) asin(2*(p-lb)./(ub-lb) - 1);
J   = @(z) costo(toP(z), D);
opt = optimset('MaxFunEvals',3000,'MaxIter',3000,'TolX',1e-7,'TolFun',1e-7,'Display','off');
z   = toZ(p0);
for r = 1:3                              % reinicios para asegurar convergencia
    z = fminsearch(J, z, opt);
end
p = toP(z);
b = p(1); Vdz = p(2); a1 = p(3); a2 = p(4); a3 = p(5);
At = pi*4.445^2/4;
fprintf('\nModelo identificado:\n');
fprintf('  b = %.4f  (Kp = %.3f cm^3/(s*V))\n', b, b*At);
fprintf('  Vdz = %.3f V\n', Vdz);
fprintf('  a1 = %.4f, a2 = %.4f, a3 = %.4f\n', a1, a2, a3);

%% ---------------- 4) Validacion ----------------
figure('Name','Validacion modelo identificado (tramo L1 > L1min)');
for k = 1:nE
    [s1,s2] = simplanta(p, D(k).Vp, D(k).t, D(k).L1(1), D(k).L2(1));
    e1 = sqrt(mean((s1-D(k).L1).^2));  e2 = sqrt(mean((s2-D(k).L2).^2));
    fprintf('  %4.1f V: RMS L1 = %.2f cm, L2 = %.2f cm\n', D(k).Vp, e1, e2);
    subplot(nE,1,k);
    plot(D(k).t, D(k).L1, 'b', D(k).t, s1, 'b--', ...
         D(k).t, D(k).L2, 'r', D(k).t, s2, 'r--'); grid on;
    ylabel('cm'); title(sprintf('V_p = %.1f V', D(k).Vp));
    if k == 1, legend('L1 medido','L1 modelo','L2 medido','L2 modelo','Location','southeast'); end
end
xlabel('t [s] (desde L1 = L1min)');

%% ---------------- 5) Linealizacion en L2 = L2op ----------------
L2op = 15;
L1op = (a3/a2)^2 * L2op;
Vop  = Vdz + a1*sqrt(L1op)/b;
A = [-a1/(2*sqrt(L1op)),            0;
      a2/(2*sqrt(L1op)), -a3/(2*sqrt(L2op))];
B = [b; 0];  C = [0 1];
tau1 = 2*sqrt(L1op)/a1;  tau2 = 2*sqrt(L2op)/a3;
Kdc  = b*a2*2*sqrt(L2op)/(a1*a3);
fprintf('\nPunto de operacion: L2 = %.1f cm -> L1 = %.2f cm, V = %.2f V\n', L2op, L1op, Vop);
fprintf('FT: L2/V = %.3f*exp(-%.2fs) / ((%.2fs+1)(%.2fs+1))\n', Kdc, th, tau1, tau2);

save('planta_identificada.mat','b','Vdz','a1','a2','a3','th','p1','p2','v10','v20', ...
     'L2op','L1op','Vop','A','B','C','tau1','tau2','Kdc');

%% ---------------- funciones locales ----------------
function J = costo(p, D)
    J = 0;
    for k = 1:numel(D)
        [s1,s2] = simplanta(p, D(k).Vp, D(k).t, D(k).L1(1), D(k).L2(1));
        J = J + sum((s1-D(k).L1).^2) + sum((s2-D(k).L2).^2);
    end
end

function [L1,L2] = simplanta(p, Vp, t, x1, x2)
    b = p(1); Vdz = p(2); a1 = p(3); a2 = p(4); a3 = p(5);
    dt = t(2) - t(1);  n = numel(t);
    L1 = zeros(n,1); L2 = zeros(n,1);
    u  = b*max(Vp - Vdz, 0);
    for i = 1:n
        L1(i) = x1; L2(i) = x2;
        q  = a2*sqrt(max(x1,0));
        x1 = max(x1 + dt*(u - a1*sqrt(max(x1,0))), 0);
        x2 = max(x2 + dt*(q - a3*sqrt(max(x2,0))), 0);
    end
end
