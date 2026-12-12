%% campana_final.m — Comparacion final en el gemelo: 5 controladores x 5 escenarios
% BS v1m, BSI, LQR, LQI y BS-RBF (IA) con el experimento estandar.
% Escenarios: planta sana, bomba al 80 %, modelo de catalogo, catalogo + bomba 80 %,
% retardo 0,6 s + ruido 0,1 cm. El modelo del CONTROLADOR cambia; la planta es siempre
% la identificada (gemelo validado con validar_gemelo.m).
% Salidas: tablas/tab_campana_informe.tex, tablas/tab_campana_paper.tex,
%          tablas/tab_catalogo.tex, tablas/macros_campana.tex,
%          figuras/fig_catalogo.png, fig_bomba80.png, fig_rbf_aprendizaje.png, resultados/campana.mat
P = parametros_comparacion();
if ~exist('tablas','dir'), mkdir tablas; end
if ~exist('figuras','dir'), mkdir figuras; end
if ~exist('resultados','dir'), mkdir resultados; end
nc = numel(P.ctrl);  ne = numel(P.esc);
R = cell(nc, ne);  Mt = cell(nc, ne);
for e = 1:ne
    for c = 1:nc
        tic;
        S = simular_gemelo(P.ctrl{c}, P.esc(e), P);
        Mt{c,e} = metricas_corrida(S);  R{c,e} = diezmar(S, 10);   % metricas a 0,002 s; senales guardadas a 0,02 s
        fprintf('%-12s %-4s | err %s cm | ts %s s | L1max %.1f | sV %.3f  (%.1f s)\n', P.esc(e).clave, P.ctrl{c}, ...
            mat2str(round(100*Mt{c,e}.err)/100), mat2str(round(Mt{c,e}.ts)), Mt{c,e}.L1max, Mt{c,e}.Vstd, toc);
    end
end

