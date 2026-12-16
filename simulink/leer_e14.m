function r = leer_e14(nombre)
% Lee logsout_sm_car del espacio base, lo deja en columnas, guarda resultados/<nombre>.mat y devuelve un resumen.
L = evalin('base','logsout_sm_car'); B = L.get('VehBus').Values;
d = struct('t',B.World.x.Time); g = @(s) llevar(s, d.t); W = B.World;
for k = {'x','y','z','vx','vy','aYaw','aPitch','aRoll','gx','gy','nYaw'}, if isfield(W,k{1}), d.(k{1}) = g(W.(k{1})); end, end
d.Power = aplana(B.Power, g, struct(), ''); d.Driveline = aplana(B.Driveline, g, struct(), ''); d.Chassis = aplana(B.Chassis, g, struct(), '');
d.s = cumtrapz(d.t, d.vx); r.datos = d; r.reloj_s = NaN; r.t_fin = d.t(end); r.vmax_kmh = 3.6*max(d.vx); r.t75 = NaN; r.v75_kmh = NaN;
i = find(d.s >= 75, 1);
if ~isempty(i), r.t75 = interp1(d.s(i-1:i),d.t(i-1:i),75); r.v75_kmh = 3.6*interp1(d.s(i-1:i),d.vx(i-1:i),75); end
c = fullfile(fileparts(mfilename('fullpath')),'resultados'); if ~isfolder(c), mkdir(c); end
save(fullfile(c,[nombre '.mat']),'r');
end
function y = llevar(s, t)
v = squeeze(double(s.Data)); if isscalar(v), y = v*ones(size(t)); else, y = reshape(interp1(s.Time,v,t,'linear','extrap'),[],1); end
end
function o = aplana(b, g, o, pre)
f = fieldnames(b);
for k = 1:numel(f)
    v = b.(f{k}); n = [pre f{k}];
    if isstruct(v), o = aplana(v, g, o, [n '_']);
    elseif isa(v,'timeseries') && numel(v.Data) == numel(v.Time), o.(n) = g(v); end
end
end
