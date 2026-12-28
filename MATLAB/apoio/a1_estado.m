function [e, t] = a1_estado(folga, margem)
%A1_ESTADO  Verde, amarelo ou vermelho?
%   folga  >= margem      -> 1  cumpre
%   0 <= folga < margem   -> 2  cumpre, com folga reduzida
%   folga  < 0            -> 3  não cumpre
%   NaN                   -> 0  sem requisito
%   As margens são uma convenção de leitura da GUI. Não vêm do guião nem mudam os cálculos.
e = ones(size(folga));  e(folga < margem) = 2;  e(folga < 0) = 3;  e(isnan(folga)) = 0;
n = ["-" "Cumpre" "Folga reduzida" "Não cumpre"];  t = n(e + 1);
end
