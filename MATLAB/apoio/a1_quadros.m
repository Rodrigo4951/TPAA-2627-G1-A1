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
4 "Sensibilidade do ciclo"                   "Consumo e combustível quando um parâmetro do ciclo se altera."  "A última coluna indica a variação do consumo, do trabalho específico e do combustível, por esta ordem."
5 "Comparação com o Beechcraft 1900D"        "Folga total de massa do projeto e de uma aeronave real de 19 lugares, na mesma missão."  "A folga total inclui a margem de projeto."
6 "Sensibilidade: valores críticos"            "Valor de cada dado a partir do qual um requisito deixa de ser cumprido."  "Cada valor crítico admite os restantes dados constantes."
6 "Sensibilidade normalizada"                "Variação do resultado, em percentagem, por cada 1 % de variação do dado (S*)."  "Permite comparar dados com unidades diferentes. Sinal negativo: o resultado diminui quando o dado aumenta."
7 "Sensibilidade aos pesos"         "Peso de cada critério a partir do qual muda a maior pontuação, e efeito do intervalo do CO₂e."  "A pontuação ordena as soluções admissíveis no caso central. O cenário adverso é aplicado depois."
1 "Hélice e topo da subida"                  "Eficiência da hélice adotada face à máxima teórica, e razão de subida possível a 4500 m."  "A eficiência adotada tem de ser inferior à do disco atuador, que só considera a energia da corrente de ar."
2 "Combustível por segmento"                 "Potência, duração, consumo específico e combustível em cada segmento da missão."  "O consumo em cruzeiro é o do PT6A-67D. Nos outros segmentos aplica-se a proporção entre fases do PW123."
2 "Tanque de LH₂: dimensões e resistência"   "Geometria do tanque, espessura da parede face à mínima e evaporação."  "A parede de alumínio suporta a pressão; a espuma só limita a entrada de calor."
3 "Varrimento da TIT e do OPR"               "Ar mínimo e consumo para cada par de TIT e OPR, e melhor ponto de cada solução."  "Para cada par calcula-se primeiro o ar que mantém a pá no limite, no caso adverso, e só depois o consumo."
3 "Circuito térmico da pá"                   "Resistências térmicas em série, do gás para o ar de arrefecimento, na descolagem."  "A maior parte da queda de temperatura ocorre na camada com maior resistência."
3 "Ar de arrefecimento e motores reais"      "Ar adotado face a dados de motores reais, e soluções usadas em motores desta dimensão."  "As duas colunas correspondem à gama de temperatura do gás à saída do estator."
4 "Ponto de projeto do motor"                "Condições e resultados do ciclo em cruzeiro e na descolagem, e condição que dimensiona cada parte."  "O cruzeiro seleciona a TIT e o OPR. A descolagem define a dimensão do motor e a temperatura da pá."
4 "Verificação do ciclo"                     "Resultados do ciclo face a cálculos independentes e a um motor real."  "O caso reduzido tem solução exata. As restantes comparações avaliam o modelo completo."
5 "Volume, energia e eficiência"             "Volume, energia consumida e eficiência global das finalistas, e aquecimento do H₂."  "A eficiência global é a energia propulsiva dividida pela energia do combustível."
5 "Cumprimento dos requisitos"               "Situação das finalistas em cada requisito da PC1."  "Os requisitos obrigatórios são aplicados antes da pontuação."
6 "Intervalos dos dados incertos"            "Valor favorável, central e adverso de cada dado incerto."  "Os três valores formam os cenários. A base de cada intervalo está na linha selecionada."
6 "Ordem de grandeza face a valores reais"   "Valores adotados comparados com motores e aeronaves existentes."  "Real: dentro dos valores atuais. Hipótese 2040: ainda não demonstrado."
6 "Interações entre parâmetros e refinamentos"             "Efeito de variar os dados em conjunto, e efeito de cada refinamento do modelo."  "Interações reduzidas validam a análise de um parâmetro de cada vez."
7 "Recomendação e condições de revisão"      "Solução recomendada, com os valores que a definem, e limiares que obrigariam a rever a decisão."  "Cada limiar admite os restantes dados constantes."
7 "Sustentabilidade, maturidade e operação"  "Comparação qualitativa das arquiteturas e evidência da maturidade de cada tecnologia."  "Só o TRL e a intensidade carbónica entram na pontuação."
7 "Massa à descolagem e folga"                "Folga de massa face ao limite com margem e face ao MTOM, em cada cenário."  "O limite do projeto é definido com a margem. A folga sem margem é a distância ao MTOM e serve só de comparação."
7 "Métodos de atribuição de pesos"           "Pesos obtidos por métodos diferentes, e forma de cálculo de cada um."  "O rank-sum é o método adotado. Os restantes avaliam a dependência do método."
3 "Robustez da TIT e do OPR"               "Ponto de menor consumo com uma hipótese alterada de cada vez, e consumo com o motor à carga exigida em cruzeiro."  "Quanto menor a diferença para o mínimo, mais robusta é a seleção da TIT e do OPR."
6 "Escolhas entre valores publicados"      "Dados em que as fontes diferem: valor adotado, outros valores, razão da escolha e efeito de usar o outro valor."  "A seleção de uma linha apresenta a razão completa."
6 "Aplicabilidade à classe de 19 lugares"  "Origem dos dados, e razão para usar os que vêm de aeronaves ou motores maiores."  "Os dados que definem a massa da SAF são todos da classe."
};
if nargin == 0, Q = cell2table(L, 'VariableNames', {'etapa','nome','mostra','ler'});  return, end

