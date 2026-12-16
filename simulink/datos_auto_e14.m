function V = datos_auto_e14(V, P, aj)
% Auto E14 completo sobre la plantilla: suspension del CAD, resortes comprados, frenos Wilwood, masas, aerodinamica y tren.
% Las alturas van medidas desde el suelo con la rueda cargada (radio de esus_params). aj = ajustes hallados al pesar el auto (pesar_e14.m).
if nargin < 2 || isempty(P), P = esus_params; end
if nargin < 3, aj = ajustes_e14; end
C = suspension_e14(V.Chassis,P); tir = 'which(''e14_195_550R13.tir'')'; C.TireA1.tirFile.Value = tir; C.TireA2.tirFile.Value = tir;
B = C.Body; B.sAxle2.Value = [-P.auto.batalla 0 0]; B.J.Value = B.J.Value*aj.m_carroceria/B.m.Value; B.m.Value = aj.m_carroceria; B.sCG.Value = [aj.x_cg 0 aj.z_cg]; C.Body = B;   % inercia: escalada por masa, supuesta
C.Aero.CL.Value = -P.aero.Cl_abajo; C.Aero.CD.Value = P.aero.Cd; C.Aero.ARef.Value = P.aero.area; C.Aero.rho_air.Value = P.aero.rho; C.Aero.sPressureCentre.Value = [-P.auto.batalla*P.auto.frac_trasera 0 P.auto.h_cg];   % centro de presion: supuesto
C.Spring.Axle1.xPreload.Value = aj.xp(1); C.Spring.Axle2.xPreload.Value = aj.xp(2); C.Damper.Axle1.Damping.d.Value = aj.c(1); C.Damper.Axle2.Damping.d.Value = aj.c(2);
V.Chassis = C;
for e = 1:2
    a = sprintf('Axle%d',e); D = V.Brakes.(a); D.DiscAndPad.lMeanRadius.Value = P.freno.r_disco; D.DiscAndPad.rMuStatic.Value = 1.1*P.freno.mu; D.DiscAndPad.rMuKinetic.Value = P.freno.mu;
    D.DiscAndPad.NPads.Value = 6-2*e; D.Caliper.lCylinderDiameter.Value = P.freno.d_piston; D.Caliper.pMax.Value = P.freno.p_max; V.Brakes.(a) = D;
end
V = carroceria_e14(datos_tren_e14(V,P));
end
