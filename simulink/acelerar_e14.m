function acelerar_e14(m)
% Todo lo que hace que el auto completo corra mas rapido sin cambiar la fisica. Se puede correr varias veces.
% El tiempo se iba en reinicios del solver: cada uno obliga a recalcular las derivadas de los cientos de estados del auto.
%   1. Piloto continuo (piloto_e14): sin busqueda del punto mas cercano ni memoria del paso anterior, y sin el auto fantasma de la animacion.
%   2. Temperaturas con 2 masas en vez del circuito de agua de 4 motores de la plantilla (simplificar_termico, ya viene en construir_potencia).
%   3. Los limites de la VCU no detienen el solver: el filtro de 5 ms que tienen delante ya los suaviza.
%   4. Drexler y motor sin quiebres en cero (lib/+ESUS/drexler.ssc y emrax_bamocar.ssc).
if nargin < 1, m = 'sm_car'; end
v = [m '/Vehicle/Vehicle/Powertrain/Power/E14 Emrax Bamocar']; b = find_system(v,'LookUnderMasks','all','FollowLinks','on','RegExp','on','BlockType','^(Saturate|MinMax)$');
for k = 1:numel(b), set_param(b{k},'ZeroCross','off'); end
set_param([m '/Vehicle/Vehicle/Powertrain/Driveline/E14 Cadena Drexler/Drexler'],'eps0','0.2'); set_param(m,'MinimalZcImpactIntegration','on'); piloto_e14(m);
end
