function M = metricas_corrida(S)
% METRICAS_CORRIDA  Indices de desempeno con las MISMAS ventanas fijas que analizar_corrida.m
% (sin figuras ni impresion). S: struct o nombre de un RUN_*.mat (real o simulado).
%   arranque : tiempo hasta h2 >= 14,7 cm; L1 max en 0-120 s
%   error    : media de (h2 - r) en los 15 s previos a 120, 200, 280 y 360 s
%   escalones: 120 s (15->17), 200 s (17->13), 280 s (13->15); sobrepico y ts(+-0,3 cm) en 75 s
%   tension  : media, desviacion y variacion total en 300-355 s; % de muestras en 0 V y 12 V
if ischar(S), S = load(S); end
t = S.t(:) - S.t(1);  r = S.r(:);  h1 = S.h1(:);  h2 = S.h2(:);  V = S.V(:);

i = find(h2 >= 14.7, 1);  if isempty(i), M.t_arr = NaN; else, M.t_arr = t(i); end
M.L1max_arr = max(h1(t < 120));
M.L1max = max(h1);

tf = [120 200 280 360];  M.err = nan(1,4);
for j = 1:4
    m = t > tf(j) - 15 & t < tf(j);
    if any(m), M.err(j) = mean(h2(m) - r(m)); end
end
M.err_abs = mean(abs(M.err));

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
end
