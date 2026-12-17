function poner_e14(op)
% Deja sm_car listo para correr el E14 sin piloto. op.v0 [m/s], op.t_pedal [s], op.pedal [0-1], op.aj (ajustes), op.P (datos)
% Para otra maniobra: op.acel, op.freno (pedal 0-1) y op.volante (grados) como matriz [tiempo; valor] de 6 columnas.
if nargin < 1, op = struct; end
d = struct('v0',1,'t_pedal',1,'pedal',1,'aj',ajustes_e14,'P',esus_params); f = fieldnames(op); for k = 1:numel(f), d.(f{k}) = op.(f{k}); end
m = 'sm_car'; P = d.P; evalin('base','Vehicle_data_dwpushrod;'); sm_car_config_maneuver(m,'WOT Braking');
V = datos_auto_e14(evalin('base','Vehicle'),P,d.aj); r = P.rueda.radio; V.Powertrain.Power.E14.motor.w0 = P.trans.relacion*d.v0/r; assignin('base','Vehicle',V);
I = evalin('base','Init'); I.Chassis.vChassis.Value = [d.v0 0 0]; I.Chassis.sChassis.Value(3) = 0; for a = {'Axle1','Axle2'}, I.(a{1}).nWheel.Value = [d.v0/r d.v0/r r]; end, assignin('base','Init',I);
M = evalin('base','Maneuver'); M.Accel.t.Value = [0 d.t_pedal d.t_pedal+0.01 199 199.5 200]; M.Accel.rPedal.Value = d.pedal*[0 0 1 1 1 1]; M.Brake.t.Value = [0 1 2 3 4 200]; M.Brake.rPedal.Value = zeros(1,6); M.Steer.t.Value = [0 1 2 3 4 200]; M.Steer.aWheel.Value = zeros(1,6);
if isfield(d,'acel'), M.Accel.t.Value = d.acel(1,:); M.Accel.rPedal.Value = d.acel(2,:); end
if isfield(d,'freno'), M.Brake.t.Value = d.freno(1,:); M.Brake.rPedal.Value = d.freno(2,:); end
if isfield(d,'volante'), M.Steer.t.Value = d.volante(1,:); M.Steer.aWheel.Value = d.volante(2,:)*pi/180; end
assignin('base','Maneuver',M);
K = evalin('base','Control'); T0 = max(V.Powertrain.Power.E14.tabla.Tm(:)); K.Default.maxTrqRequest = T0; K.Default.pcnt_torque_on_f = 0; assignin('base','Control',K);   % pedal a fondo = torque maximo, todo atras
set_param([m '/Controller/Default/Power Control'],'trq_rate_up','5000'); sm_car_config_vehicle(m,false);
q = {'Powertrain/Power',V.Powertrain.Power.class.Value;'Powertrain/Driveline',V.Powertrain.Driveline.class.Value;'Chassis/Body/Body Geometry',V.Chassis.Body.BodyGeometry.class.Value};   % al simular se elige solo; aqui se adelanta para que el diagrama muestre el E14
for k = 1:3, set_param([m '/Vehicle/Vehicle/' q{k,1}],'LabelModeActiveChoice',q{k,2}); end
d = get_param([m '/Vehicle'],'MaskDisplay'); set_param([m '/Vehicle'],'MaskDisplay',[d ' ']); set_param([m '/Vehicle'],'MaskDisplay',d);      % vuelve a dibujar la foto del auto en el bloque
end
