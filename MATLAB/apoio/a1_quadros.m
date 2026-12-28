function Q = a1_quadros(R, mapa, k)
%A1_QUADROS  Casos e métodos de cada etapa em quadro, com os textos e os números das folhas do Excel.
%   L = a1_quadros()            -> lista: etapa, nome, descrição, leitura
%   Q = a1_quadros(R, mapa, k)  -> quadro k: Q.blocos (para quadro_html), Q.frase, Q.detalhe (cab e txt completos de cada linha) e Q.origem
%   Os valores são os do caso em ensaio. A seleção de uma linha mostra as colunas que não cabem no quadro (fórmulas, fontes e notas).
L = {
1 "Verificação da potência instalada"        "Potência exigida em cada condição de certificação e de missão, face à instalada."  "A folga é a margem da potência instalada. A condição mais exigente define se o motor é suficiente."
2 "Sensibilidade inicial por arquitetura"    "Massa disponível restante quando um parâmetro assume o valor inferior ou superior."  "Um parâmetro de cada vez, com os restantes no valor central. Folga negativa: não cumpre o limite de massa."
2 "Cadeias elétricas e LH₂ com pilha"        "Calor a rejeitar e massa das cadeias elétricas, incluindo o LH₂ com pilha de combustível."  "As duas colunas da pilha utilizam o valor intermédio e o máximo do Anexo A1."
3 "Comparação das soluções de arrefecimento" "Balanço térmico na descolagem para as três soluções: sem arrefecimento, furos retos, e furos retos com TBC."  "O critério do projeto é o cumprimento no caso adverso."
3 "Sensibilidade da temperatura da pá"       "Vinte casos com a mesma pá, alterando um dado de cada vez ou em conjunto."  "Os casos principais estão também nos botões de cenário, com o detalhe do que muda."
3 "Materiais da pá"                          "Folga térmica de cada material com a solução adotada."  "A folga é a diferença entre o limite do material e a temperatura do metal."
3 "Alternativas de revestimento"             "Temperatura do metal com cada revestimento."  "A liga e a geometria da pá não se alteram."
3 "Eficácia em função do ar"                 "Eficácia de arrefecimento e temperatura do metal para cada fração de ar."  "A eficácia aumenta com o ar, cada vez menos."
4 "Hipóteses alternativas do ciclo"          "Efeito no consumo em cruzeiro das hipóteses não adotadas."  "As perdas não são somadas ao ciclo, porque a calibração com motores reais já as inclui."
4 "Tendências do ciclo"                      "Consumo e combustível quando um parâmetro do ciclo se altera."  "A última coluna indica a variação do consumo, do trabalho específico e do combustível, por esta ordem."
5 "Comparação com o Beechcraft 1900D"        "Folga total de massa do projeto e de uma aeronave real de 19 lugares, na mesma missão."  "A folga total inclui a margem de projeto."
6 "Valores críticos"                         "Valor de cada dado a partir do qual um requisito deixa de ser cumprido."  "Cada valor crítico admite os restantes dados constantes."
6 "Sensibilidade normalizada"                "Variação do resultado, em percentagem, por cada 1 % de variação do dado (S*)."  "Permite comparar dados com unidades diferentes. Sinal negativo: o resultado diminui quando o dado aumenta."
7 "Limiares e ordens dos pesos"              "Peso de cada critério a partir do qual muda a maior pontuação, efeito do intervalo do CO₂e e de outras ordens de importância."  "A pontuação só ordena as alternativas que cumprem as restrições."};
if nargin == 0, Q = cell2table(L, 'VariableNames', {'etapa','nome','mostra','ler'});  return, end

