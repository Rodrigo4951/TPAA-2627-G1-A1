function t = veredicto(ok)
%VEREDICTO  Converte uma condição em "Cumpre" ou "Não cumpre".
t = repmat("Não cumpre", size(ok));
t(logical(ok)) = "Cumpre";
end
