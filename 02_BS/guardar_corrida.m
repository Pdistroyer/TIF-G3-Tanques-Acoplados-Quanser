function guardar_corrida(nombre, notas)
% guardar_corrida('nombre','notas')
% Ejecutar DESPUES de Stop. Guarda la corrida del backstepping v1m en
% RUN_<nombre>.mat con: t, r, h1, h2, V (tension aplicada), pert (V), notas.
% Un Run nuevo sobrescribe los datos de los scopes: guardar antes.

if nargin < 2, notas = ''; end

if evalin('base','exist(''Tank2leveltrackingcm01'',''var'')')
    MV = evalin('base','MotorVoltaje01');
    T2 = evalin('base','Tank2leveltrackingcm01');
    T1 = evalin('base','Tank1level0');
elseif evalin('base','exist(''out'',''var'')')
    o  = evalin('base','out');
    MV = o.MotorVoltaje01;  T2 = o.Tank2leveltrackingcm01;  T1 = o.Tank1level0;
else
    error('No hay datos de los scopes en el Workspace. Hacer Run -> Stop primero.');
end

t    = T2.time;
r    = T2.signals.values(:,1);
h2   = T2.signals.values(:,2);
h1   = interp1(T1.time, T1.signals.values(:,1), t);
V    = interp1(MV.time, MV.signals.values(:,1), t);
pert = interp1(MV.time, MV.signals.values(:,2), t);
fecha = datestr(now);

archivo = ['RUN_' nombre '.mat'];
if exist(archivo,'file')
    error('%s ya existe. Usar otro nombre para no sobrescribir.', archivo);
end
save(archivo,'t','r','h1','h2','V','pert','notas','fecha');

m = t >= t(end) - 20;
fprintf('Guardado %s  (%.0f s, %d muestras)\n', archivo, t(end), numel(t));
fprintf('  L1 max = %.1f cm | L2 max = %.1f cm\n', max(h1), max(h2));
fprintf('  ultimos 20 s: error medio = %+.2f cm, std V = %.2f V\n', ...
        mean(h2(m) - r(m)), std(V(m)));
end
