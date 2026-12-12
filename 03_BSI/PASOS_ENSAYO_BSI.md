# BS_INTEGRADORV3 - Ensayo del backstepping integrador (BSI) - perturbacion con la valvula

Archivos (misma carpeta): coupled_tanks_backstepping_int.mdl, parametros_backstepping_int.m,
parametros_planta.m, guardar_corrida.m. En el modelo NO hay perturbacion programada.

## 1. Preparar (una vez por sesion)
    bdclose all
    clear all
    cd('D:\TANQUES_SIMULINK_2025\OLIVA\03_BSI')
    delete *.rt-win64
    delete *.slxc
    which -all coupled_tanks_backstepping_int      % debe salir UNA sola ruta
    open_system('coupled_tanks_backstepping_int')   % debe imprimir b = 0.2585
Ctrl+B y esperar a que termine sin errores.

## 2. Ajuste del cero de T2 (ANTES DE CADA CORRIDA: el cero deriva ~2 cm/h)
dL2_cero vale 1.40 en parametros_backstepping_int.m (ultimo medido, 13-nov 16:15).
Con L2 quieto, comparar regla y scope de T2:
nuevo = actual + (regla - scope) -> editarlo en el .m -> guardar -> parametros_backstepping_int -> Ctrl+B.

## 3. Prueba de 30 s
Connect -> Run -> 30 s -> Stop -> esperar 5 s ->  size(Tank2leveltrackingcm01.time)  (~15000 filas).

## 4. Corrida A - sin perturbacion (valvula CERRADA)
Tanques vacios -> Connect -> Run. Regla T2 a ~110, 190, 270, 350 s. Stop a ~370 s -> esperar 5 s -> size(...) ->
    guardar_corrida('int_sinpert','valvula cerrada | regla T2: ..@110 ..@190 ..@270 ..@350 | ajuste T2=..')

## 5. Corrida B - valvula a 45 grados (mismo protocolo que RUN_v1m_valv45_prog)
No recompilar. Tanques vacios, valvula cerrada -> Connect -> Run.
- 150 s: abrir la valvula hasta la marca de 45 grados.
- Regla T2 a ~190, 270, 350 s.
- 380 s: cerrar la valvula.
- Regla T2 a ~440 s.
Stop a ~450 s -> esperar 5 s -> size(...) ->
    guardar_corrida('int_valv45','valvula 45 marcada, abre 150 cierra 380 | regla T2: ..@190 ..@270 ..@350 ..@440 | ajuste T2=..')

## Seguridad
Stop si L1 > 26 cm, si V queda en 12 V mas de 30 s seguidos, o si L2 oscila cada vez mas
(en ese caso: gam_bs = 0.005 en el .m -> parametros_backstepping_int -> Ctrl+B).

## Reglas
- Cada corrida: Connect nuevo, menos de 800 s, guardar despues de Stop y antes del siguiente Run.
- Si sale "Checksum test failed": Ctrl+B y volver a conectar.
- Datos guardados: t, r, h1, h2, V (aplicada), Vcmd (orden antes del limite), z0, z0dot, notas, fecha.
