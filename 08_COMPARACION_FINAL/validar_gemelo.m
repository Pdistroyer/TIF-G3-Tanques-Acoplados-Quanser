%% validar_gemelo.m — El gemelo digital frente a la planta real (4 controladores)
% Simula BS v1m, BSI, LQR y LQI con el experimento estandar y compara sus indices con los
% de las corridas REALES (mismas ventanas: metricas_corrida = analizar_corrida).
% Salidas: tablas/tab_validacion_informe.tex, tablas/tab_validacion_paper.tex,
%          tablas/macros_validacion.tex, figuras/fig_validacion.png, resultados/validacion.mat
P = parametros_comparacion();
if ~exist('tablas','dir'), mkdir tablas; end
if ~exist('figuras','dir'), mkdir figuras; end
if ~exist('resultados','dir'), mkdir resultados; end
raiz = fileparts(pwd);                       % carpeta principal del proyecto

casos = { % controlador  escenario   archivo real                                   etiqueta
  'BS',  'sana',    fullfile(raiz,'02_BS','RUN_v1m_2.mat'),          'BS v1m'
  'BSI', 'sana',    fullfile(raiz,'03_BSI','RUN_int_sinpert.mat'),   'BSI'
  'LQR', 'sana',    fullfile(raiz,'04_LQR','RUN_lqr_sinpert.mat'),   'LQR'
  'LQI', 'sana',    fullfile(raiz,'05_LQI','RUN_lqi_sinpert.mat'),   'LQI'
  'LQR', 'bomba80', fullfile(raiz,'04_LQR','RUN_lqr_bomba80.mat'),   'LQR'
  'LQI', 'bomba80', fullfile(raiz,'05_LQI','RUN_lqi_bomba80.mat'),   'LQI'};
claves = {P.esc.clave};
V = struct('ctrl',{},'esc',{},'etq',{},'Mr',{},'Ms',{},'Sr',{},'Ss',{});
for k = 1:size(casos,1)
    if ~exist(casos{k,3},'file')
        warning('No existe %s: se omite.', casos{k,3});  continue;
    end
    esc = P.esc(strcmp(claves, casos{k,2}));
    Sr = load(casos{k,3});
    Ss = simular_gemelo(casos{k,1}, esc, P);
    Ms = metricas_corrida(Ss);  Ss = diezmar(Ss, 10);
    V(end+1) = struct('ctrl',casos{k,1},'esc',casos{k,2},'etq',casos{k,4}, ...
        'Mr',metricas_corrida(Sr),'Ms',Ms,'Sr',Sr,'Ss',Ss); %#ok<SAGROW>
    fprintf('%-4s %-8s | error real %s | gemelo %s cm\n', casos{k,1}, casos{k,2}, ...
        mat2str(round(100*V(end).Mr.err)/100), mat2str(round(100*V(end).Ms.err)/100));
end

%% Tabla detallada (informe)
f = fopen(fullfile('tablas','tab_validacion_informe.tex'),'w');
fprintf(f,'%% Generado por validar_gemelo.m (%s)\n', datestr(now));
fprintf(f,'\\begin{table}[htbp]\n\\centering\n\\caption{Validaci\\''on del gemelo digital: corridas reales frente a simulaci\\''on con el mismo experimento (error medido en los 15~s previos a 120, 200, 280 y 360~s).}\n\\label{tab:validacion_gemelo}\n\\small\n');
fprintf(f,'\\resizebox{\\textwidth}{!}{%%\n\\begin{tabular}{llcccccc}\n\\hline\n');
fprintf(f,'Controlador & Escenario & Fuente & $e$ 15 / 17 / 13 / 15 cm [cm] & $t_s$ [s] & $L_{1,\\max}$ [cm] & $\\bar V$ [V] & $\\sigma_V$ [V] \\\\\n\\hline\n');
dmax = 0;
for k = 1:numel(V)
    escn = P.esc(strcmp(claves, V(k).esc)).nombre;
    for fuente = 1:2
        if fuente == 1, M = V(k).Mr; fn = 'Planta'; else, M = V(k).Ms; fn = 'Gemelo'; end
        e = strjoin(arrayfun(@(x) fmt_num(x,2,true), M.err, 'UniformOutput', false), ' / ');
        ts = strjoin(arrayfun(@(x) fmt_num(x,0), M.ts, 'UniformOutput', false), ' / ');
        if fuente == 1, c1 = V(k).etq; c2 = escn; else, c1 = ''; c2 = ''; end
        fprintf(f,'%s & %s & %s & %s & %s & %s & %s & %s \\\\\n', c1, c2, fn, e, ts, ...
            fmt_num(M.L1max,1), fmt_num(M.Vmean,2), fmt_num(M.Vstd,2));
    end
    fprintf(f,'\\hline\n');
    dmax = max(dmax, max(abs(V(k).Mr.err - V(k).Ms.err)));
