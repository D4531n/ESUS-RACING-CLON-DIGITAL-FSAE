function V = poner_pack(V, celda, S, Pn, z0)
% Cambia el pack del tren electrico en Simulink: curva de voltaje, resistencia y capacidad segun la carga, de pack/celdas.json. z0 = carga inicial (0-1).
if nargin < 5, z0 = 1; end
Q = celdas_e14; c = Q.(celda); w = V.Powertrain.Power; B = w.Battery; nT = numel(B.vNoLoad.T.Value); z = c.z(:); Rc = 0.04;
col = @(x) repmat(x(:),1,nT); B.vNoLoad.SOC.Value = z'; B.vNoLoad.V0.Value = col(S*c.ocv); 
B.rTerminal.SOC.Value = z'; B.SOCInit.Value = z0;
B.rTerminal.R0.Value = col(S/Pn*c.R+Rc); B.AhTable.Ah.Value = c.Ah*Pn*ones(size(B.AhTable.Ah.Value)); w.Battery = B;
Voc = S*interp1(z,c.ocv,z0); w.E14.bat.Voc = Voc; w.E14.term.C_pack = S*Pn*c.kg*getfield(esus_params,'termico','cp_celda'); V.Powertrain.Power = w;
end
