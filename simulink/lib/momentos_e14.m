function M = momentos_e14(d, P, t0, ancho)
% Momentos que hacen girar o resisten el giro del auto alrededor de su centro de gravedad, promediados alrededor de t0. En N m; positivo = hacia adentro de la curva a la izquierda.
C = d.Chassis; b = P.auto.batalla; a = b*P.auto.frac_trasera; tr = P.auto.trocha/2; i = abs(d.t-t0) < ancho; p = @(x) mean(x(i));
dl = p(C.SuspA1_WhlL_aToe)*pi/180; dr = p(C.SuspA1_WhlR_aToe)*pi/180; s = sign(p(d.nYaw)); dl = s*abs(dl); dr = s*abs(dr);
M.giro_deg = [dl dr]*180/pi; FL = p(C.WhlL1_Fy); FR = p(C.WhlR1_Fy);
M.delantero = a*(FL*cos(dl)+FR*cos(dr)); M.trasero = -(b-a)*(p(C.WhlL2_Fy)+p(C.WhlR2_Fy));
M.ruedas_giradas = tr*(FL*sin(dl)-FR*sin(dr)); M.diferencial = tr*(p(C.WhlR2_Fx)-p(C.WhlL2_Fx));
M.autoalineante = p(C.WhlL1_Mz)+p(C.WhlR1_Mz)+p(C.WhlL2_Mz)+p(C.WhlR2_Mz); M.suma = M.delantero+M.trasero+M.ruedas_giradas+M.diferencial+M.autoalineante;
end
