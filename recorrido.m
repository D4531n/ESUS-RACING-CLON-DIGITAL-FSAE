%[text] # Visita guiada al clon digital del E14
%[text] El clon es el E14 escrito en ecuaciones. Le cambias algo, como la batería o la relación de la cadena, y te dice qué pasa en la pista antes de fabricarlo o comprarlo.
%[text] **Cómo se usa:** pon el cursor en una sección, aprieta Ctrl+Enter y mira el resultado. Puedes cambiar cualquier número y volver a correr esa sección. Corre las secciones en orden la primera vez.
%[text] Solo necesita MATLAB. No hace falta Simulink ni entender todos los archivos: aquí se usan seis funciones.
%[text] - `esus_params`: los datos del auto
%[text] - `esus_motor`: lo que puede dar el motor
%[text] - `esus_pista`: una pista
%[text] - `esus_vuelta`: una vuelta completa
%[text] - `endurance_e14`: los 22 km, hasta que la batería se acabe
%[text] - `ajusta_tope`: con qué límite de potencia la batería alcanza \
iniciar
%%
%[text] ## 1. El auto son datos
%[text] Todos los datos del E14 están en un solo archivo, `esus_params.m`. Cada uno dice de dónde sale.
%[text] Fíjate en la columna **estado**. *hoja* es el dato del fabricante. *cad* sale del modelo 3D o del CFD. *declarado* viene de la planilla de diseño y falta comprobarlo en el auto. *supuesto* quiere decir que nadie lo ha medido, así que es el primero del que hay que dudar.
[P,T] = esus_params;
mostrar = {'auto.masa','auto.frac_trasera','aero.Cd','rueda.mu_y','rueda.radio','trans.relacion','trans.eficiencia'};
disp(T(ismember(T.nombre,mostrar),{'nombre','valor','unidad','estado','fuente'}))
%%
%[text] ## 2. Lo que puede dar el motor
%[text] El EMRAX 228 por sí mismo podría dar más torque, pero manda el eslabón más débil: el inversor Bamocar entrega hasta 285 A, y el reglamento no deja pasar de 80 kW.
%[text] Arriba está el torque y abajo la potencia. A la izquierda el límite es la corriente. A la derecha el voltaje de la batería ya no alcanza y el torque se cae.
M = esus_motor(P);
rpm = M.w(:)*30/pi; kW = M.Tmax(:).*M.w(:)/1e3;
fprintf('Torque máximo: %.0f N·m.  Potencia máxima en el eje: %.0f kW\n',max(M.Tmax),max(kW))
figure('Name','Motor','Theme','light'); tiledlayout(2,1,'TileSpacing','compact');
nexttile; plot(rpm,M.Tmax(:),'LineWidth',1.5); ylabel('Torque [N·m]'); grid on
nexttile; plot(rpm,kW,'LineWidth',1.5); ylabel('Potencia [kW]'); xlabel('Vueltas por minuto'); grid on
%%
%[text] ## 3. Una vuelta
%[text] El clon recorre la pista metro a metro. En cada curva calcula la velocidad que aguantan los neumáticos. Entre curvas acelera con el motor y frena lo más tarde posible.
%[text] Los valles del gráfico son curvas y los peaks son el final de las rectas. La pista es el endurance de Michigan 2019.
P = esus_params('rueda.mu_y',1.25);      % agarre en curva, en g. Prueba 1.1 o 1.4
pista = esus_pista('endurance_michigan_2019');
V = esus_vuelta(P,M,pista,'cerrada',true);
k = 1:numel(V.dt); metros = cumsum(V.v(k).*V.dt(k));
fprintf('Vuelta de %.0f m en %.1f s. Máxima de %.0f km/h. Gasta %.2f kWh\n',pista.largo,V.t,3.6*max(V.v),V.E_kWh)
figure('Name','Una vuelta','Theme','light'); plot(metros,3.6*V.v(k),'LineWidth',1.2); xlabel('Distancia [m]'); ylabel('Velocidad [km/h]'); grid on
%%
%[text] ## 4. ¿Qué batería termina los 22 km?
%[text] Esta es la pregunta que dio origen al clon: reemplazar las LiPo por celdas Molicel.
%[text] Una batería se nombra por cómo va conectada. **100S4P** son 100 grupos en serie, que suman el voltaje, y 4 celdas en paralelo en cada grupo, que suman la corriente y la energía.
%[text] Cambia `paralelo` por 3 o 5 y corre de nuevo. Mira cuánto pesa y hasta dónde llega.
paralelo = 4;
fondo = endurance_e14('P50B',100,paralelo);
ahorro = ajusta_tope('P50B',100,paralelo);
lipo = endurance_e14('MELASTA',100,1);
fprintf(['Molicel 100S%dP: %.1f kWh y %.1f kg de celdas\n  A fondo llega a %.1f km de 22. Las LiPo de hoy, como nuevas, a %.1f km\n' ...
    '  Para terminar hay que limitar la potencia a %.0f kW\n  Sin ventilar, las celdas suben %.0f °C. El reglamento no deja pasar de 60 °C\n'], ...
    paralelo,fondo.kWh_pack,fondo.kg_celdas,fondo.km,lipo.km,ahorro.tope_kW,ahorro.dT)
