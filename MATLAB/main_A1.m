%% Projeto Integrador TPAA · A1 · corre o caso nominal com um só comando
%  Escrever  main_A1  na janela de comandos do MATLAB.
%  Não precisa de toolboxes. Para mudar valores à mão, ver o exemplo no fim.
pasta = fileparts(mfilename('fullpath'));
addpath(pasta, fullfile(pasta,'modelo'), fullfile(pasta,'apoio'));

d = a1_dados();                 % dados de entrada, com unidades e fontes
R = a1_modelo(d);               % PC1 a PC7, pela ordem das folhas

%% Resultados principais
T = a1_resumo(R);
fprintf('\n%-44s %12s  %-7s %s\n', 'Resultado', 'Valor', 'Unidade', 'Folha');
for i = 1:height(T)
    fprintf('%-44s %12.*f  %-7s %s\n', T.resultado{i}, T.casas(i), T.valor(i), T.unidade{i}, T.folha{i});
end
fprintf('\nArquitetura recomendada: %s (pontuação %.3f)\n', R.W.escolha, max([R.W.pont(1, R.W.nomes == R.W.escolha) NaN]));

%% Riscos e limitações de relevância elevada (registos completos nas folhas 7.1 e 7.2)
mapa = a1_mapa(R);  L = a1_folhas();  t = ["Riscos" "Limitações"];  n = ["PC7_riscos" "PC7_limites"];
for k = 1:2
    q = a1_folhas(mapa, find(L.folha == n(k), 1));  m = q.txt(:,10) == "Elevada";
    fprintf('\n%s: %d (relevância elevada: %d)\n', t(k), numel(m), sum(m));
    fprintf('  %s  %s\n', [q.txt(m,1) q.txt(m,1+k)]');
end

%% Gráficos: um por janela, pela ordem das etapas (Fig. 4.2 = segunda figura da PC4)
I = a1_info();  [~, ordem] = sort(cellfun(@(s) str2double(split(s,'.'))'*[100; 1], cellstr([I.num])));
for n = ordem
    f  = figure('Name', "Fig. " + I(n).num + " " + I(n).titulo, 'NumberTitle', 'off', 'Color', 'w', 'WindowStyle', 'docked');
    ax = axes(f);  g = a1_grafico(ax, n, R);
    title(ax, "Fig. " + g.num + "  " + g.titulo);  subtitle(ax, g.resultado, 'FontSize', 9);
end

%% Exemplo: o que acontece com OPR 30?
%  d.c.OPR = 30;  R2 = a1_modelo(d);  R2.C.cr.c
