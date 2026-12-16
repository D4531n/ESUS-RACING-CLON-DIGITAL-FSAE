function piloto_e14(m)
% Cambia el piloto de la plantilla por el del E14 (codigo en lib/piloto_avance.txt y lib/piloto_volante.txt). Se puede correr dos veces sin problema.
if nargin < 1, m = 'sm_car'; end
a = fullfile(fileparts(mfilename('fullpath')),'lib'); b = [m '/Driver/Closed Loop/Maneuver']; l = [m '/Driver/Closed Loop/Driver/Lateral Driver/Stanley'];
if getSimulinkBlockHandle([b '/Memory']) ~= -1                      % el avance en la pista pasa de "memoria del paso anterior" a integrador
    p = get_param([b '/Memory'],'Position'); o = get_param([b '/Memory'],'PortHandles'); li = get_param(o.Inport,'Line'); lo = get_param(o.Outport,'Line');
    src = get_param(li,'SrcPortHandle'); dst = get_param(lo,'DstPortHandle'); delete_line(li); delete_line(lo); delete_block([b '/Memory']);
    h = get_param(add_block('simulink/Continuous/Integrator',[b '/Avance'],'Position',p,'InitialCondition','0'),'PortHandles');
    add_line(b,src,h.Inport,'autorouting','smart'); for x = dst(:)', add_line(b,h.Outport,x,'autorouting','smart'); end
end
escribe([b '/MATLAB Function'],fullfile(a,'piloto_avance.txt')); set_param([b '/Switch'],'ZeroCross','off'); set_param([b '/PoseTarget Visual'],'Commented','on');   % auto fantasma de la animacion: traia su propio solver
for x = {'Curva','Datos E14','Terminator'}                          % se rehace el cableado de la vista previa
    if getSimulinkBlockHandle([l '/' x{1}]) == -1, continue, end
    h = get_param([l '/' x{1}],'PortHandles'); for y = [h.Inport h.Outport], z = get_param(y,'Line'); if z > 0, delete_line(z); end, end, delete_block([l '/' x{1}]);
end
escribe([l '/Stanley Driver'],fullfile(a,'piloto_volante.txt')); q = get_param([l '/Preview'],'PortHandles');
s = add_block('simulink/Signal Routing/Bus Selector',[l '/Curva'],'Position',[60 500 65 590]); h = get_param(s,'PortHandles'); add_line(l,q.Outport,h.Inport,'autorouting','smart');
n = get_param(s,'InputSignals'); n = n(:)'; w = cell(1,4); c = {'_x_','_y_','yaw','dist'}; for k = 1:4, w{k} = n{contains(lower(n),c{k})}; end, set_param(s,'OutputSignals',strjoin(w,','));
h = get_param(s,'PortHandles'); c = get_param(add_block('simulink/Sources/Constant',[l '/Datos E14'],'Position',[60 620 160 650],'Value','Driver.Lateral.E14'),'PortHandles'); D = get_param([l '/Stanley Driver'],'PortHandles');
for k = 1:4, add_line(l,h.Outport(k),D.Inport(8+k),'autorouting','smart'); end, add_line(l,c.Outport,D.Inport(13),'autorouting','smart');
end
function escribe(b,f), c = find(slroot,'-isa','Stateflow.EMChart','Path',b); t = fileread(f); if ~strcmp(c.Script,t), c.Script = t; end, end
