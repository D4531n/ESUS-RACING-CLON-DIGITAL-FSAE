function Q = celdas_e14()
%CELDAS_E14  Datos de las celdas, de pack/celdas.json. Para probar otra celda: copiar un bloque de ese archivo y cambiar los valores.
persistent q f
a = fullfile(fileparts(mfilename('fullpath')),'celdas.json'); d = dir(a);
if isempty(q) || ~isequal(f,d.datenum), q = jsondecode(fileread(a)); f = d.datenum; end
Q = q;
end