Q.det = {};  F = a1_folhas();
switch k
    case 1, q = folha("PC1", "Verificação da potência");  m = q.txt(:,3) == "Cumpre" | q.txt(:,3) == "Não cumpre";  q.txt = q.txt(m & q.txt(:,2) ~= "" & q.txt(:,4) ~= "",:);
        por(q, 1:4, ["" "120px" "120px" "120px"]);  [~, i] = min(numero(q.txt(:,4)));  Q.frase = conta(q.txt, 1, 3) + " Menor folga: " + strrep(q.txt(i,4), "%", " %") + " (" + minuscula(q.txt(i,1)) + ").";
    case 2, q = folha("PC2", "7. ");  q.cab([2 3 6 7]) = ["Valor inferior" "Valor superior" "Folga, valor inferior (kg)" "Folga, valor superior (kg)"];
        por(q, [1 2 3 6 7 8], ["" "105px" "105px" "130px" "130px" "110px"]);  f = numero(q.txt(:,6:7));  [x, i] = min(f(:));  [a, ~] = ind2sub(size(f), i);
        g = q.txt(find(q.txt(1:a,2) == "", 1, 'last'), 1);  Q.frase = "Menor folga: " + n0(x) + " kg (" + g + ", " + minuscula(erase(q.txt(a,1), " (fator)")) + ").";
    case 3, q = folha("PC2", "9. ");  q.cab(4:5) = ["LH₂ com pilha, intermédio" "LH₂ com pilha, máximo"];  por(q, 1:6, ["" "95px" "95px" "125px" "125px" "80px"]);
        f = numero(q.txt(11:12,4:5));  if all(f(1,:) >= 0) && any(f(2,:) < 0), Q.frase = "O LH₂ com pilha cumpre o limite de massa no cenário central, mas não no adverso."; else, Q.frase = "Folga do LH₂ com pilha no cenário adverso: " + n0(f(2,1)) + " e " + n0(f(2,2)) + " kg."; end
    case 4, q = folha("PC3", "3. ");  por(q, 1:5, ["" "130px" "130px" "140px" "80px"]);  s = ["A" "B.i" "B.ii"];  ok = q.txt(11,2:4) == "Cumpre";
        if any(ok), Q.frase = "Cumpre no caso adverso: " + join(s(ok), ", ") + "."; else, Q.frase = "Nenhuma solução cumpre no caso adverso."; end
    case 5, q = folha("PC3", "4. ");  por(q, [1 2 5 6], ["" "130px" "170px" "130px"]);  Q.frase = conta(q.txt, 1, 6);
    case 6, q = folha("PC3", "7. ");  por(q, 1:5, ["" "165px" "165px" "165px" "75px"]);  Q.frase = "Liga adotada: CMSX-10, com " + q.txt(5,3) + " K de folga até ao limite no caso adverso.";
    case 7, q = folha("PC3", "12. Revestimento: alt");  q.txt(end,:) = [];  por(q, 1:5, ["" "115px" "115px" "125px" "125px"]);  Q.frase = conta(q.txt, 1, 4);
    case 8, q = folha("PC3", "13. ");  q.txt(end,:) = [];  por(q, 1:5, ["" "125px" "145px" "165px" "165px"]);  i = find(q.txt(:,5) == "Cumpre", 1);
        Q.frase = "Nenhuma das frações analisadas cumpre no caso adverso.";  if ~isempty(i), Q.frase = "Menor fração analisada que cumpre no caso adverso: " + strrep(q.txt(i,1), "%", " %") + ". Adotada: " + strrep(compose("%.1f", 100*R.d.t.zeta), ".", ",") + " %."; end
    case 9, q = folha("PC4", "Hipóteses alternativas");  Q.frase = "As perdas não são somadas ao ciclo: a calibração com motores reais já as inclui.";  q.txt(end,:) = [];  por(q, [1 2 4 5 6], ["" "160px" "110px" "140px" "110px"]);
    case 10, q = folha("PC4", "Tendências");  q.txt(end,:) = [];  q.cab([4 5 7]) = ["Consumo (g/kWh)" "Trabalho específico (kJ/kg)" "Variação: consumo | trabalho | combustível"];
        por(q, [1 2 4 6 7], ["" "170px" "120px" "120px" "250px"]);  x = numero(q.txt(:,4));  [~, i] = max(abs(x/x(1) - 1));
        Q.frase = "Maior efeito no consumo: " + q.txt(i,1) + " de " + q.txt(i,2) + " (" + sinal(100*(x(i)/x(1) - 1)) + " %).";
    case 11, q = folha("PC5", "9. ");  q.txt(end,:) = [];  por(q, 1:4, ["" "150px" "150px" "90px"]);  Q.frase = "Folga total face ao MTOM: " + strrep(q.txt(7,2), "%", " %") + " no projeto e " + strrep(q.txt(7,3), "%", " %") + " no Beechcraft 1900D.";
    case 12, q = folha("PC6", "3. ");  q.cab(1) = "Grandeza";  por(q, 1:3, ["" "120px" "42%"], [1 3]);  c = R.U.crit;
        Q.frase = "No cenário adverso, a SAF admite " + sinal(100*c.consumo, 0) + " % de consumo ou " + sinal(100*c.kgkW, 0) + " % de massa específica do motor.";
    case 13, q = folha("PC6", "20. Sensibilidade normalizada: ");  a = q;  por(q, [1 2 5], ["" "150px" "50%"], [1 3]);
        q = folha("PC6", "20. Sensibilidade normalizada do");  q.txt(end,:) = [];  por(q, [1 2 5], ["" "150px" "50%"], [1 3]);
        [~, i] = max(abs(numero(a.txt(:,2))));  [~, j] = max(abs(numero(q.txt(:,2))));
        Q.frase = "Maior efeito na massa: " + minuscula(a.txt(i,1)) + " (" + strrep(a.txt(i,2), "-", "−") + "). No consumo: " + q.txt(j,1) + " (" + strrep(q.txt(j,2), "-", "−") + ").";
    case 14, q = folha("PC7", "Peso limiar");  por(q, 1:4, ["" "150px" "150px" "220px"], 1, "Peso limiar de cada critério, com os restantes na mesma proporção");
        q = folha("PC7", "Intervalo do CO");  q.cab(4:6) = ["Nota da SAF" "Nota do LH₂" "Peso limiar do CO₂"];  por(q, 1:6, ["" "100px" "100px" "110px" "110px" "150px"], 1, "Efeito do intervalo do CO₂e");
        q = folha("PC7", "Efeito de outras");  q.txt = q.txt(q.txt(:,9) ~= "",:);  por(q, 1:9, ["" "68px" "68px" "68px" "68px" "68px" "68px" "68px" "120px"], 1, "Outras ordens de importância dos critérios");
        Q.frase = "O LH₂ obtém a maior pontuação com um peso do CO₂ superior a " + strrep(compose("%.0f", 100*R.W.peso_troca), ".", ",") + " %. Não é elegível se não cumprir as restrições no cenário adverso.";
        if R.W.elegivel(2), Q.frase = extractBefore(Q.frase, " Não é"); end
