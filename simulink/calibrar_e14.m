function [aj, r, carga] = calibrar_e14()
% Pesa el auto en Simulink y corrige masa, centro de gravedad y precarga hasta que calza con la planilla. Guarda ajustes_e14.json.
% Despues lo carga con 40 kg y mide la rigidez en la rueda, para compararla con la cinematica del CAD.
P = esus_params; f = fullfile(fileparts(mfilename('fullpath')),'ajustes_e14.json'); aj = ajustes_e14; eje = P.auto.masa*[1-P.auto.frac_trasera P.auto.frac_trasera]; L0 = 0.1995;
for k = 1:5
    r = pesar_e14(aj,4); e = [r.eje_kg-eje 1e3*(r.Lresorte-L0)]; fprintf('pesada %d: ejes %.2f %.2f kg  atras %.2f %%  resortes %+.2f %+.2f mm\n',k,r.eje_kg,100*r.atras,e(3:4));
    if all(abs(e(1:2)) < 0.1) && all(abs(e(3:4)) < 0.1), break, end
    dm = P.auto.masa-r.total_kg; m = aj.m_carroceria+dm; falta = eje(2)-r.eje_kg(2)-dm*(-aj.x_cg)/P.auto.batalla;
    aj.x_cg = aj.x_cg-falta*P.auto.batalla/m; aj.m_carroceria = m; aj.xp = aj.xp-(r.Lresorte-L0);
    V = evalin('base','Vehicle.Chassis'); [mo, zo] = otras(V,P.rueda.radio); aj.z_cg = (P.auto.masa*P.auto.h_cg-mo*zo)/aj.m_carroceria;
end
fid = fopen(f,'w'); fwrite(fid,jsonencode(aj,'PrettyPrint',true)); fclose(fid);
a2 = aj; a2.m_carroceria = aj.m_carroceria+40; a2.x_cg = (aj.m_carroceria*aj.x_cg-40*P.auto.batalla/2)/a2.m_carroceria; q = pesar_e14(a2,4);     % 40 kg al centro de la batalla
carga = struct('dF',(q.eje_kg-r.eje_kg)/2*9.80665,'dL',r.Lresorte-q.Lresorte,'camber',q.camber_deg-r.camber_deg,'toe',q.toe_deg-r.toe_deg);
end
function [m, z] = otras(C, r)
% masa y altura de todo lo que no es carroceria
m = 4*9; z = m*r;
for e = 1:2
    L = C.(sprintf('SuspA%d',e)).Linkage; h = @(s) (L.(s).sInboardF.Value(3)+L.(s).sInboardR.Value(3)+2*L.(s).sOutboard.Value(3))/4;
    w = [L.LowerWishbone.m.Value h('LowerWishbone'); L.UpperWishbone.m.Value h('UpperWishbone'); L.TrackRod.m.Value L.TrackRod.sOutboard.Value(3); L.Upright.m.Value+L.Upright.mAxle.Value r; L.Shock.mPiston.Value+L.Shock.mCylinder.Value (L.Shock.sTop.Value(3)+L.Shock.sBottom.Value(3))/2; L.Bellcrank.m.Value L.Bellcrank.sPivot.Value(3); L.Pushrod.m.Value (L.Pushrod.sLowerArm.Value(3)+L.Pushrod.sBellcrank.Value(3))/2];
    m = m+2*sum(w(:,1)); z = z+2*w(:,1)'*w(:,2);
end
S = C.SuspA1.Steer; w = [S.Rack.m.Value S.Rack.sMount.Value(3); S.Wheel.m.Value+S.Shaft_Upper.m.Value+S.Shaft_Lower.m.Value S.Wheel.sMount.Value(3)]; m = m+sum(w(:,1)); z = (z+w(:,1)'*w(:,2))/m;
end
