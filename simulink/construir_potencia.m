function construir_potencia(mdl)
% Agrega a la ranura Power la variante E14_Emrax_Bamocar, al lado de la original (que no se toca).
% Pack directo a la barra (sin convertidor) -> Bamocar + EMRAX -> rotor -> eje hacia la transmision.
R = [mdl '/Vehicle/Vehicle/Powertrain/Power']; src = [R '/Electric L1 R1 L2 R2']; d = [R '/E14 Emrax Bamocar'];
if getSimulinkBlockHandle(d) ~= -1, delete_block(d); end
p = get_param(src,'Position'); add_block(src,d,'Position',p+[0 160 0 160],'VariantControl','E14_Emrax_Bamocar');
borra_lineas(d); for b = {'Motor L1','Motor R1','Motor L2','Motor R2','In Bus Element1','In Bus Element4','ERef DC Bus'}, delete_block([d '/' b{1}]); end
L = @(a,b) add_line(d,a,b,'autorouting','smart'); pos = @(b,q) set_param([d '/' b],'Position',q);

% --- pack: se saca el convertidor de 650 V
set_param([d '/Battery'],'Name','Pack 100S1P'); k = [d '/Pack 100S1P']; borra_lineas(k); delete_block([k '/DC-DC Converter']); delete_block([k '/HConv']);
K = @(b) get_param([k '/' b],'PortHandles'); u = @(a,b) add_line(k,a,b,'autorouting','smart');
B = K('Battery'); S = K('Sensor VI'); E = K('ERef Battery'); X = K('PS-Simulink Converter3'); F = K('Filter'); G = K('Gain2'); Q = K('Bus Selector'); M = K('Product1');
mas = K('+'); men = K('-'); HB = K('HBatt');
u(B.LConn(1),S.LConn(1)); u(B.RConn(1),E.LConn(1)); u(S.RConn(2),E.LConn(1)); u(S.RConn(1),mas.RConn(1)); u(men.RConn(1),E.LConn(1)); u(B.LConn(2),X.LConn(1)); u(B.RConn(2),HB.RConn(1));
o = @(n) getfield(K(n),'Inport'); %#ok<GFLD>
u(X.Outport,F.Inport); u(F.Outport,G.Inport); u(G.Outport,o('Out Bus Element1')); u(S.Outport,Q.Inport);
u(Q.Outport(1),M.Inport(1)); u(Q.Outport(1),o('Out Bus Element6')); u(Q.Outport(2),M.Inport(2)); u(Q.Outport(2),o('Out Bus Element7')); u(M.Outport,o('Out Bus Element5'));

% --- componentes propios
c = componente(d,'EMRAX 228 + Bamocar D3','ESUS.emrax_bamocar',[560 200 700 400]);
for q = {'w_t','Power.E14.tabla.w';'V_t','Power.E14.tabla.V';'x_t','Power.E14.tabla.x';'Tm_t','Power.E14.tabla.Tm';'I_t','Power.E14.tabla.I';'tau','Power.E14.motor.tau';'Rs','Power.E14.tabla.Rs'; ...
         'kl','Power.E14.motor.perd_lineal';'kc','Power.E14.motor.perd_cuad';'P0','Power.E14.inv.perd_fija';'ki','Power.E14.inv.perd_lineal';'Cdc','Power.E14.inv.C_barra';'v','Power.E14.bat.Voc'}', set_param(c,q{1},q{2}); end
a = componente(d,'Auxiliares 12 V','ESUS.carga_auxiliar',[330 420 390 480]); set_param(a,'P','Power.E14.aux.P');
add_block('fl_lib/Mechanical/Rotational Elements/Inertia',[d '/Rotor'],'Position',[790 150 830 190],'inertia','Power.E14.motor.J','w_specify','on','w_priority','High','w','Power.E14.motor.w0','w_unit','rad/s');
add_block('fl_lib/Mechanical/Rotational Elements/Mechanical Rotational Reference',[d '/Carcasa'],'Position',[790 225 815 250]);
add_block('fl_lib/Electrical/Electrical Elements/Electrical Reference',[d '/Negativo'],'Position',[410 500 430 520]);

% --- VCU
v = vcu(d);
% --- conversores
sp = add_block('nesl_utility/Simulink-PS Converter',[d '/a fisico'],'Position',[500 120 530 140],'Unit','N*m');
nom = {'w','T','Ifase','calor'}; un = {'rad/s','N*m','A','W'}; ps = zeros(1,4);
for j = 1:4, ps(j) = add_block('nesl_utility/PS-Simulink Converter',[d '/leer ' nom{j}],'Position',[790 285+35*(j-1) 820 300+35*(j-1)],'Unit',un{j}); end

