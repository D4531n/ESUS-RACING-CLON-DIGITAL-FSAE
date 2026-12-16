function construir_transmision(mdl)
% Agrega a la ranura Driveline la variante E14_Cadena_Drexler, al lado de la original (que no se toca).
% Eje del motor -> cadena 520 -> Drexler -> semiejes flexibles -> ruedas traseras. Adelante no hay traccion.
R = [mdl '/Vehicle/Vehicle/Powertrain/Driveline']; src = [R '/L1 R1 L2 R2']; d = [R '/E14 Cadena Drexler'];
if getSimulinkBlockHandle(d) ~= -1, delete_block(d); end
p = get_param(src,'Position'); add_block(src,d,'Position',p+[0 160 0 160],'VariantControl','E14_Cadena_Drexler');
ph = @(b) get_param([d '/' b],'PortHandles'); L = @(a,b) add_line(d,a,b,'autorouting','smart');
for b = {'Gearbox L1','Gearbox R1','Gearbox L2','Gearbox R2'}                % se sueltan y se sacan las cuatro cajas
    h = get_param([d '/' b{1}],'LineHandles'); for l = [h.LConn h.RConn], if l > 0, try, delete_line(l); catch, end, end, end
end
for b = {'Gearbox L1','Gearbox R1','Gearbox R2'}, delete_block([d '/' b{1}]); end
l = find_system(d,'FindAll','on','SearchDepth',1,'LookUnderMasks','all','type','line','Connected','off'); for x = l', try, delete_line(x); catch, end, end
set_param([d '/Gearbox L2'],'Name','Cadena 520'); c = [d '/Cadena 520'];
set_param(c,'ratio','Driveline.E14.G','friction_model','sdl.enum.gear_efficiencies_load.constant','efficiency','Driveline.E14.eta','pwr_thr','10','pwr_thr_unit','W');
q = [520 420]; set_param(c,'Position',[q(1)-160 q(2) q(1)-110 q(2)+50]);
x = add_block('nesl_utility/Simscape Component',[d '/Drexler'],'Position',[q(1) q(2)-20 q(1)+80 q(2)+70]); set_param(x,'SourceFile','ESUS.drexler');
set_param(x,'Tpre','Driveline.E14.T_precarga','kramp','Driveline.E14.k_rampa','kfren','Driveline.E14.k_rampa_fren','eps0','0.2');
for s = {'izq','der';-60,60;'L2','R2'}
    y = q(2)+s{2}; a = [d '/Semieje ' s{1}];
    add_block('fl_lib/Mechanical/Rotational Elements/Rotational Spring',a,'Position',[660 y 700 y+24],'spr_rate','Driveline.E14.k_semieje');
    add_block('fl_lib/Mechanical/Rotational Elements/Rotational Damper',[a ' amort.'],'Position',[660 y+34 700 y+58],'D','Driveline.E14.c_semieje');
    A = ph(['Semieje ' s{1}]); B = ph(['Semieje ' s{1} ' amort.']); S = ph(['Sensing Torque ' s{3}]); D = ph('Drexler'); k = 1+strcmp(s{1},'der');
    L(D.RConn(k),A.LConn(1)); L(D.RConn(k),B.LConn(1)); L(A.RConn(1),S.LConn(1)); L(B.RConn(1),S.LConn(1));
end
C = ph('Cadena 520'); D = ph('Drexler'); B = ph('Simscape Bus'); L(B.LConn(4),C.LConn(1)); L(C.RConn(1),D.LConn(1));   % LConn(4) = ShaftL2, el lugar del motor
add_block('nesl_utility/PS-Simulink Converter',[d '/leer dw'],'Position',[660 560 690 575],'Unit','rad/s'); add_block('nesl_utility/PS-Simulink Converter',[d '/leer calor'],'Position',[660 600 690 615],'Unit','W');
b = add_block('simulink/Signal Routing/Bus Creator',[d '/bus Drexler'],'Position',[760 555 765 620],'Inputs','2'); P = get_param(b,'PortHandles'); W = ph('leer dw'); Q = ph('leer calor');
L(D.RConn(3),W.LConn(1)); L(D.RConn(4),Q.LConn(1)); L(W.Outport,P.Inport(1)); L(Q.Outport,P.Inport(2)); set_param(W.Outport,'Name','dw'); set_param(Q.Outport,'Name','calor');
add_block([d '/Out Bus Element'],[d '/Out Bus Element8'],'Element','Drexler','Position',[820 583 830 593]); O = ph('Out Bus Element8'); L(P.Outport,O.Inport);
end