Q.det = {};  Q.estudo = "";  F = a1_folhas();
switch k
    case 1, q = folha("PC1", "Verificação da potência");  m = q.txt(:,3) == "Cumpre" | q.txt(:,3) == "Não cumpre";  q.txt = q.txt(m & q.txt(:,2) ~= "" & q.txt(:,4) ~= "",:);
        por(q, 1:4, ["" "120px" "120px" "120px"]);  [~, i] = min(numero(q.txt(:,4)));  Q.frase = conta(q.txt, 1, 3) + " Menor folga: " + strrep(q.txt(i,4), "%", " %") + " (" + minuscula(q.txt(i,1)) + ").";
        q = folha("PC1", "Descolagem com um motor");  q.txt(end,:) = [];  por(q, 1:5, ["" "120px" "110px" "130px" "130px"], 1, "Descolagem com um motor inoperativo: dados que o Anexo não define");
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
        Q.frase = "O LH₂ obtém a maior pontuação com um peso do CO₂ superior a " + strrep(compose("%.0f", 100*R.W.peso_troca), ".", ",") + " %. Não pode ser recomendado se não cumprir no cenário adverso.";
        if R.W.elegivel(2), Q.frase = extractBefore(Q.frase, " Não é"); end
    case 15, q = folha("PC1", "Hélice: ");  q.txt = q.txt(3:8,:);  por(q, 1:4, ["" "140px" "140px" "90px"], 1, "Hélice");
        q = folha("PC1", "Topo da subida");  por(q, 1:4, ["" "160px" "130px" "110px"], 1, "Topo da subida, com a potência instalada");
        Q.frase = "Eficiência adotada de " + num(R.H.usada(1), 2) + " em cruzeiro, inferior à máxima teórica de " + num(R.H.maxima(1), 2) + ".";
    case 16, q = folha("PC2", "2. ");  por(q, [1 2 3 4 5 8], ["" "120px" "100px" "130px" "150px" "160px"]);
        Q.frase = "Combustível da missão com SAF: " + num(R.A.comb(1), 0) + " kg, dos quais " + num(R.A.comb_seg(4), 0) + " em cruzeiro.";
    case 17, q = folha("PC2", "8. ");  q.txt = q.txt([3:5 6:11],:);  por(q, 1:3, ["" "130px" "110px"], 1, "Dimensões");
        q = folha("PC2", "10. Tanque de LH₂: resist");  q.txt = q.txt([1:6 10 14],:);  por(q, 1:3, ["" "130px" "110px"], 1, "Resistência à pressão e índice");
        Q.frase = "A parede tem " + num(R.Z.margem, 1) + " vezes a espessura mínima. Diâmetro externo: " + num(R.A.tq.De, 2) + " m.";
    case 18, l5 = ["" "14%" "14%" "14%" "14%" "14%"];
        q = folha("PC3", "6. Varrimento: ar");  q.cab(1) = "TIT (K)";  por(q, 1:6, l5, 1, "Ar mínimo na pá, em fração do gás");
        q = folha("PC3", "6. Varrimento: cons");  q.cab(1) = "TIT (K)";  por(q, 1:6, l5, 1, "Consumo em cruzeiro com esse ar (g/kWh)");
        q = folha("PC3", "6. Varrimento: melhor");  q.txt(end,:) = [];  por(q, 1:6, ["" "80px" "70px" "120px" "130px" "150px"], 1, "Melhor ponto de cada solução");
        Q.frase = "O ponto do projeto consome mais " + num(100*(R.B.Bii.c(R.B.base20)/R.B.melhor(3,4) - 1), 1) + " % do que o mínimo, com um motor de menor dimensão.";
    case 19, q = folha("PC3", "11. Circuito");  por(q, 1:5, ["" "150px" "110px" "100px" "150px"], 1, "Resistências em série");  [~, i] = max(R.Ct.R(1:5,2));
        Q.frase = "Camada dominante: " + regexprep(minuscula(q.txt(i,1)), ': (.*)$', ' ($1)') + ", com " + num(100*R.Ct.R(i,2), 0) + " % da resistência total.";
        q = folha("PC3", "11. Verif");  por(q, 1:5, ["" "110px" "110px" "110px" "90px"], 1, "Verificação do método");
    case 20, q = folha("PC3", "8. ");  por(q, 1:4, ["" "130px" "140px" "90px"], 1, "Verificação do ar adotado");
        Q.frase = "Ar do rotor no projeto: " + strrep(q.txt(7,2), "%", " %") + " do ar do compressor. Motores reais: " + strrep(q.txt(3,2), "%", "") + " a " + strrep(q.txt(4,3), "%", " %") + ".";
        q = folha("PC3", "9. ");  por(q, 1:4, ["" "24%" "24%" "22%"], 1, "Soluções em motores reais desta dimensão");
    case 21, q = folha("PC4", "Ponto de projeto do motor");  por(q, [1 4 5 2], ["" "130px" "130px" "100px"], 1, "Ciclo nos dois pontos de cálculo");
        q = folha("PC4", "O que dimensiona");  por(q, [1 2 4 5], ["" "42%" "110px" "90px"], [1 2], "Condição que dimensiona cada parte");
        Q.frase = "Consumo: " + num(R.C.cr.c, 1) + " g/kWh em cruzeiro e " + num(R.C.to.c, 1) + " na descolagem.";
    case 22, q = folha("PC4", "Verificação");  por(q, [1 2 4 5 6], ["" "36%" "100px" "110px" "110px"], [1 2]);
        Q.frase = "O ciclo ideal coincide com a solução exata. Breguet difere " + num(100*abs(R.C.d_breguet), 1) + " % no combustível de cruzeiro.";
    case 23, q = folha("PC5", "4. ");  por(q, 1:4, ["" "130px" "130px" "90px"], 1, "Volume, energia e eficiência");
        q = folha("PC5", "2. ");  q.txt(q.txt(:,2) == "", 2) = "-";  por(q, 1:4, ["" "130px" "130px" "90px"], 1, "Aquecimento do H₂ na descolagem");
        Q.frase = "Eficiência global: " + num(100*R.I.eta(1), 1) + " % com SAF e " + num(100*R.I.eta(2), 1) + " % com LH₂.";
    case 24, q = folha("PC5", "7. ");  por(q, 1:4, ["" "17%" "17%" "36%"], [1 4]);
        n = sum(startsWith(q.txt(:,2), "Não"));  Q.frase = "A SAF cumpre todos os requisitos obrigatórios no caso central.";  if n > 0, Q.frase = "A SAF não cumpre " + n + " requisitos no caso central."; end
    case 25, q = folha("PC6", "1. ");  por(q, 1:4, ["" "130px" "130px" "130px"]);  Q.frase = "Dados com incerteza: " + size(q.txt, 1) + ". Os três valores de cada um formam os cenários favorável, central e adverso.";
    case 26, q = folha("PC6", "13. ");  q.txt(end,:) = [];  por(q, 1:4, ["" "120px" "200px" "150px"]);
        Q.frase = "Valores dentro da gama de motores e aeronaves atuais: " + sum(q.txt(:,4) == "Real") + " de " + size(q.txt, 1) + ". Hipóteses para 2040: " + sum(q.txt(:,4) == "Hipótese 2040") + ".";
    case 27, Q.estudo = "analise_total";  q = folha("PC6", "19. ");  q.txt(end,:) = [];  i = startsWith(q.txt(:,1), ["Ciclo" "Pá"]);  q.txt(i,1) = q.txt(i,1) + " (caso base)";  por(q, 1:4, ["" "150px" "170px" "150px"], 1, "Interações entre parâmetros");
        q = folha("PC6", "16. ");  por(q, 1:4, ["" "90px" "170px" "190px"], 1, "Refinamentos do modelo");
        Q.frase = "Na massa da SAF, as interações explicam " + num(100*(1 - R.U.fat.R2(1)), 1) + " % da variação: os efeitos somam-se.";
    case 28, q = folha("PC7", "7. ");  por(q, 1:2, ["" "52%"], 1, "Solução recomendada");
        q = folha("PC7", "8. ");  por(q, 1:3, ["" "110px" "52%"], [1 3], "Limiares que obrigam a rever a decisão");
        Q.frase = "Arquitetura recomendada: " + R.W.escolha + ".";
    case 29, q = folha("PC7", "3. ");  por(q, 1:4, ["" "25%" "25%" "25%"], 1, "Comparação das arquiteturas");
        q = folha("PC7", "6. Mat");  por(q, 1:4, ["" "26%" "22%" "28%"], 1, "Evidência da maturidade");
        Q.frase = "TRL: SAF " + R.d.w.TRL_saf + ", LH₂ " + R.d.w.TRL_lh2 + " e híbrida " + R.d.w.TRL_hib + ".";
    case 30, q = folha("PC7", "12. ");  por(q, [1 6 7 2 3 4], ["" "125px" "125px" "125px" "125px" "110px"], 1, "Massa à descolagem e folga (kg)");
        q = folha("PC7", "Outros limites");  por(q, 1:4, ["" "170px" "170px" "150px"], 1, "Outros limites");  P_ = R.P;  n1 = @(x) strrep(num(x, 0), "-", "−");
        Q.frase = "No adverso, a SAF tem " + n1(P_.com(2)) + " kg de folga: " + n0(R.U.m_real(1,3)) + " kg à descolagem, para um limite de " + n0(R.U.m_lim) + " kg. O LH₂ tem " + n1(P_.com(5)) + " kg: " + n0(R.U.m_real(2,3)) + " kg à descolagem.";
    case 31, q = folha("PC7", "9. ");  q.txt = q.txt(q.txt(:,9) ~= "",:);  por(q, 1:9, ["" "68px" "68px" "68px" "68px" "68px" "68px" "68px" "120px"], 1, "Pesos por método");
        n = sum(q.txt(:,9) == "SAF");  Q.frase = "A SAF tem a maior pontuação em " + n + " de " + size(q.txt, 1) + " métodos, e é a única que cumpre também no cenário adverso.";
        if sum(R.W.elegivel) ~= 1 || ~R.W.elegivel(1), Q.frase = extractBefore(Q.frase, ", e é") + "."; end
        q = folha("PC7", "Como se obtém");  por(q, [1 3], ["" "62%"], [1 2], "Como se obtém cada conjunto de pesos");
    case 32, Q.estudo = "robustez_escolha";  q = folha("PC3", "14. Robustez");  q.txt(end,:) = [];  por(q, 1:7, ["" "95px" "85px" "115px" "125px" "105px" "125px"], 1, "Uma hipótese alterada de cada vez");  x = numero(erase(q.txt(:,6), "%"));
        Q.frase = "O ponto do projeto consome no máximo mais " + num(max(x), 1) + " % do que o melhor ponto de cada caso.";
        q = folha("PC3", "14. Carga");  q.txt(end,:) = [];  q.cab(1) = "TIT (K)";  por(q, 1:6, ["" "14%" "14%" "14%" "14%" "14%"], 1, "Consumo em cruzeiro com o motor à carga exigida (g/kWh)");
    case 33, q = folha("PC6", "22. ");  por(q, [1 2 3 4], ["" "20%" "26%" "20%"], 1, "Escolhas entre valores publicados");  Q.frase = "Dados com valores publicados diferentes: " + size(q.txt,1) + ". O de maior efeito é a massa específica do motor: com os valores mais altos, a SAF deixa de cumprir no cenário adverso.";
    case 34, q = folha("PC6", "23. ");  por(q, [1 2 3 4], ["" "28%" "20%" "20%"], 1, "Origem dos dados e classe da fonte");  Q.frase = "Potência, massa e consumo do motor: dados de uma aeronave de 19 lugares e do seu motor.";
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
function t = num(x, c), t = replace(compose("%." + c + "f", x), [".", "-"], [",", "−"]); end
function t = n0(x), t = strrep(compose("%.0f", x), "-", "−"); end
function t = sinal(x, c), if nargin < 2, c = 1; end, t = replace(compose("%+." + c + "f", x), [".", "-"], [",", "−"]); end