ph = @(b) get_param(b,'PortHandles'); C = ph(c); A = ph(a); V = ph(v); P = ph(k); J = ph([d '/Rotor']); SB = ph([d '/Simscape Bus']); T = ph([d '/Thermal']);
NG = ph([d '/Negativo']); CA = ph([d '/Carcasa']); SP = ph(sp); for j = 1:4, W(j) = ph(ps(j)); end %#ok
% electrico
L(P.RConn(1),C.LConn(1)); L(P.RConn(2),C.LConn(2)); L(P.RConn(1),A.LConn(1)); L(P.RConn(2),A.RConn(1)); L(P.RConn(2),NG.LConn(1));
% mecanico: el motor ocupa el lugar ShaftL2 del bus de ejes; los otros tres quedan libres
L(C.RConn(1),J.LConn(1)); L(C.RConn(1),SB.LConn(3)); L(C.RConn(2),CA.LConn(1));
% termico: el calor del motor entra donde estaba el motor L2
L(P.LConn(1),T.RConn(1)); L(C.LConn(3),T.LConn(4)); AT = ph([d '/Ambient Temperature']); L(AT.LConn(1),T.RConn(2));
% senales
I2 = ph([d '/In Bus Element2']); I3 = ph([d '/In Bus Element3']);
L(I2.Outport,V.Inport(1)); L(I3.Outport,V.Inport(2)); L(V.Outport(1),SP.Inport); L(SP.RConn(1),C.LConn(4));
for j = 1:4, L(C.RConn(2+j),W(j).LConn(1)); end
L(W(1).Outport,V.Inport(3)); L(W(2).Outport,V.Inport(4)); L(P.Outport(1),V.Inport(5));
VB = ph([d '/VehBus']); TE = ph([d '/Terminator']); L(VB.Outport,TE.Inport); RF = ph([d '/Reference Frame']); RE = ph([d '/Ref']); L(RF.RConn(1),RE.RConn(1)); SH = ph([d '/Shafts']); L(SB.RConn(1),SH.RConn(1));
% salidas que el resto del modelo espera: el motor unico informa en MotorL2; MotorR2 lleva solo el giro
sel = add_block('simulink/Signal Routing/Bus Selector',[d '/corriente'],'Position',[900 470 905 500],'OutputSignals','i'); SE = ph(sel); L(P.Outport(1),SE.Inport);
for j = 1:3, Z(j) = ph(add_block('simulink/Sources/Constant',[d '/cero ' num2str(j)],'Value','0','Position',[880 560+35*j 900 575+35*j])); end %#ok   % uno por senal: w, trq, i
b1 = bus(d,'bus motor',{'w','trq','i'},[960 280 965 340]); conecta(d,b1,[W(1).Outport W(2).Outport SE.Outport],{'w','trq','i'});
b2 = bus(d,'bus sin motor R2',{'w','trq','i'},[960 380 965 440]); conecta(d,b2,[W(1).Outport Z(2).Outport Z(3).Outport],{'w','trq','i'});
b3 = bus(d,'bus sin motor',{'w','trq','i'},[960 560 965 620]); conecta(d,b3,[Z(1).Outport Z(2).Outport Z(3).Outport],{'w','trq','i'});
b4 = bus(d,'bus E14',{'Tpedido','Torden','Plimite','Ifase','calor'},[960 660 965 760]); conecta(d,b4,[V.Outport(2) V.Outport(1) V.Outport(3) W(3).Outport W(4).Outport],{'Tpedido','Torden','Plimite','Ifase','calor'});
add_block([d '/Out Bus Element'],[d '/Out Bus Element6'],'Element','E14');
pr = {'Out Bus Element',b1;'Out Bus Element1',b2;'Out Bus Element2',b3;'Out Bus Element5',b3;'Out Bus Element6',b4}; y = [305 405 560 600 705];
for j = 1:5, pos(pr{j,1},[1040 y(j) 1050 y(j)+10]); h = ph(pr{j,2}); g = ph([d '/' pr{j,1}]); L(h.Outport,g.Inport); end
g = ph([d '/Out Bus Element4']); L(P.Outport(1),g.Inport); pos('Out Bus Element4',[1040 525 1050 535]); g = ph([d '/Out Bus Element3']); L(T.Outport(1),g.Inport); pos('Out Bus Element3',[1040 850 1050 860]);
pos('Pack 100S1P',[120 240 240 360]); pos('Thermal',[560 820 700 960]); pos('Simscape Bus',[880 160 885 220]); pos('Shafts',[930 183 960 197]); pos('Reference Frame',[880 80 910 110]); pos('Ref',[940 88 970 102]);
pos('In Bus Element2',[60 80 70 90]); pos('In Bus Element3',[60 110 70 120]); pos('VehBus',[60 40 70 50]); pos('Terminator',[130 35 150 55]); pos('Ambient Temperature',[780 900 820 940]);
simplificar_termico(d);
end
% ---------------------------------------------------------------- piezas
function v = vcu(d)
v = [d '/VCU E14']; add_block('built-in/Subsystem',v,'Position',[300 60 430 190]); e = {'Tped_izq','Tped_der','w','T','pack'}; s = {'Torden','Tpedido','Plimite'};
for j = 1:5, add_block('built-in/Inport',[v '/' e{j}],'Position',[30 40+60*j 60 54+60*j]); end
for j = 1:3, add_block('built-in/Outport',[v '/' s{j}],'Position',[900 40+90*j 930 54+90*j]); end
A = @(t,n,q,varargin) add_block(t,[v '/' n],'Position',q,varargin{:});
A('built-in/Sum','Torque pedido',[120 110 150 160],'Inputs','++'); A('simulink/Signal Routing/Bus Selector','Pbat',[90 335 95 365],'OutputSignals','Power');
A('built-in/TransferFcn','Lectura de giro 2 ms',[85 212 130 242],'Numerator','1','Denominator','[0.002 1]');
A('built-in/Product','P mecanica',[150 225 180 285]); A('built-in/Sum','Perdidas',[240 270 270 340],'Inputs','-+');
A('built-in/TransferFcn','Filtro 5 ms',[310 285 370 325],'Numerator','1','Denominator','[0.005 1]');
A('built-in/Constant','Limite 80 kW',[300 380 390 410],'Value','Power.E14.vcu.P_regla'); A('built-in/Constant','Limite del BMS',[300 430 390 460],'Value','Power.E14.vcu.P_bms');
A('built-in/MinMax','Manda el menor',[430 385 460 455],'Function','min','Inputs','2'); A('built-in/Sum','P para el eje',[500 310 530 380],'Inputs','-+');
A('built-in/Saturate','Sin frenar',[560 330 590 360],'UpperLimit','inf','LowerLimit','0'); A('built-in/Saturate','w minima',[430 215 460 245],'UpperLimit','inf','LowerLimit','10');
A('built-in/Product','Torque permitido',[640 280 670 340],'Inputs','*/'); A('built-in/MinMax','Torque a pedir',[760 120 790 180],'Function','min','Inputs','2');
A('built-in/Saturate','Solo traccion',[640 125 670 155],'UpperLimit','inf','LowerLimit','0');
w = {'Tped_izq/1','Torque pedido/1';'Tped_der/1','Torque pedido/2';'w/1','Lectura de giro 2 ms/1';'Lectura de giro 2 ms/1','P mecanica/1';'T/1','P mecanica/2';'pack/1','Pbat/1';'P mecanica/1','Perdidas/1';'Pbat/1','Perdidas/2';'Perdidas/1','Filtro 5 ms/1'; ...
 'Limite 80 kW/1','Manda el menor/1';'Limite del BMS/1','Manda el menor/2';'Filtro 5 ms/1','P para el eje/1';'Manda el menor/1','P para el eje/2';'P para el eje/1','Sin frenar/1';'Sin frenar/1','Torque permitido/1'; ...
 'Lectura de giro 2 ms/1','w minima/1';'w minima/1','Torque permitido/2';'Torque pedido/1','Solo traccion/1';'Solo traccion/1','Torque a pedir/1';'Torque permitido/1','Torque a pedir/2';'Torque a pedir/1','Torden/1';'Torque pedido/1','Tpedido/1';'Manda el menor/1','Plimite/1'};
for j = 1:size(w,1), add_line(v,w{j,1},w{j,2},'autorouting','smart'); end
v = getSimulinkBlockHandle(v);
end
function h = componente(d,n,f,q), h = add_block('nesl_utility/Simscape Component',[d '/' n],'Position',q); set_param(h,'SourceFile',f); end
function h = bus(d,n,s,q), h = add_block('simulink/Signal Routing/Bus Creator',[d '/' n],'Position',q,'Inputs',num2str(numel(s))); end
function conecta(d,b,o,s)
h = get_param(b,'PortHandles');
for j = 1:numel(o)
    add_line(d,o(j),h.Inport(j),'autorouting','smart');
    if ~strcmp(get_param(get_param(o(j),'Parent'),'BlockType'),'BusSelector'), set_param(o(j),'Name',s{j}); end   % el nombre de la senal es el del campo
end
end
function borra_lineas(s)
l = find_system(s,'FindAll','on','SearchDepth',1,'LookUnderMasks','all','FollowLinks','on','type','line'); for x = l', try, delete_line(x); catch, end, end
end
