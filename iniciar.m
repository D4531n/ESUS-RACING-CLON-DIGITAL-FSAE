function iniciar(que)
%INICIAR  Prepara MATLAB para usar el clon digital. Es lo primero que se corre.
%   iniciar           calculos rapidos: motor, vuelta, pack y endurance. Solo necesita MATLAB.
%   iniciar auto      ademas carga el auto completo en Simulink (entre 2 y 6 minutos la primera vez).
%   iniciar auto ver  lo mismo y abre el modelo en pantalla.
arguments (Repeating), que (1,:) char, end
r = fileparts(mfilename('fullpath')); addpath(r, fullfile(r,'nivel1'), fullfile(r,'pack'), fullfile(r,'pruebas'), fullfile(r,'ejemplos'), fullfile(r,'simulink'), fullfile(r,'carroceria'), fullfile(r,'juego'));
solo = isscalar(dbstack);                                            % llamado desde un ejemplo no repite los mensajes
if solo, fprintf('ESUS Racing, clon digital del E14\n'); end
if isMATLABReleaseOlderThan('R2025b'), warning('clon:version','Se hizo en MATLAB R2025b. Los calculos rapidos deberian correr igual, pero los modelos de Simulink no abren en una version anterior.'); end
if ~any(strcmp(que,'auto'))
    if solo, mostrar_menu; end
    return
end
n = {'Simulink','simulink';'Simscape','simscape';'Simscape Multibody','sm';'Simscape Driveline','sdl';'Simscape Electrical','sps';'Simscape Battery','simscapebattery'}; v = ver; f = n(~ismember(n(:,1),{v.Name}),1);
if ~isempty(f), error('clon:faltan','Para el auto completo falta instalar: %s.\nSe agregan en MATLAB: Home > Add-Ons. Los calculos rapidos funcionan sin esto.',strjoin(f,', ')); end
if isempty(mex.getCompilerConfigurations('C','Installed')), error('clon:compilador','Falta un compilador de C. Es gratis: Home > Add-Ons > "MATLAB Support for MinGW-w64 C/C++/Fortran Compiler".'); end
a = pwd; c = onCleanup(@() cd(a)); warning('off','Simulink:Commands:FindSystemDefaultVariantsOptionWithVariantModel'); warning('off','Simulink:Libraries:MissingLibrary');
if ~bdIsLoaded('sm_car') || ~evalin('base','exist(''Vehicle'',''var'')')
    fprintf('Cargando el auto completo. La primera vez demora entre 2 y 6 minutos y MATLAB parece detenido: es normal.\n');
    fprintf('  1 de 2  Datos del auto, la pista y el piloto...'); x = tic; evalc('arrancar_e14'); fprintf(' listo (%.0f s)\n',toc(x));
    fprintf('  2 de 2  Modelo de Simulink...'); x = tic; avisos = evalc('load_system(''sm_car'');'); fprintf(' listo (%.0f s)\n',toc(x)); explicar(avisos,r,ismember('Simscape Fluids',{v.Name}));
end
poner_e14; if any(strcmp(que,'ver')), open_system('sm_car'); end
if solo, fprintf('Listo. Ahora puedes correr:\n'); fila('garaje','la ventana del E14: pestana Sistema para ver, abrir y correr el Simulink'); fila('ejemplo_4_aceleracion','75 m a fondo, 1 minuto'); fila('ver_animacion','lo mismo en 3D, 2 minutos'); fila('ejemplo_5_ocho','el ocho con piloto, 4 minutos'); end
end

function mostrar_menu
fprintf('Listo. Si es tu primera vez, parte por la visita guiada:\n');
fila('open recorrido','explica el clon paso a paso, con graficos. Se corre por secciones con Ctrl+Enter');
fprintf('Despues:\n');
fila('garaje','el E14 en una ventana: cambias bateria, cadena o peso y ves cuanto ganas o pierdes');
fila('probar_todo','comprueba que todo da lo que debe dar, menos de 1 minuto');
fila('ejemplo_1_vuelta','una vuelta de endurance'); fila('ejemplo_2_pack','que bateria termina los 22 km'); fila('ejemplo_3_cambiar_dato','que pasa si cambia un dato del auto');
fila('ejemplo_6_contra_autos_reales','nuestro consumo contra el de autos reales'); fila('iniciar auto','carga el auto completo de Simulink, entre 2 y 6 minutos');
end

function fila(orden,que)                                               % con la ventana de MATLAB abierta, la orden se puede pinchar
e = repmat(' ',1,max(1,32-numel(orden))); if usejava('desktop') && ~batchStartupOptionUsed, orden = sprintf('<a href="matlab:%s">%s</a>',orden,orden); end
fprintf('  %s%s%s\n',orden,e,que);
end

function explicar(avisos,r,fluids)
%EXPLICAR  La plantilla de MathWorks trae piezas hidraulicas que el E14 tiene apagadas: sin Simscape Fluids, MATLAB avisa por cada una.
if ~fluids, fprintf('  Nota: no tienes Simscape Fluids y no hace falta. Lo piden piezas del auto de ejemplo que el E14 tiene apagadas.\n'); end
p = strsplit(regexprep(avisos,'\s+',' '),'Warning: '); p = p(2:end); otros = p(~contains(p,{'AirOilPiston','Liquid Loop1'})); if isempty(p), return, end
d = fullfile(r,'resultados'); if ~isfolder(d), mkdir(d); end, writelines(avisos,fullfile(d,'avisos_carga.txt'));
if ~isempty(otros), fprintf('  Ojo: hay %d avisos que no son de esas piezas. Estan en resultados/avisos_carga.txt\n',numel(otros)); end
end
