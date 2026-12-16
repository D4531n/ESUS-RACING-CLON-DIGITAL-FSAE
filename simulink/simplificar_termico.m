function simplificar_termico(b)
% Cambia el circuito de agua de la plantilla (4 motores, 150 estados) por ESUS.termico_e14: una masa para motor y Bamocar, y el pack con su ventilacion.
% b = ruta del bloque "E14 Emrax Bamocar". Las salidas conservan sus nombres para que el resto del modelo no cambie.
t = [b '/Thermal/Liquid Loop1']; if getSimulinkBlockHandle(t) == -1, return, end
l = find_system(t,'FindAll','on','SearchDepth',1,'LookUnderMasks','all','FollowLinks','on','type','line'); for x = l', try, delete_line(x); catch, end, end
h = find_system(t,'SearchDepth',1,'LookUnderMasks','all','FollowLinks','on'); for k = 2:numel(h), if ~any(strcmp(get_param(h{k},'BlockType'),{'PMIOPort','Outport'})), delete_block(h{k}); end, end
c = add_block('nesl_utility/Simscape Component',[t '/Motor y pack'],'Position',[300 120 440 260]); set_param(c,'SourceFile','ESUS.termico_e14');
q = {'Cm','C_motor';'UAm','UA_motor';'UAb','UA_pack'}; for k = 1:3, set_param(c,q{k,1},['Power.E14.term.' q{k,2}]); end
C = get_param(c,'PortHandles'); p = {'L2',C.LConn(1);'Ba',C.RConn(1);'Amb',C.RConn(2)};
for k = 1:3, x = get_param([t '/' p{k,1}],'PortHandles'); add_line(t,[x.RConn x.LConn],p{k,2},'autorouting','smart'); end
o = find_system(t,'SearchDepth',1,'LookUnderMasks','all','BlockType','Outport');
for k = 1:numel(o)
    e = get_param(o{k},'Element'); de = 3; if any(strcmp(e,{'TMotorL2','TConverter'})), de = 1; elseif strcmp(e,'TBattery'), de = 2; end    % los motores que no existen informan la del aire
    s = get_param(add_block('nesl_utility/PS-Simulink Converter',[t '/leer ' e],'Position',[520 90+35*k 550 105+35*k],'Unit','K'),'PortHandles'); set_param(o{k},'Position',[620 92+35*k 630 102+35*k]);
    x = get_param(o{k},'PortHandles'); add_line(t,C.RConn(2+de),s.LConn(1),'autorouting','smart'); add_line(t,s.Outport,x.Inport,'autorouting','smart');
end
set_param(t,'Name','Temperaturas E14'); set_param([b '/Pack 100S1P/Battery'],'thermal_mass','Power.E14.term.C_pack');
end
