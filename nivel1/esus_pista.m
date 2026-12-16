function pista = esus_pista(nombre, ds)
%ESUS_PISTA  Lee pistas/<nombre>.csv (largo_m, radio_m, sentido) y entrega la curvatura cada ds metros.
if nargin < 2, ds = 0.1; end
f = fullfile(fileparts(fileparts(mfilename('fullpath'))),'pistas',[nombre '.csv']);
t = readtable(f); L = t.largo_m; k = zeros(size(L)); c = t.radio_m > 0; k(c) = 1./t.radio_m(c);
fin = cumsum(L); s = (ds/2:ds:fin(end))'; i = min(discretize(s,[0; fin]),numel(L));
pista = struct('nombre',nombre,'ds',fin(end)/numel(s),'s',s,'kap',k(i),'largo',fin(end));
end
