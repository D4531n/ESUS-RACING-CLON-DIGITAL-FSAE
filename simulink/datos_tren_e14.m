function V = datos_tren_e14(V, P, tabla)
% Mete en Vehicle los datos electricos y de transmision del E14. Todo sale de esus_params.m, salvo lo marcado.
if nargin < 2, P = esus_params; end
Voc = P.bat.serie*P.bat.V_nominal; R = P.bat.R_pack; Vmin = P.bat.serie*P.bat.V_min; w = V.Powertrain.Power;
w.class.Value = 'E14_Emrax_Bamocar';
if nargin > 2, w.E14.tabla = tabla; else, w.E14.tabla = tablas_e14(P); end     % la tabla no depende del pack: se puede reusar
w.E14.motor = struct('J',P.motor.inercia,'tau',3.2e-3,'perd_lineal',P.motor.perd_lineal,'perd_cuad',P.motor.perd_cuad,'w0',0);   % tau: supuesto, sale del NDrive
w.E14.inv = struct('perd_fija',P.inv.perd_fija,'perd_lineal',P.inv.perd_lineal,'C_barra',320e-6);
w.E14.term = struct('C_motor',P.termico.C_motor,'UA_motor',P.termico.UA_motor,'UA_pack',P.termico.UA_pack,'C_pack',P.bat.serie*0.266*P.termico.cp_celda);   % 0,266 kg: celda Melasta; poner_pack lo cambia
w.E14.aux.P = P.elec.P_aux; w.E14.bat.Voc = Voc;
w.E14.vcu.P_regla = min(P.regla.P_max,P.ctrl.P_tope);
w.E14.vcu.P_bms = min(Vmin*(Voc-Vmin)/R, P.bat.I_pico*(Voc-R*P.bat.I_pico));       % 3,0 V por celda o 420 A, lo que llegue primero
% Pack: voltaje en vacio y resistencia constantes, igual que el nivel 1. Despues entra la curva Melasta.
n = [numel(w.Battery.vNoLoad.SOC.Value) numel(w.Battery.vNoLoad.T.Value)]; w.Battery.vNoLoad.V0.Value = Voc*ones(size(w.Battery.vNoLoad.V0.Value)); %#ok
w.Battery.rTerminal.R0.Value = R*ones(size(w.Battery.rTerminal.R0.Value)); w.Battery.AhTable.Ah.Value = P.bat.capacidad*ones(size(w.Battery.AhTable.Ah.Value));
V.Powertrain.Power = w;
D = V.Powertrain.Driveline; D.class.Value = 'E14_Cadena_Drexler';
D.E14 = struct('G',P.trans.relacion,'eta',P.trans.eficiencia,'k_semieje',80e9*pi*P.trans.semieje_d^4/32/P.trans.semieje_L,'T_precarga',P.trans.precarga,'k_rampa',P.trans.bloqueo_acel/2,'k_rampa_fren',P.trans.bloqueo_fren/2);  % el porcentaje del manual es la diferencia entre ruedas sobre el torque total: la mitad va a cada lado
D.E14.c_semieje = 0.02*2*sqrt(D.E14.k_semieje*P.rueda.inercia);
V.Powertrain.Driveline = D;
end
