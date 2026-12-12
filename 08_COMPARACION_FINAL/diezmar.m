function S = diezmar(S, k)
% DIEZMAR  Conserva 1 de cada k muestras de las senales de una corrida (para graficar/guardar).
f = fieldnames(S);  n = numel(S.t);
for i = 1:numel(f)
    x = S.(f{i});
    if isnumeric(x) && size(x,1) == n, S.(f{i}) = x(1:k:end,:); end
end
end
