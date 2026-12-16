function aj = ajustes_e14()
% Lo que se ajusta para que el auto pese lo que dice la planilla: masa y centro de la carroceria, y precarga de resortes.
% Sale de calibrar_e14.m. Si no existe el archivo, parte de la estimacion en papel.
f = fullfile(fileparts(mfilename('fullpath')),'ajustes_e14.json');
if isfile(f), aj = jsondecode(fileread(f)); aj.xp = aj.xp(:)'; aj.c = aj.c(:)'; return, end
P = esus_params; h = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')),'..','trasplante','suspension','puntos_e14.json'))); g = 9.80665;
mr = [h.resultado.x1.mr(2) h.resultado.x2.mr(2)]; K = [P.susp.k_del P.susp.k_tra]; ms = [143.1-26.2 174.9-35.8]/2; kw = K.*mr.^2; z = [P.susp.zeta_comp_del+P.susp.zeta_ext_del P.susp.zeta_comp_tra+P.susp.zeta_ext_tra]/2;
aj = struct('m_carroceria',245,'x_cg',-0.87,'z_cg',0.357,'xp',ms*g./mr./K,'c',z.*2.*sqrt(kw.*ms)./mr.^2);   % amortiguador lineal: promedio de comprimir y extender
end
