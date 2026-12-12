function guardar_corrida(nombre, notas)
% guardar_corrida('nombre','notas')
% Ejecutar DESPUES de Stop. Guarda la corrida en RUN_<nombre>.mat con:
% t, r, h1, h2, V (tension aplicada), Vcmd (orden antes del limite), z0 (integral), z0dot
% (entrada del integrador; 0 = congelado por anti-windup), notas, fecha.
% Compatible con el v1m (si no hay scope de z0, z0 = z0dot = []).
% Un Run nuevo sobrescribe los datos de los scopes: guardar antes.

if nargin < 2, notas = ''; end

if evalin('base','exist(''Tank2leveltrackingcm01'',''var'')') && ~isempty(evalin('base','Tank2leveltrackingcm01.time'))
    MV = evalin('base','MotorVoltaje01');
    T2 = evalin('base','Tank2leveltrackingcm01');
    T1 = evalin('base','Tank1level0');
    if evalin('base','exist(''Integralz0'',''var'')')
        Z0 = evalin('base','Integralz0');
    else
        Z0 = [];
    end
else
    error('Los scopes estan vacios: no se registraron datos. Revisar Ctrl+B / Connect y repetir la corrida.');
end

t    = T2.time;
r    = T2.signals.values(:,1);
h2   = T2.signals.values(:,2);
if numel(T1.time) >= 2
    h1 = interp1(T1.time, T1.signals.values(:,1), t);
else
    h1 = nan(size(t));
    warning('El scope de T1 tiene %d muestras: h1 se guarda como NaN.', numel(T1.time));
end
V    = interp1(MV.time, MV.signals.values(:,1), t);
Vcmd = interp1(MV.time, MV.signals.values(:,2), t);   % orden del controlador antes del limite anti-rebose
if isempty(Z0)
    z0 = [];  z0dot = [];
else
    if numel(Z0.time) >= 2
        z0    = interp1(Z0.time, Z0.signals.values(:,1), t);
        z0dot = interp1(Z0.time, Z0.signals.values(:,2), t);
    else
        z0 = nan(size(t)); z0dot = nan(size(t));
        warning('El scope Integral z0 tiene %d muestras: z0 se guarda como NaN.', numel(Z0.time));
    end
end
fecha = datestr(now);

archivo = ['RUN_' nombre '.mat'];
if exist(archivo,'file')
    error('%s ya existe. Usar otro nombre para no sobrescribir.', archivo);
end
save(archivo,'t','r','h1','h2','V','Vcmd','z0','z0dot','notas','fecha');

m = t >= t(end) - 20;
fprintf('Guardado %s  (%.0f s, %d muestras)\n', archivo, t(end), numel(t));
fprintf('  L1 max = %.1f cm | L2 max = %.1f cm\n', max(h1,[],'omitnan'), max(h2));
fprintf('  ultimos 20 s: error medio = %+.2f cm, std V = %.2f V\n', ...
        mean(h2(m) - r(m)), std(V(m)));
if ~isempty(z0)
    fprintf('  z0 final = %+.2f cm*s | anti-windup activo %.1f %% del tiempo\n', ...
            z0(end), 100*mean(z0dot == 0 & abs(h2 - r) > 1e-3));
end
end
