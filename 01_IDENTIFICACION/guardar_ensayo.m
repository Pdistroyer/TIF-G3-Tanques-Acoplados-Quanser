function guardar_ensayo(nombre, notas)
%GUARDAR_ENSAYO  Guarda el registro de ct_openloop en ID_<nombre>.mat
%
% Uso (despues de detener el modelo):
%   guardar_ensayo('vacio_offset')
%   guardar_ensayo('equilibrio_6V', 'regla: L1=12.4 cm, L2=13.0 cm')
%
% Variables guardadas:
%   t  [s], v1, v2 [V crudos de los sensores T1 y T2], Vp [V en la bomba],
%   notas (texto libre: lecturas de regla, orificios, etc.), fecha

if nargin < 2, notas = ''; end

if evalin('base', 'exist(''ol_raw'',''var'')')
    S = evalin('base', 'ol_raw');
elseif evalin('base', 'exist(''out'',''var'')')
    S = evalin('base', 'out.ol_raw');
else
    error('No encuentro ol_raw. Revisa el registro del scope LOG_raw.');
end

t  = S.time(:);
X  = S.signals.values;
v1 = X(:,1);  v2 = X(:,2);  Vp = X(:,3);
fecha = datestr(now, 'yyyy-mm-dd HH:MM:SS');

archivo = ['ID_' nombre '.mat'];
if exist(archivo, 'file')
    error('%s ya existe. Usa otro nombre para no sobrescribir.', archivo);
end
save(archivo, 't', 'v1', 'v2', 'Vp', 'notas', 'fecha');

fprintf('Guardado %s  (%.1f s, %d muestras)\n', fullfile(pwd, archivo), t(end)-t(1), numel(t));
fprintf('  v1: media %.4f V  std %.4f V\n', mean(v1), std(v1));
fprintf('  v2: media %.4f V  std %.4f V\n', mean(v2), std(v2));
fprintf('  Vp: media %.2f V\n', mean(Vp));
end
