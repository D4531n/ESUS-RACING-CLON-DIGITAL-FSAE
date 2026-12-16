function iniciar(que)
%INICIAR  Prepara MATLAB para usar el clon digital. Es lo primero que se corre.
%   iniciar           calculos rapidos: motor, vuelta, pack y endurance. Solo necesita MATLAB.
%   iniciar auto      ademas carga el auto completo en Simulink (unos 2 minutos la primera vez).
%   iniciar auto ver  lo mismo y abre el modelo en pantalla.
arguments (Repeating), que (1,:) char, end
r = fileparts(mfilename('fullpath')); addpath(r, fullfile(r,'nivel1'), fullfile(r,'pack'), fullfile(r,'pruebas'), fullfile(r,'ejemplos'), fullfile(r,'simulink'), fullfile(r,'carroceria'));
solo = numel(dbstack) == 1;                                       % llamado desde un ejemplo no repite los mensajes
if solo, fprintf('ESUS Racing, clon digital del E14\n'); end
if isMATLABReleaseOlderThan('R2025b'), warning('clon:version','Se hizo en MATLAB R2025b. Los calculos rapidos deberian correr igual, pero los modelos de Simulink no abren en una version anterior.'); end
if ~any(strcmp(que,'auto'))
    if solo, fprintf('Listo. Prueba con:  ejemplo_1_vuelta   o   probar_todo\nPara el auto completo en Simulink:  iniciar auto\n'); end
    return
end
n = {'Simulink','simulink';'Simscape','simscape';'Simscape Multibody','sm';'Simscape Driveline','sdl';'Simscape Electrical','sps';'Simscape Battery','simscapebattery'}; v = ver; f = n(~ismember(n(:,1),{v.Name}),1);
if ~isempty(f), error('clon:faltan','Para el auto completo falta instalar: %s.\nSe agregan en MATLAB: Home > Add-Ons. Los calculos rapidos funcionan sin esto.',strjoin(f,', ')); end
if isempty(mex.getCompilerConfigurations('C','Installed')), error('clon:compilador','Falta un compilador de C. Es gratis: Home > Add-Ons > "MATLAB Support for MinGW-w64 C/C++/Fortran Compiler".'); end
a = pwd; c = onCleanup(@() cd(a)); warning('off','Simulink:Commands:FindSystemDefaultVariantsOptionWithVariantModel'); warning('off','Simulink:Libraries:MissingLibrary');
if ~bdIsLoaded('sm_car') || ~evalin('base','exist(''Vehicle'',''var'')'), fprintf('Cargando el auto completo...\n'); evalc('arrancar_e14'); load_system('sm_car'); end
poner_e14; if any(strcmp(que,'ver')), open_system('sm_car'); end
if solo, fprintf('Listo. Prueba con:  ejemplo_4_aceleracion   o   ejemplo_5_ocho\n'); end
end