%% Tabla compacta: error medio |e| por escenario (paper e informe)
f = fopen(fullfile('tablas','tab_campana_paper.tex'),'w');
fprintf(f,'%% Generado por campana_final.m (%s)\n', datestr(now));
fprintf(f,'\\begin{table}[!t]\n\\centering\n\\caption{Error en r\\''egimen medio $\\overline{|e|}$ [cm] en el gemelo digital}\n\\label{tab:campana}\n\\footnotesize\n\\setlength{\\tabcolsep}{3pt}\n');
fprintf(f,'\\resizebox{\\columnwidth}{!}{%%\n\\begin{tabular}{l%s}\n\\hline\n', repmat('c',1,ne));
fprintf(f,'Controlador & %s \\\\\n\\hline\n', strjoin({'Sana','Bomba 80\,\%','Cat\''alogo','Cat.+bomba','Ret.+ruido'}, ' & '));
for c = 1:nc
    v = cellfun(@(M) M.err_abs, Mt(c,:));
    fprintf(f,'%s & %s \\\\\n', P.ctrl_nom{c}, strjoin(arrayfun(@(x) fmt_num(x,2), v, 'UniformOutput', false), ' & '));
end
fprintf(f,'\\hline\n\\end{tabular}}\n\\end{table}\n');  fclose(f);

%% Tabla detallada (informe)
f = fopen(fullfile('tablas','tab_campana_informe.tex'),'w');
fprintf(f,'%% Generado por campana_final.m (%s)\n', datestr(now));
fprintf(f,'{\\small\\setlength{\\tabcolsep}{4pt}\n\\begin{longtable}{lcccccc}\n\\caption{Comparaci\\''on final en el gemelo digital: cinco controladores en cinco escenarios (experimento est\\''andar 15--17--13--15~cm).}\\label{tab:campana_detalle}\\\\\n\\hline\n');
fprintf(f,'Controlador & $e_{15}$ & $e_{17}$ & $e_{13}$ & $e_{15}$ & $M_p$ m\\''ax & $t_s$ m\\''ax \\\\\n & [cm] & [cm] & [cm] & [cm] & [cm] & [s] \\\\\n\\hline\n\\endhead\n');
for e = 1:ne
    fprintf(f,'\\multicolumn{7}{l}{\\textbf{%s}} \\\\\n', P.esc(e).nombre);
    for c = 1:nc
        M = Mt{c,e};
        es = strjoin(arrayfun(@(x) fmt_num(x,2,true), M.err, 'UniformOutput', false), ' & ');
        fprintf(f,'%s & %s & %s & %s \\\\\n', P.ctrl_nom{c}, es, fmt_num(max(M.os),2), fmt_num(max(M.ts),0));
    end
    fprintf(f,'\\hline\n');
end
fprintf(f,'\\end{longtable}}\n');  fclose(f);

%% Tabla del escenario de catalogo (caso central de la problematica)
ec = find(strcmp({P.esc.clave},'catalogo'));
f = fopen(fullfile('tablas','tab_catalogo.tex'),'w');
fprintf(f,'%% Generado por campana_final.m (%s)\n', datestr(now));
fprintf(f,'\\begin{table}[!t]\n\\centering\n\\caption{Controladores dise\\~nados con el modelo de cat\\''alogo aplicados a la planta identificada (gemelo)}\n\\label{tab:catalogo}\n\\footnotesize\n\\setlength{\\tabcolsep}{3pt}\n');
fprintf(f,'\\begin{tabular}{lcccc}\n\\hline\n');
fprintf(f,'Controlador & $\\overline{|e|}$ [cm] & $M_p$ [cm] & $t_s$ [s] & $\\sigma_V$ [V] \\\\\n\\hline\n');
for c = 1:nc
    M = Mt{c,ec};
    fprintf(f,'%s & %s & %s & %s & %s \\\\\n', P.ctrl_nom{c}, fmt_num(M.err_abs,2), fmt_num(max(M.os),2), fmt_num(max(M.ts),0), fmt_num(M.Vstd,2));
end
fprintf(f,'\\hline\n\\end{tabular}\n\\end{table}\n');  fclose(f);

%% Mapa aprendido por la red (catalogo): d2 frente al error de modelo verdadero
Sc = R{strcmp(P.ctrl,'RBF'), ec};
D2 = (P.ID.a2 - P.CAT.a2)*sqrt(max(Sc.h1,0)) - (P.ID.a3 - P.CAT.a3)*sqrt(max(Sc.h2,0));
niv = [15 17 13 15];  tf = [120 200 280 360];  d2n = nan(1,4);  D2n = nan(1,4);
for j = 1:4
    m = Sc.t > tf(j) - 15 & Sc.t < tf(j);
    d2n(j) = mean(Sc.d2(m));  D2n(j) = mean(D2(m));
end

%% Macros para el texto
corto = {P.esc.corto};
f = fopen(fullfile('tablas','macros_campana.tex'),'w');
fprintf(f,'%% Generado por campana_final.m (%s)\n', datestr(now));
for e = 1:ne
    for c = 1:nc
        fprintf(f,'\\newcommand{\\e%s%s}{%s}\n', P.ctrl{c}, corto{e}, fmt_num(Mt{c,e}.err_abs,2));
        fprintf(f,'\\newcommand{\\ts%s%s}{%s}\n', P.ctrl{c}, corto{e}, fmt_num(max(Mt{c,e}.ts),0));
        fprintf(f,'\\newcommand{\\sv%s%s}{%s}\n', P.ctrl{c}, corto{e}, fmt_num(Mt{c,e}.Vstd,2));
        fprintf(f,'\\newcommand{\\mp%s%s}{%s}\n', P.ctrl{c}, corto{e}, fmt_num(max(Mt{c,e}.os),2));
    end
end
fprintf(f,'\\newcommand{\\dosRBFquince}{%s}\n', fmt_num(d2n(4),3));
fprintf(f,'\\newcommand{\\dosRealquince}{%s}\n', fmt_num(D2n(4),3));
fclose(f);

%% Comprobaciones de las afirmaciones del texto (deben salir todas OK)
E = cellfun(@(M) M.err_abs, Mt);   iC = @(n) find(strcmp(P.ctrl,n));
chk = {
 'Catalogo: BS-RBF con menos error que BS v1m',  E(iC('RBF'),ec) < E(iC('BS'),ec)
 'Catalogo: BS-RBF con menos error que LQR',     E(iC('RBF'),ec) < E(iC('LQR'),ec)
 'Catalogo: BS-RBF con error < 0,1 cm',          E(iC('RBF'),ec) < 0.1
 'Bomba 80: BS-RBF con error < 0,1 cm',          E(iC('RBF'),strcmp({P.esc.clave},'bomba80')) < 0.1
 'Robustez: BS-RBF con error < 0,1 cm',          E(iC('RBF'),strcmp({P.esc.clave},'robustez')) < 0.1
 'Robustez: BS-RBF sigma_V < 1 V (sin oscilar)', Mt{iC('RBF'),strcmp({P.esc.clave},'robustez')}.Vstd < 1
 'Mapa: |d2 - Delta2| a 15 cm < 0,05 cm/s',      abs(d2n(4) - D2n(4)) < 0.05
 'Catalogo: LQR es el de mayor error',           E(iC('LQR'),ec) == max(E(:,ec))
 'Bomba 80: BS v1m con menos error que LQR',     E(iC('BS'),strcmp({P.esc.clave},'bomba80')) < E(iC('LQR'),strcmp({P.esc.clave},'bomba80'))
 'Catalogo: BSI y BS-RBF difieren < 0,05 cm',    abs(E(iC('RBF'),ec) - E(iC('BSI'),ec)) < 0.05 };
fprintf('\n=== Comprobaciones ===\n');
for k = 1:size(chk,1)
    if chk{k,2}, est = 'OK'; else, est = 'REVISAR TEXTO'; end
    fprintf('%-48s %s\n', chk{k,1}, est);
end
fprintf('Mapa a 15 cm: d2 = %.3f, Delta2 real = %.3f cm/s\n', d2n(4), D2n(4));

%% Figuras
col = lines(nc);
for escf = {'catalogo','bomba80'}
    e = find(strcmp({P.esc.clave}, escf{1}));
    fig = figure('Color','w','Position',[100 100 900 650]);
    subplot(2,1,1); hold on; grid on;
    for c = 1:nc, plot(R{c,e}.t, R{c,e}.h2 - R{c,e}.r, 'Color', col(c,:)); end
    ylim([-1.5 1.5]); xlim([60 370]); ylabel('L_2 - r [cm]');
    legend(P.ctrl_nom, 'Location','southeast');
    title(strrep(strrep(strrep(P.esc(e).nombre,'\,\%',' %'),'\''',''),'~',' '));
    subplot(2,1,2); hold on; grid on;
    for c = 1:nc, plot(R{c,e}.t, R{c,e}.V, 'Color', col(c,:)); end
    xlim([60 370]); ylabel('V [V]'); xlabel('t [s]');
    print(fig, fullfile('figuras',['fig_' escf{1}]), '-dpng', '-r300');
end
fig = figure('Color','w','Position',[100 100 900 600]);
subplot(2,1,1); q = Sc.t > 60;
plot(Sc.t(q), D2(q), 'k', Sc.t(q), Sc.d2(q), 'b'); grid on; ylabel('cm/s');
legend('\Delta_2 real (catalogo vs identificado)','d_2 = W_2^T\phi (red RBF)','Location','southeast');
title('BS-RBF: error de modelo aprendido en linea (modelo de catalogo)');
subplot(2,1,2); plot(Sc.t, Sc.W2); grid on; xlabel('t [s]'); ylabel('W_2');
legend(arrayfun(@(x) sprintf('c = %d cm', x), P.rbf_C, 'UniformOutput', false), 'Location','eastoutside');
print(fig, fullfile('figuras','fig_rbf_aprendizaje'), '-dpng', '-r300');

save(fullfile('resultados','campana.mat'), 'Mt', 'P', 'd2n', 'D2n', '-v7.3');
save(fullfile('resultados','campana_senales.mat'), 'R', '-v7.3');
