function h = poner_auto(h, x, y, th, volante, ay, ax)
%PONER_AUTO  Ubica el auto. x,y es el centro entre ejes. La inclinacion es solo para que se vea: 1,2 grados por g.
set(h.raiz,'Matrix',makehgtform('translate',[x y 0],'zrotate',th,'translate',[0.8 0 0])); set(h.caja,'Matrix',makehgtform('translate',[-0.8 0 0.1],'xrotate',0.0021*ay,'yrotate',-0.0021*ax,'translate',[0.8 0 -0.1]));
for i = 1:4, p = h.pos(i,:); z = volante*(i < 3); set(h.r(i),'Matrix',makehgtform('translate',p+[0 0 0.27],'zrotate',z,'yrotate',h.giro)); end
end
