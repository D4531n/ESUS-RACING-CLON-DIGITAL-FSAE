function arrancar_e14()
% Carga la plantilla FSAE de trabajo/ sin abrir ventanas. Reemplaza a openProject + startup_sm_car:
% mismos pasos, menos la pagina de ayuda y el modelo en pantalla.
aqui = fileparts(mfilename('fullpath')); T = fullfile(aqui,'trabajo');
addpath(aqui, fullfile(aqui,'lib'), fullfile(aqui,'neumatico'), fullfile(aqui,'..'), fullfile(aqui,'..','nivel1'), fullfile(aqui,'..','carroceria'));
p = [T; fullfile(T, regexp(strtrim(fileread(fullfile(aqui,'rutas_plantilla.txt'))),'\r?\n','split'))'];
p = p(cellfun(@isfolder,p)); addpath(strjoin(p, pathsep));
cfg = fullfile(T,'work'); if ~isfolder(cfg), mkdir(cfg); end
Simulink.fileGenControl('set','CacheFolder',cfg,'CodeGenFolder',cfg);
cd(T); e = @(s) evalin('base', s);
assignin('base','Visual', sm_car_param_visual('default',false));
e('Vehicle_data_dwpushrod'); e('Init_data_hockenheim_f');           % el E14 tiene push rod adelante y atras
d = dir('**/Maneuver_data*.m');
for j = 1:numel(d), eval(d(j).name(1:end-2)); MDatabase.(Maneuver.Type).Sedan_Hamba = Maneuver; end
assignin('base','MDatabase',MDatabase); e('Maneuver_data_hockenheim_f');
sm_car_gen_driver_database; e('Driver = DDatabase.CRG_Hockenheim.FSAE_Achilles;');
C.Camera = sm_car_gen_camera_database; assignin('base','CDatabase',C);
assignin('base','Scene', sm_car_import_scene_data);
K = sm_car_import_control_param; K.TrqVec = K.Ideal_L1_R1_L2_R2_achilles; assignin('base','Control',K);
c = dir('**/custom_abs.ssc'); cd(c.folder); ssc_build; cd(T);
limitDerivativePerturbations(); daesscSetMultibody();
end
