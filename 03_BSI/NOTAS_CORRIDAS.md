# 03_BSI — notas reales de las corridas (13-nov, BSI V3)

Los tres archivos se grabaron con **dL2_cero = 2,40**. El `.m` ahora tiene 1,40, que es el último valor medido para la próxima sesión.

| Archivo | Hora | Duración | Experimento | Regla T2 (referencia) |
|---|---|---|---|---|
| `RUN_int_sinpert.mat` | 15:32 | 375 s | Válvula cerrada; 15→17 (120 s)→13 (200 s)→15 (280 s) | 15,0 (15) @110 · 17,0 (17) @190 · 12,5 (13) @270 · 14,5 (15) @350 |
| `RUN_int_valv45.mat` | 15:54 | 443 s | Igual + válvula a 45°: abrió a ~145 s (no a 150) y cerró a 380 s | 16,0 (17) @190 · 12,0 (13) @270 · 14,0 (15) @350 · sin lectura @440 |
| `RUN_cero_check.mat` | 16:15 | 462 s | Prueba de deriva. La referencia iba a ser fija en 15 cm, pero los escalones siguieron activos (`dr = 0` no entró en la compilación). Válvula abierta entre ~330 y 410 s | regla − sensor: −1,49 @120 · −1,49 @180 · −1,13 @240 · −1,31 @300 · −1,07 @370 (abierta) · −1,00 @400 (abierta) · −1,01 @450 (cerrada) |

**Deriva del cero de T2:** la lectura con el tanque vacío (primer segundo de cada corrida) fue +0,64 cm a las 15:32 y +1,52 cm a las 15:54, es decir, unos +0,9 cm en 22 min sin agua. La válvula no afecta al sensor. Ajuste correcto al final de la sesión: 2,40 − 1,01 ≈ **1,40 cm**.

Índices con ventanas fijas (`06_SIM_LQ/analizar_corrida.m`):

| | `RUN_int_sinpert` | `RUN_int_valv45` [145 380] |
|---|---|---|
| Arranque hasta 14,7 cm | 70,8 s | 72,1 s |
| L1 máx | 15,79 cm | 17,36 cm |
| Error (sensor) antes de 120/200/280/360 s | +0,005 / +0,003 / −0,010 / +0,005 cm | −0,01 / −0,02 / 0,00 / 0,00 cm |
| Sobrepico / ts (±0,3) | 0,14 / 0,25 / 0,08 cm · 20 / 39 / 17 s | (la válvula distorsiona el escalón de 120 s) |
| V en 300–355 s: media ± std, TV | 6,46 ± 0,56 V, 1,56 V/s | 6,77 ± 0,17 V, 0,91 V/s (válvula abierta) |
| Saturación 0 V / 12 V | 1,15 / 0 % | 2,43 / 2,48 % |
| Válvula: error pico / error antes de cerrar / tiempo en 12 V | — | −1,92 / +0,04 cm / 11,0 s |

Con la "misma" marca de 45°, la V extra con la válvula abierta fue +0,3 V en el BSI y +1,4 V en el v1m: la apertura real fue unas 4 veces menor. Por eso la corrida B solo sirve como evidencia cualitativa.
