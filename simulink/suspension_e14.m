function [C, h] = suspension_e14(C, P)
% Pone en el chasis de la plantilla los puntos reales del E14: rotulas, balancines y amortiguadores del CAD (trasplante/suspension/puntos_e14.json).
% El push rod del E14 empuja desde la bandeja SUPERIOR y el bloque de la plantilla lo amarra a la que llama "Lower". Por eso las dos bandejas van
% cruzadas: "LowerWishbone" = bandeja superior real, "UpperWishbone" = bandeja inferior real. Para la fisica son dos brazos iguales; solo cambia el nombre.
h = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')),'..','trasplante','suspension','puntos_e14.json')));
B = P.auto.batalla; z0 = P.rueda.radio; m1 = struct('U',0.8,'L',0.6,'T',0.4,'up',2.2,'eje',1.0); m2 = m1; m2.up = 4.0; m2.eje = 4.0;   % masas por lado: reparto supuesto, la suma sale de la planilla
K = [P.susp.k_del P.susp.k_tra]; cam = [P.susp.camber_del P.susp.camber_tra]; su = [P.susp.sube_del P.susp.sube_tra]; ba = [P.susp.baja_del P.susp.baja_tra];
for e = 1:2
    q = h.(sprintf('x%d',e)); r = h.resultado.(sprintf('x%d',e)); dx = [(e-1)*B 0 0]; p = @(n) reshape(q.(n),1,3)+dx; s = sprintf('SuspA%d',e); L = C.(s).Linkage; m = m1; if e == 2, m = m2; end
    L.LowerWishbone.sInboardF.Value = p('UiF'); L.LowerWishbone.sInboardR.Value = p('UiR'); L.LowerWishbone.sOutboard.Value = p('Uo'); L.LowerWishbone.m.Value = m.U;
    L.UpperWishbone.sInboardF.Value = p('LiF'); L.UpperWishbone.sInboardR.Value = p('LiR'); L.UpperWishbone.sOutboard.Value = p('Lo'); L.UpperWishbone.m.Value = m.L;
    L.Pushrod.sLowerArm.Value = p('Pa'); L.Pushrod.sBellcrank.Value = p('Pb');
    viejo = L.Bellcrank.sAntiRollBar.Value; L.Bellcrank.sPivot.Value = p('Bp'); nuevo = p('Bp')+[0.0007 -0.015 -0.010]; L.Bellcrank.sAntiRollBar.Value = nuevo;
    L.Shock.sTop.Value = p('Sc'); L.Shock.sBottom.Value = p('Sb'); L.Shock.mPiston.Value = 0.25; L.Shock.mCylinder.Value = 0.25;
    L.TrackRod.sInboard.Value = p('Ti'); L.TrackRod.sOutboard.Value = p('To'); L.TrackRod.m.Value = m.T;
    L.Upright.sWheelCentre.Value = [0 P.auto.trocha/2 z0]; L.Upright.sCG.Value = [0 P.auto.trocha/2-0.04 z0]; L.Upright.m.Value = m.up; L.Upright.mAxle.Value = m.eje;
    L.Upright.aCamber.Value = cam(e); L.Upright.aToe.Value = 0;
    lim = [-su(e) ba(e)]*r.mr(2); L.Endstop.xMin.Value = lim(1); L.Endstop.xMax.Value = lim(2);      % topes en el amortiguador, desde la posicion de diseno
    for f = {'sSuspension','sOutboard','sInboard','sMount'}, C.(s).AntiRollBar.(f{1}).Value = C.(s).AntiRollBar.(f{1}).Value+nuevo-viejo; end
    C.(s).AntiRollBar.k.Value = 1e-3; C.(s).AntiRollBar.d.Value = 1e-3; C.(s).AntiRollBar.m.Value = 0.1;        % el E14 no tiene barra: queda suelta
    C.(s).Linkage = L; a = sprintf('Axle%d',e);
    C.Spring.(a).K.Value = K(e); C.Spring.(a).sTop.Value = p('Sc'); C.Spring.(a).sBottom.Value = p('Sb');
    C.Damper.(a).Damping.sTop.Value = p('Sc'); C.Damper.(a).Damping.sBottom.Value = p('Sb'); C.Damper.(a).Endstop.xMin.Value = lim(1); C.Damper.(a).Endstop.xMax.Value = lim(2);
end
R = C.SuspA1.Steer; t = C.SuspA1.Linkage.TrackRod.sInboard.Value; v = R.Rack.sMount.Value; n = [t(1) 0 t(3)]; R.Rack.sMount.Value = n; R.Rack.sOutboard.Value = t; R.Rack.m.Value = 2.5;
rp = P.dir.factor_c/(2*pi); o = R.Pinion.sMount.Value-v; R.Pinion.xRad.Value = rp; R.Pinion.sMount.Value = n+o/norm(o)*rp; R.Wheel.sMount.Value = R.Wheel.sMount.Value+[0 0 z0-0.23323]; C.SuspA1.Steer = R;
end
