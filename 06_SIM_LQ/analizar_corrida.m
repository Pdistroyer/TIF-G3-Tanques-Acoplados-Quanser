function M = analizar_corrida(archivo, tvalv)
%ANALIZAR_CORRIDA  Indices de desempeno de un RUN_*.mat (LQR, LQI, BS v1m o BSI)
%
%   M = analizar_corrida('RUN_lqr_sinpert.mat')
%   M = analizar_corrida('RUN_lqi_valv45.mat', [150 380])   % tiempos de abrir/cerrar valvula
%
% Ventanas FIJAS (decirlas en la exposicion):
%   arranque   : tiempo hasta h2 >= 14,7 cm; L1 max en 0-120 s
%   error reg. : media de (h2 - r) en los 15 s previos a 120, 200, 280 y 360 s
%   escalones  : 120 s (15->17), 200 s (17->13), 280 s (13->15); sobrepico y
%                ts (+-0,3 cm) dentro de 75 s
%   tension    : media, desviacion y variacion total TV = sum|dV|/T en 300-355 s
%                (V a 0,002 s, sin decimar); % de muestras en 0 V y en 12 V
%   valvula    : error pico entre abrir y cerrar+60 s; error medio en los 30 s
%                previos a cerrar
% Nota: h2 es la lectura del SENSOR (con el ajuste de cero); el error real depende
% de que el ajuste de cero T2 coincida con la regla.

if nargin < 2, tvalv = []; end
S = load(archivo);
t = S.t(:) - S.t(1);  r = S.r(:);  h1 = S.h1(:);  h2 = S.h2(:);  V = S.V(:);
M.archivo = archivo;
if isfield(S, 'controlador'), M.controlador = S.controlador; else, M.controlador = '?'; end

i = find(h2 >= 14.7, 1);  if isempty(i), M.t_arr = NaN; else, M.t_arr = t(i); end
M.L1max_arr = max(h1(t < 120));
M.L1max = max(h1);

tf = [120 200 280 360];  M.err = nan(1,4);
for j = 1:4
    m = t > tf(j) - 15 & t < tf(j);
    if any(m), M.err(j) = mean(h2(m) - r(m)); end
end

pasos = [120 17 15; 200 13 17; 280 15 13];
M.os = nan(1,3);  M.ts = nan(1,3);
for j = 1:3
    m = t >= pasos(j,1) & t < pasos(j,1) + 75;
    if nnz(m) < 10, continue; end
    tm = t(m);  y = h2(m);  s = sign(pasos(j,2) - pasos(j,3));
    M.os(j) = max(0, max(s*(y - pasos(j,2))));
    ib = find(abs(y - pasos(j,2)) > 0.3, 1, 'last');
    if isempty(ib), M.ts(j) = 0; elseif ib == numel(y), M.ts(j) = Inf; else, M.ts(j) = tm(ib) - pasos(j,1); end
end

m = t > 300 & t < 355;
if any(m)
    M.Vmean = mean(V(m));  M.Vstd = std(V(m));
    M.TV = sum(abs(diff(V(m)))) / (t(find(m,1,'last')) - t(find(m,1)));
else
    M.Vmean = NaN; M.Vstd = NaN; M.TV = NaN;
end
M.sat0  = 100*mean(V <= 0.01);
M.sat12 = 100*mean(V >= 11.99);

if ~isempty(tvalv)
    m = t >= tvalv(1) & t < tvalv(2) + 60;
    [~, k] = max(abs(h2(m) - r(m)));  e = h2(m) - r(m);  M.valv_pk = e(k);
    m = t > tvalv(2) - 30 & t < tvalv(2);  M.valv_err = mean(h2(m) - r(m));
    m = t >= tvalv(1) & t < tvalv(2);      M.valv_t12 = sum(V(m) >= 11.99)*mean(diff(t));
end

fprintf('\n== %s (%s) ==\n', archivo, M.controlador);
fprintf('Arranque hasta 14,7 cm: %.1f s | L1 max arranque %.2f cm (total %.2f cm)\n', M.t_arr, M.L1max_arr, M.L1max);
fprintf('Error en regimen (sensor) antes de 120/200/280/360 s: %s cm\n', mat2str(round(100*M.err)/100));
fprintf('Sobrepico escalones: %s cm | ts(+-0,3): %s s\n', mat2str(round(100*M.os)/100), mat2str(round(10*M.ts)/10));
fprintf('V 300-355 s: %.2f +- %.3f V, TV %.2f V/s | V=0: %.2f %%, V=12: %.2f %%\n', M.Vmean, M.Vstd, M.TV, M.sat0, M.sat12);
if ~isempty(tvalv)
    fprintf('Valvula %g-%g s: error pico %+.2f cm, error medio antes de cerrar %+.3f cm, V=12 V durante %.1f s\n', ...
            tvalv(1), tvalv(2), M.valv_pk, M.valv_err, M.valv_t12);
end

figure('Name', archivo, 'Color', 'w');
subplot(2,1,1); plot(t, r, 'k--', t, h2, 'r', t, h1, 'b'); grid on; ylabel('cm');
legend('r', 'h2 (T2)', 'h1 (T1)', 'Location', 'southeast'); title(strrep(archivo, '_', '\_'));
if ~isempty(tvalv), hold on; yl = ylim; plot([tvalv; tvalv], [yl' yl'], 'g:'); end
subplot(2,1,2);
if isfield(S, 'Vcmd'), plot(t, S.Vcmd(:), 'Color', [0.6 0.6 0.6]); hold on; end
plot(t, V, 'm'); grid on; ylabel('V'); xlabel('t [s]'); ylim([0 12.5]);
end
