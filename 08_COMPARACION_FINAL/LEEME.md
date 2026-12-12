# 08_COMPARACION_FINAL — Validación del gemelo y comparación final (5 controladores)

## Cómo correrlo (MATLAB R2018a, sin toolboxes extra)
1. Debe estar dentro de la carpeta principal del proyecto (al lado de 02_BS, 03_BSI, 04_LQR, 05_LQI),
   porque la validación lee las corridas reales `../02_BS/RUN_v1m_2.mat`, `../03_BSI/RUN_int_sinpert.mat`,
   `../04_LQR/RUN_lqr_*.mat` y `../05_LQI/RUN_lqi_*.mat`.
2. En MATLAB, entrar a la carpeta y ejecutar:
   ```matlab
   ejecutar_todo
   ```
   Tarda unos minutos (31 simulaciones de 370 s con paso de 0,002 s).
3. Revisar el final de `registro_ejecucion.txt`: la sección **Comprobaciones** debe decir **OK** en todas las líneas.
   Si alguna dice REVISAR TEXTO, la frase correspondiente del LaTeX no coincide con los números y hay que ajustarla.

## Qué genera
| Carpeta | Archivo | Uso |
|---|---|---|
| `tablas/` | `tab_validacion_informe.tex`, `tab_validacion_paper.tex` | Gemelo frente a planta real |
| `tablas/` | `tab_campana_informe.tex` (longtable), `tab_campana_paper.tex`, `tab_catalogo.tex` | Comparación final |
| `tablas/` | `macros_validacion.tex`, `macros_campana.tex` | Números que usa el texto (\eRBFCat, \valMaxDiff, ...) |
| `figuras/` | `fig_validacion.png`, `fig_catalogo.png`, `fig_bomba80.png`, `fig_rbf_aprendizaje.png` | Figuras (300 dpi) |
| `resultados/` | `validacion.mat`, `campana.mat`, `campana_senales.mat` | Datos |

## Pasarlo al informe y al paper
1. Copiar `tablas/` y `figuras/` junto al `.tex` principal (del informe y del paper).
2. En el preámbulo:
   ```latex
   \usepackage{graphicx,amsmath,longtable}   % longtable solo en el informe
   \input{tablas/macros_validacion}
   \input{tablas/macros_campana}
   ```
3. Informe: `\input{seccion_informe}` (copiado de `latex/`) en Resultados, antes de las Conclusiones.
   Paper: `\input{seccion_paper}` en Resultados.
4. Compilar dos veces (referencias).

## Archivos
| Archivo | Función |
|---|---|
| `parametros_comparacion.m` | Planta identificada, catálogo, ganancias de los 5 controladores y escenarios |
| `simular_gemelo.m` | Gemelo + BS v1m / BSI / LQR / LQI / BS-RBF (mismas leyes que los .mdl de QUARC) |
| `metricas_corrida.m` | Índices con las mismas ventanas que `analizar_corrida.m` (sirve para RUN reales y simulados) |
| `validar_gemelo.m` | Simula los 4 controladores ensayados y los compara con los RUN reales |
| `campana_final.m` | 5 controladores x 5 escenarios, tablas, macros, figuras y comprobaciones |
| `fmt_num.m`, `diezmar.m` | Utilidades |
| `latex/seccion_informe.tex`, `latex/seccion_paper.tex` | Texto listo para insertar |

## Escenarios
Planta sana · bomba al 80 % · controlador con parámetros de catálogo (incertidumbre paramétrica) ·
catálogo + bomba 80 % · retardo 0,6 s + ruido 0,1 cm. La planta simulada es siempre la identificada.
