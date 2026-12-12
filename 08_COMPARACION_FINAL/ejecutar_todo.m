%% ejecutar_todo.m — Corre TODA la comparacion final (MATLAB R2018a, sin toolboxes)
% 1) validar_gemelo : gemelo vs corridas reales (BS v1m, BSI, LQR, LQI)
% 2) campana_final  : 5 controladores x 5 escenarios (incluye BS-RBF)
% Genera tablas/*.tex, figuras/*.png, resultados/*.mat y registro_ejecucion.txt.
% Ejecutar desde esta carpeta (08_COMPARACION_FINAL), dentro de la carpeta principal del proyecto.
clear; close all; clc;
cd(fileparts(mfilename('fullpath')));
if exist('registro_ejecucion.txt','file'), delete('registro_ejecucion.txt'); end
diary('registro_ejecucion.txt');
fprintf('Inicio: %s | MATLAB %s\n', datestr(now), version);
t0 = tic;
try
    validar_gemelo;
    campana_final;
    fprintf('\nTODO OK en %.1f min. Revisar las comprobaciones (todas deben decir OK).\n', toc(t0)/60);
catch err
    fprintf(2, '\nERROR: %s\n', getReport(err, 'extended', 'hyperlinks', 'off'));
end
diary off;
