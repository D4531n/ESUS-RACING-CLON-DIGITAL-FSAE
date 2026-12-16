function r = ver_animacion(cual)
%VER_ANIMACION  Corre la recta de 75 m a fondo y abre la ventana 3D con el E14 andando.
%   ver_animacion               fuselaje, piso y chasis del E14
%   ver_animacion plantilla     el auto de ejemplo de MathWorks, para comparar
% Antes: iniciar auto. En la ventana: boton de play abajo; los botones - y + cambian la velocidad. Usa paso fino para que se vea fluido y despues lo deja como estaba.
if nargin < 1, cual = 'E14'; end
if batchStartupOptionUsed, error('clon:ventana','ver_animacion necesita MATLAB con su ventana abierta: sin pantalla la animacion se come la memoria del computador'); end
m = 'sm_car'; if ~bdIsLoaded(m), error('clon:auto','Primero corre:  iniciar auto'); end
poner_e14(struct('v0',0.1,'t_pedal',1)); assignin('base','Vehicle',carroceria_e14(evalin('base','Vehicle'),cual));
q = {'MaxStep','SimMechanicsOpenEditorOnUpdate','StopTime'}; a = cellfun(@(x) get_param(m,x),q,'UniformOutput',false); c = onCleanup(@() set_param(m,q{1},a{1},q{2},a{2},q{3},a{3}));
set_param(m,'MaxStep','0.025','SimMechanicsOpenEditorOnUpdate','on','StopTime','7.5'); evalin('base','clear logsout_sm_car; sim(''sm_car'');');
r = leer_e14('animacion'); fprintf('75 m en %.2f s a %.1f km/h\n',r.t75-1,r.v75_kmh);
end
