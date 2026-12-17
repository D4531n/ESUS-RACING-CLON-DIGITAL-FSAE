function pista = esus_pista(nombre, ds)
%ESUS_PISTA  Lee pistas/<nombre>.csv (largo_m, radio_m, sentido) y entrega la curvatura cada ds metros.
persistent leidas, if isempty(leidas), leidas = containers.Map; end   % leer el archivo es lo lento: cada pista se lee una vez, o de nuevo si cambia
if nargin < 2, ds = 0.1; end
f = fullfile(fileparts(fileparts(mfilename('fullpath'))),'pistas',[nombre '.csv']);
a = dir(f); if isempty(a), error('clon:pista','No existe pistas/%s.csv',nombre); end, c = sprintf('%s %.10f',nombre,a.datenum); if ~isKey(leidas,c), x = textscan(fileread(f),'%f%f%f','Delimiter',',','HeaderLines',1); leidas(c) = struct('largo_m',x{1},'radio_m',x{2}); end
t = leidas(c); L = t.largo_m; k = zeros(size(L)); c = t.radio_m > 0; k(c) = 1./t.radio_m(c);
fin = cumsum(L); s = (ds/2:ds:fin(end))'; i = min(discretize(s,[0; fin]),numel(L));
pista = struct('nombre',nombre,'ds',fin(end)/numel(s),'s',s,'kap',k(i),'largo',fin(end));
end
