function guardar_corrida(nombre, notas)
%GUARDAR_CORRIDA  Guarda el registro del scope LOG (variable lq_log) en RUN_<nombre>.mat
%
% Uso (despues de Stop, antes del siguiente Run):
%   guardar_corrida('lqr_sinpert', 'valvula cerrada | regla T2: 110s=..,190s=.. | ajuste T2=3.41')
%
% Variables guardadas (mismo formato que los RUN_*.mat del backstepping):
%   t [s], r [cm] (referencia tras el gobernador), h1, h2 [cm] (niveles filtrados
%   y calibrados), V [V] (tension aplicada a la bomba), Vcmd [V] (orden antes de
%   los limites), xi [cm*s] (solo LQI; NaN en LQR), controlador, notas, fecha

if nargin < 2, notas = ''; end
if ~isempty(strfind(notas, '..'))
    warning('Las notas aun tienen "..": completa las lecturas de regla antes de guardar.');
end

if evalin('base', 'exist(''lq_log'',''var'')')
    S = evalin('base', 'lq_log');
elseif evalin('base', 'exist(''out'',''var'')')
    S = evalin('base', 'out.lq_log');
else
    error('No encuentro lq_log. Revisa el registro del scope LOG (Run -> Stop -> esperar 5 s).');
end
if isempty(S.time) || numel(S.time) < 2
    error(['lq_log esta vacio. Causa habitual: el modelo abierto no coincide con el compilado ' ...
           '(Checksum TARGET_DATA_MAP). Borrar compilados, Ctrl+B, Connect, Run.']);
end

t  = S.time(:);
X  = S.signals.values;
r  = X(:,1);  h1 = X(:,2);  h2 = X(:,3);  V = X(:,4);  Vcmd = X(:,5);
if size(X,2) >= 6, xi = X(:,6); controlador = 'LQI'; else, xi = nan(size(t)); controlador = 'LQR'; end
fecha = datestr(now, 'yyyy-mm-dd HH:MM:SS');

archivo = ['RUN_' nombre '.mat'];
if exist(archivo, 'file')
    error('%s ya existe. Usa otro nombre para no sobrescribir.', archivo);
end
save(archivo, 't', 'r', 'h1', 'h2', 'V', 'Vcmd', 'xi', 'controlador', 'notas', 'fecha');

m = t >= t(end) - 15;
fprintf('Guardado %s  (%s, %.1f s, %d muestras)\n', fullfile(pwd, archivo), controlador, t(end)-t(1), numel(t));
fprintf('  L1 max %.2f cm | ultimos 15 s: r %.2f, h2 %.2f cm (error %+.3f cm), V %.2f +- %.2f V\n', ...
        max(h1), mean(r(m)), mean(h2(m)), mean(h2(m) - r(m)), mean(V(m)), std(V(m)));
fprintf('  V = 12 V: %.2f %% | V = 0 V: %.2f %%\n', 100*mean(V >= 11.99), 100*mean(V <= 0.01));
end
