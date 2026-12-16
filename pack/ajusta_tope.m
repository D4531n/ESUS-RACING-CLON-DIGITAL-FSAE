function [R, a] = ajusta_tope(celda, S, Pn, op)
%AJUSTA_TOPE  Busca el tope de potencia con que termina los 22 km dejando la reserva pedida (10 %). Si alcanza a fondo, devuelve a fondo.
%   [R,a] = ajusta_tope('P50B',100,4)    R = con el tope;  a = a fondo
if nargin < 4, op = struct; end
res = 0.10; if isfield(op,'reserva'), res = op.reserva; end
op.tope = 80e3; a = endurance_e14(celda,S,Pn,op); R = a; if a.termina && a.z_fin >= res, return, end
op.mapas = a.mapas; lo = 6e3; hi = 80e3; R = [];                  % los mapas del motor no dependen del tope: se calculan una vez
f = @(r) r.z_fin*r.termina + (r.km/22-1)*(~r.termina) - res;       % positivo = sobra carga
x = 20e3;
for k = 1:25
    op.tope = x; r = endurance_e14(celda,S,Pn,op); op.mapas = r.mapas; y = f(r);
    if y >= 0, lo = x; ylo = y; R = r; else, hi = x; yhi = y; end
    if ~isempty(R) && (y >= 0 && y < 5e-4 || hi-lo < 20), break, end
    if exist('ylo','var') && exist('yhi','var') && r.termina, x = lo + (hi-lo)*min(0.9,max(0.1,(ylo-2e-4)/(ylo-yhi))); else, x = (lo+hi)/2; end
end
end
