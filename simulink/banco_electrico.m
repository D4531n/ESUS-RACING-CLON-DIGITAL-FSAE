function r = banco_electrico()
% Prueba 4: la variante electrica real del modelo, sola, con un eje que impone el giro. 12 puntos de regimen.
m = 'banco_tren_electrico'; if bdIsLoaded(m), close_system(m,0); end
new_system(m); assignin('base','Powertrain',evalin('base','Vehicle.Powertrain'));
add_block('sm_car/Vehicle/Vehicle/Powertrain/Power/E14 Emrax Bamocar',[m '/Tren'],'Position',[400 100 560 260]);
rpm = [100 100 2000 3000 3500 4000 4500 5000 5000 5500 6000 6000]; Tq = [50 400 100 250 60 250 250 30 250 250 80 250]; n = numel(rpm); h = 0.3; e = 0.05;
t = reshape([(0:n-1)*h+e; (1:n)*h],1,[]); assignin('base','banco_w',[[0 t]' [rpm(1) repelem(rpm,2)]'*pi/30]); assignin('base','banco_T',[[0 t]' [Tq(1) repelem(Tq,2)]']);
A = @(b,q,p,varargin) add_block(b,[m '/' q],'Position',p,varargin{:});
A('simulink/Sources/From Workspace','giro',[30 30 110 60],'VariableName','banco_w'); A('simulink/Sources/From Workspace','torque',[30 130 110 160],'VariableName','banco_T');
A('simulink/Math Operations/Gain','mitad',[140 110 170 140],'Gain','0.5'); A('simulink/Math Operations/Gain','mitad2',[140 160 170 190],'Gain','0.5'); A('simulink/Sources/Constant','nada',[30 230 60 250],'Value','0');
A('simulink/Signal Routing/Bus Creator','ctrl',[220 110 225 200]);
A('nesl_utility/Simulink-PS Converter','a fisico',[150 35 180 55],'Unit','rad/s','FilteringAndDerivatives','filter','InputFilterTimeConstant','0.002'); A('fl_lib/Mechanical/Mechanical Sources/Ideal Angular Velocity Source','motriz',[230 20 270 60]); A('fl_lib/Mechanical/Rotational Elements/Mechanical Rotational Reference','tierra',[300 70 320 90]);
A('nesl_utility/Solver Configuration','solver',[300 290 340 320]); A('sm_car/Vehicle/Vehicle/Powertrain/Power/E14 Emrax Bamocar/Simscape Bus','ejes',[330 20 335 90]);
H = @(b) get_param([m '/' b],'PortHandles'); L = @(a,b) add_line(m,a,b,'autorouting','smart'); T = H('Tren'); G = H('giro'); F = H('a fisico'); S = H('motriz'); X = H('tierra'); B = H('ejes'); C = H('ctrl'); Q = H('torque'); Z = H('mitad'); N = H('nada'); K = H('solver');
L(G.Outport,F.Inport); Y = H('mitad2'); L(Q.Outport,Z.Inport); L(Q.Outport,Y.Inport); L(Z.Outport,C.Inport(1)); L(Y.Outport,C.Inport(2)); set_param(Z.Outport,'Name','MMotorL2Demand'); set_param(Y.Outport,'Name','MMotorR2Demand'); L(C.Outport,T.Inport(1)); L(N.Outport,T.Inport(2));
% fuente de velocidad: se identifica cada puerto por nombre de posicion (R, C, S)
L(S.LConn(1),B.LConn(3)); L(S.RConn(2),X.LConn(1)); L(F.RConn(1),S.RConn(1)); L(B.RConn(1),T.LConn(1)); L(K.RConn(1),S.LConn(1));
o = add_line(m,T.Outport(1),getfield(get_param(add_block('simulink/Sinks/Out1',[m '/sal'],'Position',[640 170 670 184]),'PortHandles'),'Inport')); set_param(T.Outport(1),'DataLogging','on','DataLoggingName','OutP','DataLoggingNameMode','Custom'); %#ok
set_param(m,'Solver','ode23t','StopTime',num2str(n*h),'RelTol','1e-6','MaxStep','5e-3','SignalLogging','on','SignalLoggingName','lg','ReturnWorkspaceOutputs','on');
s = sim(m); O = s.lg.get('OutP').Values; ti = (1:n)'*h-0.01; g = @(q) interp1(q.Time,squeeze(q.Data),ti);
r = table(rpm',Tq',g(O.MotorL2.trq),g(O.Battery.v),g(O.Battery.Power),g(O.E14.Ifase),g(O.E14.calor),'VariableNames',{'rpm','Tpedido','T','V','P','Ifase','calor'});
tt = O.Battery.Power.Time; r.Properties.UserData = struct('Pmax',max(squeeze(O.Battery.Power.Data)),'pasos',numel(tt));
save_system(m, fullfile(fileparts(mfilename('fullpath')),[m '.slx'])); writetable(r, fullfile(fileparts(mfilename('fullpath')),'resultados','p4_banco.csv'));
end
