function d = diagrama_e14(ruta)
%DIAGRAMA_E14  Foto de un diagrama de Simulink y donde quedo cada bloque en la foto, para poder pincharlo o escribirle un valor al lado.
%   d.I imagen;  d.b(k).nombre, .ruta y .caja = [x1 y1 x2 y2] en pixeles de la imagen;  d.calzan cuantos bloques confirman la ubicacion
%   d.notas son las cajas de los textos sueltos del diagrama
% Simulink exporta el dibujo corrido respecto de las posiciones de los bloques. El corrimiento se halla comparando con los rectangulos del SVG y gana el que calza con mas bloques.
f = tempname; c = onCleanup(@() borra(f)); print(['-s' ruta],'-dpng','-r120',[f '.png']); print(['-s' ruta],'-dsvg',[f '.svg']); d.I = imread([f '.png']); if ismatrix(d.I), d.I = repmat(d.I,1,1,3); end
s = fileread([f '.svg']); m = str2double(regexp(s,'viewBox="0 0 ([\d.]+) ([\d.]+)"','tokens','once')); t = regexp(s,'matrix\(1,0,0,1,(-?[\d.]+),(-?[\d.]+)\)"><path d="([^"]+)"','tokens'); R = zeros(0,4);
for k = 1:numel(t), v = str2double(regexp(t{k}{3},'-?\d+\.?\d*','match')); if numel(v) < 4 || mod(numel(v),2), continue, end, X = v(1:2:end); Y = v(2:2:end); R(end+1,:) = [str2double(t{k}{1})+min(X) str2double(t{k}{2})+min(Y) max(X)-min(X) max(Y)-min(Y)]; end %#ok<AGROW>
b = find_system(ruta,'SearchDepth',1,'LookUnderMasks','all','FollowLinks','on','MatchFilter',@Simulink.match.allVariants,'type','block'); b = b(~strcmp(b,ruta)); p = zeros(numel(b),4); for k = 1:numel(b), p(k,:) = get_param(b{k},'Position'); end
V = zeros(0,2); for k = 1:size(p,1), i = abs(R(:,3)-(p(k,3)-p(k,1))) < 1.6 & abs(R(:,4)-(p(k,4)-p(k,2))) < 1.6; V = [V; round(R(i,1:2)-p(k,1:2))]; end %#ok<AGROW>
if isempty(V), o = [0 0]; d.calzan = 0; else, [u,~,j] = unique(V,'rows'); n = accumarray(j,1); [d.calzan,i] = max(n); o = u(i,:); end
e = size(d.I,2)/m(1); d.b = struct('nombre',{},'ruta',{},'caja',{},'sub',{});
for k = 1:numel(b), d.b(k) = struct('nombre',strtrim(regexprep(get_param(b{k},'Name'),'\s+',' ')),'ruta',b{k},'caja',(p(k,:)+[o o])*e,'sub',strcmp(get_param(b{k},'BlockType'),'SubSystem')); end
n = find_system(ruta,'FindAll','on','SearchDepth',1,'type','annotation'); d.notas = zeros(numel(n),4); for k = 1:numel(n), d.notas(k,:) = (get_param(n(k),'Position')+[o o])*e; end
end
function borra(f), for x = {'.png','.svg'}, if isfile([f x{1}]), delete([f x{1}]); end, end, end
