function d = construir_carroceria(mdl)
% Agrega la carroceria del E14 (fuselaje, piso y chasis) a la ranura Body Geometry, al lado de la de la plantilla, que no se toca.
% Solo se ve: cada malla pesa 0 kg y va soldada al chasis, asi que no agrega masa, estados ni fuerzas. Se puede correr las veces que sea: rehace la variante.
% Las mallas salen de hacer_mallas.py, ya en el sistema del auto (m, origen en el suelo bajo el eje delantero). Para elegirla: carroceria_e14.m
if nargin < 1, mdl = 'sm_car'; end
addpath(fileparts(mfilename('fullpath'))); G = [mdl '/Vehicle/Vehicle/Chassis/Body/Body Geometry']; src = [G '/CAD FSAE Achilles']; d = [G '/CAD FSAE E14'];
if getSimulinkBlockHandle(d) ~= -1, set_param(G,'LabelModeActiveChoice','CAD_FSAE_Achilles'); delete_block(d); end
p = get_param(src,'Position'); add_block(src,d,'Position',p+[0 160 0 160],'VariantControl','CAD_FSAE_E14');
% de la copia sirven los dos puertos, el corrimiento y dos bloques de malla; alerones, adornos y cables de la plantilla se van
l = find_system(d,'FindAll','on','SearchDepth',1,'LookUnderMasks','all','Type','line'); for x = l', try, delete_line(x); catch, end, end
M = Simulink.Mask.get(d);
for n = {'extr_data_emblem_aero','extr_data_emblem_hood','clr_emblem_aero','clr_emblem_hood','opc_emblem_aero','opc_emblem_hood'}, if ~isempty(M.getParameter(n{1})), M.removeParameter(n{1}); end, end
delete_block([d '/Aero']); delete_block([d '/Body']);
M.Type = 'Carroceria E14'; M.Description = 'Fuselaje, piso y chasis v6 del E14. Solo se ve: no pesa ni cambia calculos.'; M.Display = 'disp(sprintf(''Fuselaje\ny chasis E14''))';
M.getParameter('aero_clr').Prompt = 'Color del piso [R G B] (0-1)'; M.getParameter('aero_opc').Prompt = 'Opacidad del piso (0-1)';
set_param([d '/Rollbar'],'Name','Chasis'); set_param([d '/Seat'],'Name','Piso'); add_block([d '/Piso'],[d '/Fuselaje']);
T = get_param([d '/Transform CAD Offset'],'PortHandles'); q = {'Chasis','E14_Chasis.STL','[0.55 0.57 0.60]','1'; 'Piso','E14_Piso.STL','aero_clr','aero_opc'; 'Fuselaje','E14_Fuselaje.STL','body_clr','body_opc'};
for k = 1:3
    b = [d '/' q{k,1}]; set_param(b,'ExtGeomFileName',q{k,2},'UnitType','Custom','ExtGeomFileUnits','m','InertiaType','PointMass','Mass','0','GraphicDiffuseColor',q{k,3},'GraphicOpacity',q{k,4},'Position',[60 40+80*k 100 80+80*k]);
    h = get_param(b,'PortHandles'); add_line(d,T.RConn(1),h.RConn(1),'autorouting','on');
end
for n = {'FA','P'}, h = get_param([d '/' n{1}],'PortHandles'); add_line(d,T.LConn(1),h.RConn(1),'autorouting','on'); end
end
