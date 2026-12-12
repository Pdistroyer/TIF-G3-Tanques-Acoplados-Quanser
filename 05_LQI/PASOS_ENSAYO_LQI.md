# Ensayo en planta — LQI (`05_LQI`)

## Archivos
| Archivo | Qué es |
|---|---|
| `coupled_tanks_lqi.mdl` | Modelo QUARC (Q2-USB). 6 secciones: 1 Referencia + gobernador · 2 Medición · 3 Integral con anti-windup + ley LQI + filtro τv · 4 Límites · 5 Salida · 6 Registro (`lq_log` = [r, L1, L2, V, Vcmd, xi]). PostLoadFcn → `parametros_lqi`. **Sin perturbación programada.** |
| `parametros_lqi.m` | Qa = diag(0,04; 1; q_i = 0,005), R = 1/9 → Ka = [1,156 3,533 −0,212], polos −0,164 ± 0,122j; −0,072. Anti-windup: z_int = 2 cm, ximax = 37,7 cm·s (\|Ki·xi\| ≤ 8 V). **dL2_cero = 1,40** (último medido; medir antes de cada corrida) |
| `parametros_planta.m`, `lqr_base.m`, `guardar_corrida.m` | Igual que en `04_LQR` |

Ley (2 GDL): `V = Vop + Nu·dr − K1·(L1 − L1op − Nx1·dr) − K2·(L2 − r) − Ki·xi`, `dr = r − L2op`, `xi = ∫(r − L2)dt`.
Anti-windup: integra solo si |r − L2| < 2 cm y se congela si la orden supera a la tensión aplicada (saturación o anti-rebose) y el error empuja en ese sentido (mismo criterio que el BSI).

## Protocolo
1. MATLAB:
   ```matlab
   bdclose all; clear all;
   cd('D:\TANQUES_SIMULINK_2025\OLIVA\05_LQI')
   delete *.rt-win64; delete *.slxc;
   which -all coupled_tanks_lqi
   open_system('coupled_tanks_lqi')    % imprime b = 0.2585 y Ka
   ```
   → **Ctrl+B**.
2. Checklist del §3 + cero de T2 (`dL2_cero` en `parametros_lqi.m` → ejecutar → Ctrl+B).
3. Prueba de 30 s: Connect → Run → Stop → 5 s → `size(lq_log.time)` ≈ 15000 × 1 y `size(lq_log.signals.values)` ≈ 15000 × 6.
4. **Corrida A** (válvula cerrada), Stop ~370 s, regla T2 a 110/190/270/350 s →
   `guardar_corrida('lqi_sinpert','valvula cerrada | regla T2: .. | ajuste T2=..')`
5. **Corrida B** (válvula 45°): abrir 150 s, cerrar 380 s, Stop ~450 s, regla 190/270/350/440 s →
   `guardar_corrida('lqi_valv45','valvula 45 marcada, abre 150 cierra 380 | regla T2: .. | ajuste T2=..')`
6. Análisis: `analizar_corrida('RUN_lqi_sinpert.mat')`, `analizar_corrida('RUN_lqi_valv45.mat',[150 380])`.

**Seguridad:** igual que LQR. Si xi oscila o crece sin parar: bajar `q_i` a 0,0025 → ejecutar → Ctrl+B. Mirar el scope "Integral xi": con la válvula abierta xi debe subir y quedarse en un valor nuevo (no pegarse en ±37,7).

## Esperado (gemelo, ruido 0,03 cm)
| Índice | Planta nominal | b −10 %, a3 +8 % |
|---|---|---|
| Arranque hasta 14,7 cm | 68 s | 70 s |
| L1 máx | 15,5 cm | 17,5 cm |
| Error permanente (antes de 280/360 s) | −0,08 / 0,03 cm | −0,08 / 0,03 cm |
| Sobrepico escalones | 0,37 / 0,57 / 0,34 cm | 0,35 / 0,54 / 0,32 cm |
| ts (±0,3 cm) | 42 / 52 / 39 s | 42 / 52 / 39 s |
| −2 V en la bomba | pico −0,38 cm, error final −0,01 | pico −0,36 cm, error final −0,01 |

Comparación esperada: el LQI elimina el error del LQR pero con sobrepico (~0,5 cm) y más lento que el BSI (0 sobrepico, ts 18–27 s). El polo de la integral (−0,072 s⁻¹, τ ≈ 14 s) fija la lentitud. Con la válvula abierta, L2 debe volver a la referencia (a diferencia del LQR y del v1m).
