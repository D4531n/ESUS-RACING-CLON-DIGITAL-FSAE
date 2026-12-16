function corregir_plantilla()
% Error de la plantilla MathWorks 25.2.4.12: el eje de giro de la bandeja inferior ("HP LA") se orienta con los puntos de la SUPERIOR.
% Se corrige en nuestra copia (trabajo/Libraries). El original del disco D no se toca.
for q = {'Linkage_DW_Pushrod','DoubleWishbone Pushrod';'Linkage_DW_Pushrod_NoSteer','DoubleWishbone Pushrod NoSteer'}'
    load_system(q{1}); assert(contains(get_param(q{1},'FileName'),'CLON_DIGITAL'),'La libreria cargada no es nuestra copia');
    b = [q{1} '/' q{2} '/HP LA']; if strcmp(get_param(b,'hp_f'),'hp_in_f_la'), continue, end
    set_param(q{1},'Lock','off'); set_param(b,'hp_f','hp_in_f_la','hp_r','hp_in_r_la'); save_system(q{1}); set_param(q{1},'Lock','on');
end
end