end
fprintf(f,'\\end{tabular}}\n\\end{table}\n');  fclose(f);

%% Tabla compacta (paper)
f = fopen(fullfile('tablas','tab_validacion_paper.tex'),'w');
fprintf(f,'%% Generado por validar_gemelo.m (%s)\n', datestr(now));
fprintf(f,'\\begin{table}[!t]\n\\centering\n\\caption{Gemelo digital frente a la planta real}\n\\label{tab:validacion_gemelo}\n\\footnotesize\n');
fprintf(f,'\\resizebox{\\columnwidth}{!}{%%\n\\begin{tabular}{lccc}\n\\hline\n');
fprintf(f,'Caso & $\\overline{|e|}$ planta / gemelo [cm] & $\\max|\\Delta e|$ [cm] & $\\sigma_V$ planta / gemelo [V] \\\\\n\\hline\n');
for k = 1:numel(V)
    if strcmp(V(k).esc,'sana'), cs = V(k).etq; else, cs = [V(k).etq ', bomba 80\,\%']; end
    fprintf(f,'%s & %s / %s & %s & %s / %s \\\\\n', cs, fmt_num(V(k).Mr.err_abs,2), fmt_num(V(k).Ms.err_abs,2), ...
        fmt_num(max(abs(V(k).Mr.err - V(k).Ms.err)),2), fmt_num(V(k).Mr.Vstd,2), fmt_num(V(k).Ms.Vstd,2));
end
fprintf(f,'\\hline\n\\end{tabular}}\n\\end{table}\n');  fclose(f);

%% Macros
f = fopen(fullfile('tablas','macros_validacion.tex'),'w');
fprintf(f,'%% Generado por validar_gemelo.m (%s)\n', datestr(now));
fprintf(f,'\\newcommand{\\valMaxDiff}{%s}\n', fmt_num(dmax,2));
fprintf(f,'\\newcommand{\\valNcasos}{%d}\n', numel(V));
fclose(f);
fprintf('\nMaxima diferencia de error planta - gemelo: %.2f cm (%d casos)\n', dmax, numel(V));

%% Figura: L2 real vs gemelo (planta sana)
fig = figure('Color','w','Position',[100 100 900 600]);
ks = find(strcmp({V.esc},'sana'));
for j = 1:numel(ks)
    k = ks(j);  subplot(2,2,j);
    plot(V(k).Sr.t - V(k).Sr.t(1), V(k).Sr.h2, 'Color',[0.85 0.33 0.10]); hold on;
    plot(V(k).Ss.t, V(k).Ss.h2, 'b', V(k).Ss.t, V(k).Ss.r, 'k--'); grid on;
    title(V(k).etq); xlabel('t [s]'); ylabel('L_2 [cm]'); xlim([0 370]); ylim([0 19]);
    if j == 1, legend('Planta','Gemelo','r','Location','southeast'); end
end
print(fig, fullfile('figuras','fig_validacion'), '-dpng', '-r300');
Vres = rmfield(V, {'Sr','Ss'});  %#ok<NASGU>
save(fullfile('resultados','validacion.mat'), 'Vres', 'dmax');
