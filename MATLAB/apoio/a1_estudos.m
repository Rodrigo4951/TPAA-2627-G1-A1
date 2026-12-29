function E = a1_estudos(nome)
%A1_ESTUDOS  Resultados fixos: dois estudos feitos à parte com o caso base, que não acompanham os parâmetros da GUI.
%   E(k).script (ficheiro), nota (à vista, por baixo da figura ou do quadro), razao (botão "i")
%   E = a1_estudos('robustez_escolha') devolve só esse estudo.
%   Não confundir com os parâmetros fixos (a1_gamas), que não se podem alterar.
L = {
'robustez_escolha' ...
    'Resultado fixo, calculado com o caso base (1450 K, OPR 20): não acompanha os parâmetros.' ...
    'O estudo repete 17 vezes o varrimento da TIT e do OPR. É demasiado demorado para correr a cada alteração.'
'analise_total' ...
    'Linhas com (caso base): resultado fixo, não acompanha os parâmetros.' ...
    'O estudo calcula centenas de combinações do ciclo e da pá. É demasiado demorado para correr a cada alteração.'};
E = cell2struct(cellfun(@string, L, 'UniformOutput', false), {'script','nota','razao'}, 2);
if nargin > 0, E = E([E.script] == nome); end
end
