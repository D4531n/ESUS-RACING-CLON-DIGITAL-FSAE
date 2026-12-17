function h = dibujar_auto(ax, color, fantasma)
%DIBUJAR_AUTO  El E14 en 3D: fuselaje, piso y chasis del CAD (carroceria/*.STL) con menos triangulos, y ruedas simples del tamano del neumatico.
%   h.raiz mueve el auto, h.caja lo inclina, h.r son las ruedas. Origen en el suelo, bajo el eje delantero.
persistent m
if isempty(m)
    d = fullfile(fileparts(fileparts(mfilename('fullpath'))),'carroceria'); liviano = fullfile(d,'E14_liviano.mat'); if isfile(liviano), m = load(liviano).m; end   % se arma una vez; si cambia el CAD, borra ese archivo
end
if isempty(m)
    q = {'E14_Fuselaje',9000;'E14_Piso',1500;'E14_Chasis',6000}; w = warning('off','all'); lm = onCleanup(@() warning(w)); m = cell(1,3);
    for i = 1:3, t = stlread(fullfile(d,[q{i,1} '.STL'])); [v,~,j] = unique(round(t.Points,4),'rows'); m{i} = reducepatch(struct('faces',j(t.ConnectivityList),'vertices',v),q{i,2}); m{i}.vertices = single(m{i}.vertices); end, save(liviano,'m');
end
h.raiz = hgtransform('Parent',ax); h.caja = hgtransform('Parent',h.raiz); o = {'EdgeColor','none','AmbientStrength',0.35,'SpecularStrength',0.6,'SpecularExponent',18};
if fantasma
    patch(m{1},'Parent',h.caja,'FaceColor',color,'FaceAlpha',0.28,o{:}); patch(m{2},'Parent',h.caja,'FaceColor',color,'FaceAlpha',0.28,o{:});
else
    h.pintura = patch(m{1},'Parent',h.caja,'FaceColor',color,'FaceLighting','gouraud',o{:}); patch(m{2},'Parent',h.caja,'FaceColor',[.10 .10 .11],'FaceLighting','gouraud',o{:}); patch(m{3},'Parent',h.caja,'FaceColor',[.30 .31 .34],'FaceLighting','flat',o{:});
end
R = 0.27; b = 0.0975; a = linspace(0,2*pi,29)'; perfil = [0.165 -b; 0.25 -b; R -0.07; R 0.07; 0.25 b; 0.165 b]; n = size(perfil,1); V = zeros(29*n,3); for i = 1:n, V((i-1)*29+(1:29),:) = [perfil(i,1)*cos(a) perfil(i,2)+0*a perfil(i,1)*sin(a)]; end
F = zeros(0,4); for i = 1:n-1, k = (i-1)*29+(1:28)'; F = [F; k k+1 k+30 k+29]; end %#ok<AGROW>
g = (0:9)'*2*pi/10; rr = 0.165*(mod((0:9)',2) == 0)+0.05*(mod((0:9)',2) == 1); E = [rr.*cos(g) 0*g rr.*sin(g)]; pos = [0 0.625 0; 0 -0.625 0; -1.6 0.625 0; -1.6 -0.625 0];
for i = 1:4
    h.r(i) = hgtransform('Parent',h.raiz); if fantasma, patch('Parent',h.r(i),'Vertices',V,'Faces',F,'FaceColor',color,'FaceAlpha',0.22,'EdgeColor','none'); continue, end
    patch('Parent',h.r(i),'Vertices',V,'Faces',F,'FaceColor',[.07 .07 .075],'FaceLighting','gouraud',o{:}); s = sign(pos(i,2)); patch('Parent',h.r(i),'Vertices',E+[0 s*0.085 0],'Faces',1:10,'FaceColor',[.75 .76 .79],o{:});
end
h.pos = pos; h.giro = 0; poner_auto(h,0,0,0,0,0,0);
end
