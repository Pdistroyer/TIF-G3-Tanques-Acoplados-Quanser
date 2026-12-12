# 02_BS — notas reales de las corridas

Las notas guardadas dentro de los `.mat` quedaron incompletas (`..`, `X.X`). Valen las de esta tabla.

| Archivo | Fecha | Duración | Ajuste T2 | Experimento | Observaciones |
|---|---|---|---|---|---|
| `RUN_v1m_2.mat` | 10-nov 19:49 | 526 s | 1,9 cm | Arranque 0→15; 17 (120 s) → 13 (200 s) → 15 (280 s); −2 V en 360–440 s | Corrida principal del BS v1m. A las 20:10 el ajuste correcto ya era ≈1,4: el sensor pudo marcar entre 0 y 0,5 cm de más respecto a la regla. Transitorio anómalo entre 88 y 115 s (se excluye de las métricas) |
| `RUN_v1m_valv45_prog.mat` | 10-nov 20:21 | 447 s | No registrado (`X.X`): 1,9 o ≈1,4 cm | Igual al anterior, más la válvula a 45°: abre a 150 s y cierra a 380 s | Exploratoria: la válvula se solapa con el escalón de 200 s y con los −2 V. La apertura no es repetible (válvula dura) |

Índices con ventanas fijas (`06_SIM_LQ/analizar_corrida.m`, las mismas que se usan para LQR/LQI):

| | `RUN_v1m_2` | `RUN_v1m_valv45_prog` [150 380] |
|---|---|---|
| Arranque hasta 14,7 cm | 71,3 s | 71,3 s |
| L1 máx | 15,55 cm | 16,53 cm |
| Error antes de 120/200/280/360 s | −0,07 / −0,07 / −0,10 / −0,05 cm | −0,06 / −0,04 / −0,08 / −0,06 cm |
| Sobrepico / ts (±0,3) | 0,15 / 0,18 / 0,14 cm · 24 / 26 / 19 s | (la válvula distorsiona los escalones) |
| V en 300–355 s: media ± std, TV | 6,37 ± 0,89 V, 2,15 V/s | 7,77 ± 0,18 V, 0,75 V/s (válvula abierta) |
| Saturación 0 V / 12 V | 0,83 / 0,07 % | 1,75 / 2,43 % |
| Válvula: error medio antes de cerrar / tiempo en 12 V | — | −0,09 cm / 10,9 s |
