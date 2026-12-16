function V = carroceria_e14(V, cual)
% Elige que carroceria se ve en la animacion: 'E14' (la nuestra) o 'plantilla'. No cambia masas, suspension ni aerodinamica.
if nargin < 2, cual = 'E14'; end
B = V.Chassis.Body.BodyGeometry;
if strcmp(cual,'E14'), B.class.Value = 'CAD_FSAE_E14'; B.sOffset.Value = [0 0 0]; B.aOffset.Value = [0 0 0]; B.Color.Value = [0.75 0.08 0.10]; B.AeroColor.Value = [0.10 0.10 0.11];
else, B.class.Value = 'CAD_FSAE_Achilles'; B.sOffset.Value = [-0.5375 0 0]; B.aOffset.Value = [0 0 0]; B.Color.Value = [0.1 0.5 0.9]; B.AeroColor.Value = [0.095 0.2 0.3]; end
V.Chassis.Body.BodyGeometry = B;
end
