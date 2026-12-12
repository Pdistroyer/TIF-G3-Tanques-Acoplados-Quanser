# Ensayo en planta — LQR (`04_LQR`)

## Archivos
| Archivo | Qué es |
|---|---|
| `coupled_tanks_lqr.mdl` | Modelo QUARC (Q2-USB). 6 secciones: 1 Referencia + gobernador · 2 Medición (calibración + ajuste de cero) · 3 Ley LQR + filtro τv · 4 Anti-rebose, saturación 0–12 V, corte L1 ≥ 26 cm · 5 Salida 1/Kamp → AO0 · 6 Registro. Señales por Goto/From. El PostLoadFcn hace `cd` a la carpeta y ejecuta `parametros_lqr`. **Sin perturbación programada** (igual que BSI V3). |
| `parametros_lqr.m` | Pesos de Bryson Q = diag(0,04; 1), R = 1/9 → K = [0,923 2,153], N̄ = 3,040, polos −0,171 ± 0,120j. Gobernador, anti-rebose, programa 15→17→13→15, **dL2_cero = 1,40** (último medido; medir antes de cada corrida) |
| `parametros_planta.m` | Planta identificada (la misma de todos los controladores) |
| `lqr_base.m` | `lqr()` si existe el Control Toolbox; si no, Riccati con MATLAB base |
| `guardar_corrida.m` | `guardar_corrida('nombre','notas')` → `RUN_nombre.mat` con t, r, h1, h2, V, Vcmd, xi (NaN), controlador, notas, fecha |

Ley: `V = Vop + N̄·(r − L2op) − K1·(L1 − L1op) − K2·(L2 − L2op)` (sin integral: con error de modelo deja error permanente; es el "antes" del LQI).

## Protocolo
1. MATLAB:
   ```matlab
   bdclose all; clear all;
   cd('D:\TANQUES_SIMULINK_2025\OLIVA\04_LQR')
   delete *.rt-win64; delete *.slxc;
   which -all coupled_tanks_lqr        % una sola ruta
   open_system('coupled_tanks_lqr')    % imprime b = 0.2585 y K
   ```
   → **Ctrl+B**.
2. Checklist del §3 del CONTEXTO (orificio mediano, Out2 tapada, válvula cerrada, VoltPAQ ×3, depósito lleno). **Cero de T2**: con nivel quieto, `dL2_cero = actual + (regla − scope)` en `parametros_lqr.m` → ejecutar el script → Ctrl+B (o Ctrl+D en modo externo: es un Constant).
3. Prueba de 30 s: Connect → Run → Stop → esperar 5 s → `size(lq_log.time)` ≈ 15000 filas.
4. **Corrida A** (válvula cerrada): desde vacío, Stop a ~370 s; regla T2 a 110/190/270/350 s →
   `guardar_corrida('lqr_sinpert','valvula cerrada | regla T2: 110s=.., 190s=.., 270s=.., 350s=.. | ajuste T2=..')`
5. **Corrida B** (válvula a 45°, misma marca que `RUN_v1m_valv45_prog` y BSI): abrir a 150 s, cerrar a 380 s, Stop a ~450 s; regla a 190/270/350/440 s →
   `guardar_corrida('lqr_valv45','valvula 45 marcada, abre 150 cierra 380 | regla T2: .. | ajuste T2=..')`
6. Análisis: `analizar_corrida('RUN_lqr_sinpert.mat')`, `analizar_corrida('RUN_lqr_valv45.mat',[150 380])` (en `06_SIM_LQ`).

**Seguridad:** Stop si L1 > 26 cm, si V queda en 12 V > 30 s o si hay oscilación creciente. Run nuevo sobrescribe `lq_log`: guardar siempre después de Stop. Si los scopes salen vacíos: error de checksum → borrar `.rt-win64`, `.slxc`, `slprj`, `*_quarc_win64`, Ctrl+B, Connect.

## Esperado (gemelo, ruido 0,03 cm)
| Índice | Planta nominal | b −10 %, a3 +8 % |
|---|---|---|
| Arranque hasta 14,7 cm | 80 s | 136 s |
| L1 máx | 14,4 cm | 15,5 cm |
| Error permanente | 0,00 cm | **−0,78 a −0,98 cm** |
| Sobrepico / ts (±0,3) | ≤ 0,01 cm / 27–35 s | 0,79 cm / no entra |
| −2 V en la bomba | −0,66 cm fijo | −1,51 cm fijo |
| V en régimen | std 0,07 V, sin saturar | std 0,08 V |

En planta real (b y a3 ya identificados) se espera un error permanente pequeño pero no nulo (error de modelo + deriva del cero de T2). Con la válvula abierta: error fijo (no hay integral).