end
Q.nome = L{k,2};  Q.mostra = L{k,3};  Q.ler = L{k,4};

    function q = folha(f, t)
        i_ = find(F.folha == f & startsWith(F.titulo, t), 1);  q = a1_folhas(mapa, i_);  Q.origem = "Folha " + a1_nomes(f) + ": " + q.titulo;
        q.txt(ismissing(q.txt)) = "";
    end
    function por(q, col, larg, esq, tit)                        % acrescenta um bloco, com as cores do cumprimento
        if nargin < 4, esq = 1; end
        if nargin < 5, tit = ""; end
        x_ = q.txt(:,col);  g_ = find(all(q.txt(:,2:end) == "", 2));                % linhas só com título: separação
        e_ = (x_ == "Cumpre") + 3*(x_ == "Não cumpre");  e_(startsWith(q.cab(col), "Folga") + zeros(size(x_)) > 0 & numero(x_) < 0) = 3;
        x_ = regexprep(x_, '(\d)%', '$1 %');
        b_ = quadro_bloco(q.cab(col), x_, 'est', e_, 'larg', larg, 'esq', esq, 'grupo', g_, 'clique', true, 'tit', tit);
        if ~isfield(Q, 'blocos'), Q.blocos = {}; end
        Q.blocos{end+1} = b_;  Q.det{end+1} = q;
    end
end

function t = conta(x, nome, col)
f = arrayfun(@minuscula, erase(x(x(:,col) == "Não cumpre", nome), " (K)"));  n = sum(x(:,col) == "Cumpre") + numel(f);
if isempty(f), t = "Cumprem os " + n + " casos."; else, u = ["Não cumpre: " "Não cumprem: "];  t = "Cumprem " + (n - numel(f)) + " de " + n + " casos. " + u(1 + (numel(f) > 1)) + join(f', "; ") + "."; end
end
function x = numero(t), x = str2double(replace(regexprep(t, '[\s\x{A0}\x{202F}%]', ''), [",", "−"], [".", "-"])); end
function t = minuscula(t), p = extractBefore(t, 3);  if strlength(t) > 2 && ~all(isstrprop(char(p), 'upper')), t = lower(extractBefore(t, 2)) + extractAfter(t, 1); end, end
function t = n0(x), t = strrep(compose("%.0f", x), "-", "−"); end
function t = sinal(x, c), if nargin < 2, c = 1; end, t = replace(compose("%+." + c + "f", x), [".", "-"], [",", "−"]); end
