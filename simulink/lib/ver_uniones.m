function ver_uniones(n, p, k)
% Recorre un registro de Simscape e imprime las posiciones de las uniones al inicio y al final (grados).
c = childIds(n);
for i = 1:numel(c)
    m = n.(c{i}); if ~isa(m,'simscape.logging.Node'), continue, end
    if strcmp(c{i},'q') || strcmp(c{i},'Q') || strcmp(c{i},'p')
        try, v = m.series.values; u = m.series.unit; fprintf('%-60s %s  ini %s  fin %s\n',[p '.' c{i}],char(string(u)),mat2str(v(1,:),4),mat2str(v(end,:),4)); catch, end
    elseif k < 7, ver_uniones(m,[p '.' c{i}],k+1); end
end
end