figure('Name','Batería','Theme','light'); hold on; grid on
plot(lipo.tabla.vuelta,100*lipo.tabla.carga,'o-'); plot(fondo.tabla.vuelta,100*fondo.tabla.carga,'o-'); plot(ahorro.tabla.vuelta,100*ahorro.tabla.carga,'o-');
xlabel('Vuelta'); ylabel('Carga que queda [%]'); legend('LiPo de hoy, a fondo','Molicel, a fondo','Molicel, con límite de potencia','Location','northeast'); ylim([0 115])
%%
%[text] ## 5. Cambia un dato y mira qué pasa
%[text] Aquí se prueba la relación de la cadena en autocross. Con poca relación el auto sale lento. Con mucha, el motor llega a su tope de vueltas antes de tiempo. El mejor valor está en la parte más baja de la curva. El E14 declara 3,2.
%[text] Ojo con sacar la conclusión muy rápido: el resultado depende del agarre de los neumáticos, que todavía es un supuesto.
%[text] Puedes probar otro dato: cambia `dato` por `'auto.masa'` y `valores` por `290:5:330`.
dato = 'trans.relacion'; valores = 3:0.5:9;
auto = esus_pista('autocross_brasil_2019'); t = zeros(size(valores));
for i = 1:numel(valores), Pi = esus_params(dato,valores(i)); Vi = esus_vuelta(Pi,esus_motor(Pi),auto); t(i) = Vi.t; end
[mejor,i] = min(t); fprintf('El mejor valor de %s es %g, con %.2f s\n',dato,valores(i),mejor)
figure('Name','Cambiar un dato','Theme','light'); plot(valores,t,'o-','LineWidth',1.2); xlabel(dato,'Interpreter','none'); ylabel('Tiempo de vuelta [s]'); grid on
%%
%[text] ## 6. ¿Cuánto hay que creerle?
%[text] Los puntos son autos reales, medidos por la organización en Michigan. La línea es el E14 calculado.
%[text] A ritmo lento coincidimos. A ritmo rápido calculamos más energía que la que gastan ellos. Por eso los resultados sirven para **comparar** opciones, y todavía no para prometer un consumo exacto.
F = readtable(fullfile(fileparts(which('iniciar')),'datos_fsae','consumo_oficial_endurance.csv')); F = F(F.vueltas == 22,:);
C = consumo_ritmo('P50B',100,4);
figure('Name','Contra autos reales','Theme','light'); scatter(F.vuelta_s,F.kWh,36,'filled'); hold on; grid on
plot(C.s_km,C.kWh_22km,'-o','LineWidth',1.8); xlabel('Segundos por km'); ylabel('Energía en 22 km [kWh]'); legend('Autos reales de Michigan','E14 calculado')
%%
%[text] ## 7. Para seguir
%[text] **Comprobar todo.** Escribe `probar_todo` en la ventana de comandos. Cada fila dice PASA o FALLA, con lo que dio y lo que debía dar.
%[text] **Ver el auto completo.** Con Simulink, escribe `iniciar auto` y espera a que diga Listo. La primera vez demora varios minutos. Después corre `ver_animacion` para verlo andar en 3D.
%[text] **Ayudar.** Lo que más falta es una vuelta medida del E14, con voltaje y corriente de la batería. Con eso se corrige la sección 6. Si tienes una medición de cualquier dato marcado como *supuesto*, los pasos para subirla están en `CONTRIBUTING.md`.

%[appendix]{"version":"1.0"}
%---
%[metadata:view]
%   data: {"layout":"inline"}
%---
