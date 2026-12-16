function r = pesar_e14(aj, tfin)
% Auto quieto: pesa cada rueda y mide altura, resortes, camber y relacion de movimiento del modelo.
if nargin < 1, aj = ajustes_e14; end
if nargin < 2, tfin = 4; end
poner_e14(struct('aj',aj,'t_pedal',100,'v0',0.01)); q = correr_e14('p2_quieto',tfin); d = q.datos; C = d.Chassis; k = d.t > tfin-0.5; p = @(x) mean(x(k)); g = 9.80665;
W = [p(C.WhlL1_Fz) p(C.WhlR1_Fz) p(C.WhlL2_Fz) p(C.WhlR2_Fz)]/g; F = [W(1)+W(2) W(3)+W(4)];
r = struct('rueda_kg',W,'eje_kg',F,'total_kg',sum(F),'atras',F(2)/sum(F),'Fresorte',[p(C.Spring_L1_FSpring) p(C.Spring_L2_FSpring)],'Lresorte',[p(C.Spring_L1_xSpring) p(C.Spring_L2_xSpring)], ...
    'camber_deg',[p(C.SuspA1_WhlL_aCamber) p(C.SuspA2_WhlL_aCamber)],'toe_deg',[p(C.SuspA1_WhlL_aToe) p(C.SuspA2_WhlL_aToe)],'z',p(d.z),'cabeceo_deg',p(d.aPitch)*180/pi,'z_cg',p(C.Body_CG_z), ...
    'z_cambio',d.z(end)-interp1(d.t,d.z,tfin-0.5),'reloj',q.reloj_s);
end
