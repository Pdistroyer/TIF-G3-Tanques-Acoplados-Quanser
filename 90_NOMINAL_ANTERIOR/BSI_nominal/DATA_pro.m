% Names set in each scope's Logging tab
T2 = Tanklevel2trackingpro;      % Tank 2 scope (Mux: setpoint + level)
T1 = Tank1levelincmpro;          % Tank 1 scope
MV = MotorVoltagepro;            % Motor Voltage scope

t  = T2.time;
Y2 = T2.signals.values;
h2 = Y2(:,2);  r = Y2(:,1);                          % check the columns first (see below)
h1 = interp1(T1.time, T1.signals.values, t);
V  = interp1(MV.time, MV.signals.values, t);

save('run_integral_integrador.mat','t','h1','h2','V','r')
disp(['Saved in: ' pwd])