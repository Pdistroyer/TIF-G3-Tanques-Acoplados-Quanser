# TIF — Control backstepping con acción integral y compensación neuronal adaptativa (RBF) del nivel de un sistema de tanques acoplados Quanser

Trabajo de Investigación Formativa · Sistemas de Control Avanzado · Escuela Profesional de Ingeniería Electrónica, UNSA (2026).
Grupo B: Ayme Huamani, Jean Hernan · Cori Calizaya, Yudith · Oliva Rojas, Johny Javier. Docente: Dr. Juan Carlos Cutipa Luque.

**Planta:** Quanser Coupled Tanks, configuración 2 (bomba → Out1 → T1 → T2, se controla L2), orificio mediano (3/16") en T1 y T2,
Out2 sin usar. Tarjeta Q2-USB, VoltPAQ ×3, QUARC, MATLAB R2018a (Simulink + Simulink Coder).

## Estructura
Solo contiene código y datos propios, ejecutados y verificados. Los manuales y modelos de Quanser no se incluyen (son del fabricante).

| Carpeta | Contenido | Estado |
|---|---|---|
| `01_IDENTIFICACION` | Ensayos en lazo abierto, calibración de sensores con regla, modelo identificado (`parametros_planta.m`) | Completo |
| `02_BS` | Backstepping con modelo identificado (v1m): modelo QUARC y corridas reales | Completo |
| `03_BSI` | Backstepping con acción integral y anti-windup (V3): modelo QUARC y corridas reales | Completo |
| `04_LQR` | LQR (Bryson): modelo QUARC y corridas reales | Completo |
| `05_LQI` | LQI con anti-windup: modelo QUARC y corridas reales | Completo |
| `06_SIM_LQ` | Diseño LQ, simulación y `analizar_corrida.m` (índices de cualquier `RUN_*.mat`) | Completo |
| `08_COMPARACION_FINAL` | **Aporte de IA y comparación final:** gemelo digital validado con las corridas reales; BS-RBF (red RBF adaptativa) y comparación de los 5 controladores en 5 escenarios; tablas LaTeX, figuras y `registro_ejecucion.txt` (ejecución en MATLAB R2018a) | Completo |
| `90_NOMINAL_ANTERIOR` | BS y BSI con parámetros de catálogo/preliminares y sus corridas reales (evidencia de la problemática) | Historial |

## Corridas reales en planta (programa común: 0→15 cm; 17 @120 s; 13 @200 s; 15 @280 s)
| Controlador | Sin perturbación | Válvula | Bomba al 80 % |
|---|---|---|---|
| BS nominal (catálogo) | `90_NOMINAL_ANTERIOR/BS_nominal/run_plain_nominal_pro.mat` | — | — |
| BS v1m | `02_BS/RUN_v1m_2.mat` | `RUN_v1m_valv45_prog.mat` (cualitativa) | no ensayada → gemelo |
| BSI V3 | `03_BSI/RUN_int_sinpert.mat` | `RUN_int_valv45.mat` (cualitativa) | no ensayada → gemelo |
| LQR | `04_LQR/RUN_lqr_sinpert.mat` | `RUN_lqr_valv45.mat` | `RUN_lqr_bomba80.mat` |
| LQI | `05_LQI/RUN_lqi_sinpert.mat` | `RUN_lqi_valv100.mat` (saturación y anti-windup) | `RUN_lqi_bomba80.mat` |
| BS-RBF | no ensayado en planta → evaluado en el gemelo (`08_COMPARACION_FINAL`) | — | — |

Prueba de deriva del sensor de T2: `03_BSI/RUN_cero_check.mat`. Las notas válidas de cada corrida están en `NOTAS_CORRIDAS.md`
y en el campo `notas` de cada `.mat` (algunas notas internas del 10-nov quedaron incompletas).

## Planta identificada (`01_IDENTIFICACION/parametros_planta.m`)
dL1/dt = b·max(V(t−θ) − Vdz, 0) − a1·√L1  ;  dL2/dt = a2·√L1 − a3·√L2   (válido para L1 > ~3 cm)
b = 0,2585 cm/(s·V) · Vdz = 1,227 V · a1 = 0,4067 · a2 = 0,3754 · a3 = 0,3291 cm^½/s · θ ≈ 0,30 s.
Sensores calibrados con regla: L = Ks(v − v0) + c (T1: Ks = 5,606 cm/V; T2: Ks = 6,241 cm/V). El cero de T2 deriva; se corrige en línea
con `dL2_cero` (último valor validado ≈ 1,1–1,4 cm).

## Reproducir la comparación final (MATLAB R2018a, sin toolboxes extra)
```matlab
cd 08_COMPARACION_FINAL
ejecutar_todo      % ~1 min: tablas/*.tex, figuras/*.png, registro_ejecucion.txt
```

## Usar un modelo QUARC
Abrir el `.mdl` (carga sus parámetros) → **Ctrl+B** → Connect → Run → Stop → esperar 5 s → `guardar_corrida('nombre','notas')`.
No se guardan compilados (`.rt-win64`, `slprj/`): se regeneran con Ctrl+B.
