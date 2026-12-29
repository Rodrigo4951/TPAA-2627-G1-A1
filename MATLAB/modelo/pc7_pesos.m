function H = pc7_pesos(d, W)
%PC7_PESOS  De onde vêm os pesos, e até onde podem ir? (folha PC7, secção 9)
%   O grupo decide a ordem de importância; o método rank-sum dá os pesos usados (Stillwell et al., 1981).
%   Comparação: inverso das ordens, sum reciprocal (dos mais próximos de decisores reais: Burk e Nehring, 2023),
%   ROC (Barron e Barrett, 1996) e pesos iguais. Um peso não é uma influência (Paruolo et al., 2013).
w = d.w;  p = [w.massa w.energia w.trl w.co2];
H.ordem = [1 2.5 2.5 4];                                        % 1 = mais importante; empate = média
roc = [25 13 7 3]/48;                                           % centroide das ordens, 4 critérios
H.metodos = ["Rank-sum" "Inverso" "Sum reciprocal" "ROC" "Iguais"];
H.usados = p;
sr = 1./H.ordem + (5 - H.ordem)/4;
H.pesos = [2*(5 - H.ordem)/20; (1./H.ordem)/sum(1./H.ordem); sr/sum(sr); (roc(floor(H.ordem)) + roc(ceil(H.ordem)))/2; 0.25*ones(1,4)];
H.pont  = H.pesos*W.nota;
[~, i]  = max(H.pont, [], 2);  H.melhor = W.nomes(i)';

%% Peso de viragem de cada critério, com os outros na mesma proporção
dif = (W.nota(:,1) - W.nota(:,2))';  S = p*dif';                % diferença de nota SAF − LH₂
H.viragem = nan(1,4);
for j = 1:4
    resto = (S - p(j)*dif(j))/(1 - p(j));
    if resto*dif(j) < 0, H.viragem(j) = resto/(resto - dif(j)); end
end
H.dif = dif;

%% Influência real: quanto decide cada critério entre a SAF e o LH₂ (secção 10)
H.pontos = p.*dif;  H.influencia = abs(H.pontos)/sum(abs(H.pontos));
H.sem = repmat("LH₂", 1, 4);  H.sem(S - H.pontos > 0) = "SAF";     % quem ganha sem esse critério
H.razao_min = (-p(4)*dif(4) - H.pontos(1) - H.pontos(2))/dif(3)/p(4);  % TRL / CO₂ no empate
end
