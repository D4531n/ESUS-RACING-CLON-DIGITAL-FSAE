function volcar_e14(s,p)
% Escribe todos los datos de una estructura de la plantilla, una linea por dato.
if nargin < 2, p = ''; end
g = fieldnames(s);
for i = 1:numel(g)
    v = s.(g{i}); if numel(v) ~= 1 && isstruct(v), fprintf('%s.%s : struct %s\n',p,g{i},mat2str(size(v))); continue, end
    if isstruct(v)
        if isfield(v,'Value'), x = v.Value; if isnumeric(x) && numel(x) <= 6, fprintf('%s.%s = %s\n',p,g{i},mat2str(x,5)); elseif ischar(x), fprintf('%s.%s = ''%s''\n',p,g{i},x); else, fprintf('%s.%s : %s %s\n',p,g{i},class(x),mat2str(size(x))); end
        else, volcar_e14(v,[p '.' g{i}]); end
    elseif ischar(v), fprintf('%s.%s ''%s''\n',p,g{i},v); end
end
end
