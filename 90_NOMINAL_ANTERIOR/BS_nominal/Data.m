if exist('out','var')
    MV = out.MotorVoltaje01;  T2 = out.Tank2leveltrackingcm01;  T1 = out.Tank1level0;
else
    MV = MotorVoltaje01;      T2 = Tank2leveltrackingcm01;      T1 = Tank1level0;
end

t  = T2.time;
Y2 = T2.signals.values;
h2 = Y2(:,2);  r = Y2(:,1);                       % check the columns, see below
h1 = interp1(T1.time, T1.signals.values, t);
V  = interp1(MV.time, MV.signals.values, t);

save('run_plain_nominal_pro.mat','t','h1','h2','V','r')
disp(['Saved in: ' pwd])