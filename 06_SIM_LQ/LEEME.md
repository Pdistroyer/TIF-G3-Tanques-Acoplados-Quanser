# 06_SIM_LQ — diseño, gemelo y análisis de LQR / LQI

| Archivo | Uso |
|---|---|
| `diseno_lq.m` | Modelo lineal, K y N̄ del LQR, barrido de q_i del LQI, polos, márgenes con el retardo de 0,3 s (LQR: MF 74°, MG 27 dB, margen de retardo 4,8 s; LQI: MF 66°, MG 25 dB), escalón lineal y mapa de polos |
| `simular_lq.m` | Gemelo no lineal (retardo, zona muerta, ruido, filtro, gobernador, anti-rebose, anti-windup) del mismo experimento que el BS/BSI; tabla de índices y figuras; guarda `sim_lq_resultados.mat` |
| `analizar_corrida.m` | Índices de un `RUN_*.mat` real con ventanas fijas (sirve también para los RUN del v1m y del BSI) |
| `parametros_planta.m`, `lqr_base.m` | Copias (todo funciona sin el Control Toolbox) |

El gemelo coincide con la simulación bloque a bloque de los `.mdl` (diferencia < 0,002 cm) y con la tabla de simulación del informe (§6): LQR −0,89 / −1,51 cm, sobrepico 0,79 cm; LQI 0,04 / −0,01 cm, sobrepico 0,54 cm, ts 39–53 s, L1 máx 17,5 cm.

Resultado del gemelo (−2 V entre 360 y 440 s):

| ctrl | planta | t14,7 | L1 máx | error antes de 120/200/280/360 s | sobrepico | ts (±0,3) | −2 V pico / final |
|---|---|---|---|---|---|---|---|
| LQR | nominal | 80 s | 14,35 | 0 / 0 / 0 / 0 | 0,01 / 0 / 0 | 28 / 35 / 27 | −0,67 / −0,66 |
| LQI | nominal | 68 s | 15,54 | 0,16 / 0,03 / −0,08 / 0,03 | 0,37 / 0,57 / 0,34 | 42 / 52 / 39 | −0,38 / −0,01 |
| LQR | b −10 %, a3 +8 % | 136 s | 15,53 | −0,89 / −0,98 / −0,78 / −0,89 | 0 / 0,79 / 0 | no entra | −1,52 / −1,51 |
| LQI | b −10 %, a3 +8 % | 70 s | 17,47 | 0,14 / 0,03 / −0,08 / 0,03 | 0,35 / 0,54 / 0,32 | 42 / 52 / 39 | −0,36 / −0,01 |
