%% El auto completo con piloto: skidpad
% Cambia v [m/s] para buscar el limite: con mas velocidad el auto se empieza a salir de la linea.
iniciar auto; v = 10.2; i = ocho_e14(v); r = correr_e14('skidpad',(i.largo-12)/(0.97*v)); o = medir_ocho(r.datos,i); d = r.datos;
fprintf('\nVuelta cronometrada: %.2f s a la derecha, %.2f s a la izquierda. Se aparta %.0f cm de la linea. %.2f g (%.0f s de calculo)\n',o.t_der,o.t_izq,100*o.desvio_max,o.ay_media/9.81,r.reloj_s);
if ~o.termina, fprintf('Ojo: el auto no alcanzo a completar el ocho, los tiempos no valen\n'); end
figure('Name','Skidpad','Theme','light'); plot(i.x,i.y,'--',d.x,d.y); axis equal; grid on; legend('Linea pedida','Auto'); xlabel('x [m]'); ylabel('y [m]'); title(sprintf('Skidpad a %.1f m/s',v));
