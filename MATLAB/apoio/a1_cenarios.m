function C = a1_cenarios(R, etapa)
%A1_CENARIOS  Cenários analisados em cada etapa, para os botões da GUI (abas 3, 4, 6 e 7).
%   C = a1_cenarios(R, etapa): C(1) é o caso base; [] se a etapa não tem cenários.
%   Campos: botao, titulo, porque (razão da análise), muda (dado, base, cenário), cab e res (resultado, base, cenário, limite),
%           est (0 sem limite, 1 cumpre, 2 folga reduzida, 3 não cumpre), frase (o que acontece), excel (onde está) e graf (valores a desenhar).
%   Os valores são os que a1_modelo já calculou para o Excel. Com os parâmetros alterados, os cenários acompanham-nos.
C = [];  d = R.d;  sn = ["Não cumpre" "Cumpre"];
switch etapa
    case 3                                                      % PC3, secção 4: a mesma pá, uma condição diferente
        T = R.T;  q = T.rob;  t = d.t;  lim = t.T_lim;
        Tar = ["Temperatura do ar ambiente" n(t.T_to,0)+" K" n(q.valor(7),0)+" K"];
        ad  = ["Convecção do gás" "central" "+"+n(100*t.erro_h,0)+" %"; "Convecção nos furos" "central" "−"+n(100*t.erro_h,0)+" %"; "Perfil de temperatura do gás" "0" n(t.perfil,2)];
        tb  = ["Revestimento cerâmico (TBC)" n(1000*t.t_tbc,2)+" mm" "perdido"];
        L = {"Caso base" "Descolagem, valores centrais" "" strings(0,3) 1 "A65:F65"
             "Adverso" "Caso adverso" "Reúne os desvios desfavoráveis conhecidos: erro das correlações de convecção e perfil de temperatura à saída da câmara de combustão. É o critério de aceitação do projeto." ad 5 "linha 69"
             "Dia quente" "Dia quente, 35 °C" "O ar de admissão e o ar de arrefecimento entram mais quentes. O PT6A-67D mantém a potência até 48 °C (EASA [9])." Tar 7 "linha 71"
             "Dia quente, adverso" "Dia quente em simultâneo com o caso adverso" "É a condição mais exigente que a pá ainda cumpre." [Tar; ad] 8 "linha 72"
             "TBC perdido" "Perda do revestimento cerâmico" "O revestimento pode degradar-se em serviço. A pá tem de cumprir sem ele, com os valores centrais (Boyle [46])." tb 16 "linha 80"
             "Adverso, sem TBC" "Caso adverso com perda do revestimento" "Duas falhas em simultâneo: caso limite, associado ao risco R-08." [tb; ad] 20 "linha 84"
             "TIT de 1550 K" "TIT mínima proposta no Anexo, no caso adverso" "Justifica a TIT adotada: verifica se a pá admite o valor inicial do Anexo com o mesmo ar de arrefecimento." [["TIT" n(d.c.TIT,0)+" K" n(q.valor(9),0)+" K"]; ad] 9 "linha 73"
             "Sem arrefecimento" "Pá maciça, sem ar de arrefecimento nem revestimento" "Solução A. Indica se o arrefecimento é necessário para a TIT adotada." ["Ar de arrefecimento" n(100*t.zeta,1)+" %" "0 %"; "Revestimento cerâmico (TBC)" n(1000*t.t_tbc,2)+" mm" "sem revestimento"] 0 "célula B53"};
        x = zeros(8,3);  for i = 1:8, if L{i,5} > 0, x(i,:) = q.x(L{i,5},:); else, x(i,:) = [T.to.h_g NaN T.Tm(1)]; end, end
        [e, ~] = a1_estado(lim - x(:,3)', 25);
        for i = 1:8
            c = base(L(i,:));  c.excel = "Folha 3, " + L{i,6};  fo = lim - x(i,3);  z = double(abs(fo) < 1);      % uma casa decimal quando a margem é inferior a 1 K
            c.res = ["Temperatura do metal (K)" n(x(1,3),0) n(x(i,3),z) "≤ "+n(lim,0); "Margem para o limite de projeto (K)" n(lim-x(1,3),0) n(fo,z) "≥ 0"
                     "Margem para o limite da liga, "+n(t.T_cmsx,0)+" K" n(t.T_cmsx-x(1,3),0) n(t.T_cmsx-x(i,3),0) "≥ 0"
                     "Convecção do gás (W/m²K)" n(x(1,1),0) n(x(i,1),0) "–"; "Convecção nos furos (W/m²K)" n(x(1,2),0) n(x(i,2),0) "–"];
            c.est = [e(i) e(i) a1_estado(t.T_cmsx-x(i,3), 25) 0 0];
            c.frase = sn(1+(fo >= 0)) + ": metal a " + n(x(i,3),z) + " K, " + n(abs(fo),z) + " K " + abaixo(fo) + " do limite de projeto (+" + n(x(i,3)-x(1,3),0) + " K face ao caso base).";
            if fo < 0 && x(i,3) <= t.T_cmsx, c.frase = c.frase + " Não atinge o limite da liga: a consequência é a redução da vida da pá."; end
            c.graf = struct('tipo','lista', 'nomes',vertcat(L{:,1}), 'x',x(:,3), 'lim',lim, 'nomeLim',"Limite de projeto", 'eixo',"Temperatura do metal (K)", 'casas',0);
            C = [C c]; %#ok<AGROW>
        end
    case 4                                                      % PC4 e PC4.1: outras hipóteses para o mesmo ciclo, em cruzeiro
        S = R.S;  K = R.Cal;  c0 = R.C.cr.c;  at = @(nm) find(S.nome == nm, 1);
        fr = at("Análise fria");  sa = at("Sem arrefecimento");  ti = at("TIT mínima do Anexo");  op = at("OPR 30, ηpc do tamanho");
        g = ["cp dos gases na turbina" n(R.C.cr.cph,0)+" J/(kg·K)"];  ar = ["Ar de arrefecimento" n(100*d.t.zeta,1)+" %"];
        L = {"Tabela A-17" "Caso base: cp do ar da Tabela A-17, no ponto de projeto" "" strings(0,3) [c0 R.C.comb] "4"
             "Ar frio" "cp do ar frio em todo o motor" "Hipótese dos ciclos padrão a ar frio. Serve de comparação e quantifica a influência da temperatura no cp." [g n(d.m.gama*d.m.R/(d.m.gama-1),0)+" J/(kg·K)"; "γ dos gases na turbina" n(R.C.cr.gh,3) n(d.m.gama,1)] S.X(fr,22:23) "4.1, linha 49"
             "Gases reais" "Composição real dos gases de combustão" "Modelo mais rigoroso, com os coeficientes da NASA. Mostra que o ciclo adotado é ligeiramente otimista." [g "função da temperatura"; "Composição dos gases" "ar" "combustão completa"] [R.X.cr.c R.C.comb*R.X.cr.c/c0] "4, linhas 125 a 130"
             "Carga parcial" "Cruzeiro com o motor em carga parcial" "O motor é dimensionado pela descolagem. Em cruzeiro funciona a uma fração da potência disponível, com maior consumo." ["Carga do motor em cruzeiro" "ponto de projeto" n(100*R.L.carga,0)+" %"] K.projeto(3:4,1)' "4, quadro Carga parcial"
             "Ciclo calibrado" "Ciclo calibrado com motores reais" "Aproxima o consumo previsto ao de motores reais. Os motores e os erros estão no quadro Calibração do ciclo. Não entra no balanço de massa." ["Fator de calibração" "1" n(K.fator,3); "Carga do motor em cruzeiro" "ponto de projeto" n(100*R.L.carga,0)+" %"] K.projeto(3:4,2)' "4, linhas 190 a 208"
             "Sem arrefecimento" "Ciclo sem ar de arrefecimento" "Quantifica o custo do ar de arrefecimento. É um caso de comparação: sem ar, a pá não cumpre o limite térmico." [ar "0 %"] S.X(sa,22:23) "4.1, linha 29"
             "TIT superior" "TIT mínima proposta no Anexo" "A TIT aumenta o trabalho por kg de ar, mas exige mais ar de arrefecimento." [["TIT" n(d.c.TIT,0)+" K" n(S.X(ti,1),0)+" K"]; [ar n(100*S.X(ti,10),1)+" %"]] S.X(ti,22:23) "4.1, linha 48"
             "OPR 30" "Razão de pressões de 30" "A eficiência do compressor diminui com a altura das pás, e o ar de arrefecimento aumenta. Verifica o OPR adotado." ["OPR" n(d.c.OPR,0) "30"; "Eficiência do compressor" n(d.c.npc,2) n(S.X(op,3),3); [ar n(100*S.X(op,10),1)+" %"]] S.X(op,22:23) "4.1, linha 45"};
        x = vertcat(L{:,5});  re = 1000*d.a.c_cr;
        for i = 1:8
            c = base(L(i,:));  c.excel = "Folha " + L{i,6};  v = 100*(x(i,1)/c0 - 1);
            c.res = ["Consumo em cruzeiro (g/kWh)" n(c0,1) n(x(i,1),1) "–"; "Variação do consumo (%)" "–" sinal(v,1) "–"
                     "Combustível da missão, pelo ciclo (kg)" n(x(1,2),0) n(x(i,2),0) "–"; "Diferença face ao PT6A-67D real (%)" sinal(100*(c0/re-1),1) sinal(100*(x(i,1)/re-1),1) "–"];
            c.est = [0 0 0 0];  p = "O consumo ";  if v > 0, p = p + "aumenta "; else, p = p + "diminui "; end
            c.frase = p + n(abs(v),1) + " %, para " + n(x(i,1),1) + " g/kWh. A massa da aeronave não se altera: o balanço utiliza o consumo real do PT6A-67D.";
            c.graf = struct('tipo','lista', 'nomes',vertcat(L{:,1}), 'x',x(:,1), 'lim',re, 'nomeLim',"PT6A-67D real", 'eixo',"Consumo em cruzeiro (g/kWh)", 'casas',1);
            C = [C c]; %#ok<AGROW>
        end
    case 6                                                      % PC6, secções 2, 11, 17 e 21: folgas de massa
        U = R.U;  K = R.K;  G = R.G;  V = d.m.V_lim;  a3 = ["SAF" "LH₂" "Híbrida"];
        C = base({"Central" "Cenário central" "" strings(0,3)});
        nm = ["Favorável" "Adverso"];  j = [1 3];
        pq = ["Todos os dados incertos assumem em simultâneo o valor favorável. É o limite superior da folga." "Todos os dados incertos assumem em simultâneo o valor desfavorável. Só é recomendada uma arquitetura que cumpra neste cenário."];
        for i = 1:2
            k = j(i);  c = base({nm(i) "Cenário " + lower(nm(i)) pq(i) ...
                ["Variação da massa da aeronave (kg)" "0" sinal(K.d_aer(k),0); "C_D0" n(K.CD0([2 k]),3); "k da polar" n(K.k([2 k]),3); "Eficiência da hélice" n(K.np([2 k]),2); "Índice do tanque de LH₂" n(K.ig([2 k]),2); "Bateria (Wh/kg)" n(K.bat([2 k]),0)]});
            c.res = [["SAF";"LH₂";"Híbrida"] fv(U.folga(:,2)) fv(U.folga(:,k)) repmat("≤ "+n(U.m_lim,0),3,1); "Volume do LH₂ (m³)" n(U.volume(2,[2 k]),2) "≤ "+n(V,0); "Híbrida: potência em cruzeiro (kW)" n(U.pot.exigida([2 k]),0) "≤ "+n(U.pot.instalada(3,k),0)];
            c = fechar(c, U.folga(:,k)', U.volume(2,k), U.pot.instalada(3,k) - U.pot.exigida(k));  c.excel = "Folha 6, secção 2";
            c.graf = pares(a3, U.folga(:,2), U.folga(:,k), "central", lower(nm(i)));  C = [C c]; %#ok<AGROW>
        end
        nm = ["Tecnologia atual" "Tecnologia de 2040"];
        pq = ["O projeto combina dados atuais com hipóteses de 2040. Neste cenário, todas as arquiteturas utilizam apenas tecnologia disponível." "Todas as arquiteturas utilizam projeções para 2040, incluindo o motor. São hipóteses, não desempenho demonstrado."];
        for i = 1:2
            k = i + 1;  c = base({nm(i) nm(i) + " em todas as arquiteturas" pq(i) ...
                ["Motor: kg/kW face ao PT6A-67D" n(G.kgkW([1 k]),2); "Motor: consumo face ao PT6A-67D" n(G.consumo([1 k]),2); "Índice do tanque, central / adverso" n(G.ig(1,[1 k]),2)+" / "+n(G.ig(2,[1 k]),2); "Bateria (Wh/kg), central / adverso" n(G.bat(1,[1 k]),0)+" / "+n(G.bat(2,[1 k]),0); "Motor elétrico (kW/kg)" n(G.p_mot([1 k]),1)]});  c.muda = c.muda(c.muda(:,2) ~= c.muda(:,3),:);
            ce = [G.saf(1,:); G.lh2(1,:); G.hib(1,:)];  ad = [G.saf(2,:); G.lh2(2,:); G.hib(2,:)];
            c = datas(c, a3, ce(:,1), ce(:,k), ad(:,1), ad(:,k), G.vol([1 k]));
            c.res = [c.res; "Pontuação, " + ["SAF";"LH₂";"híbrida"] n(G.pont(:,[1 k]),3) repmat("–",3,1); "Arquitetura recomendada" G.escolha([1 k]) "–"
                     "TRL do LH₂ para pontuação igual à da SAF" n(G.TRL_min([1 k]),1) "–"];  c.est = [c.est zeros(1,5)];
            c.frase = c.frase + " Arquitetura recomendada: " + G.escolha(k) + ".";
            c.excel = "Folha 6, secções 17 e 21";  c.graf = pares(a3, ad(:,1), ad(:,k), "projeto, adverso", lower(nm(i)) + ", adverso");  C = [C c]; %#ok<AGROW>
        end
        nm = ["Motor CT7-5A2" "Perdas de instalação"];  ti = ["Motor de referência CT7-5A2" "PT6A-67D com perdas de instalação"];
        pq = ["Substitui a massa e o consumo específicos do PT6A-67D pelos do CT7-5A2, com pás arrefecidas. Verifica se a decisão depende do motor de referência." "Mesmo motor, com o consumo publicado para a mesma aeronave, incluindo as perdas de instalação (Pham et al. [82])."];
        for i = 1:2
            k = i + 1;  Q = U.real;  c = base({nm(i) ti(i) pq(i) ["Motor: kg/kW face ao PT6A-67D" n(Q.fatores([1 k],1)',2); "Motor: consumo face ao PT6A-67D" n(Q.fatores([1 k],2)',2)]});  c.muda = c.muda(c.muda(:,2) ~= c.muda(:,3),:);
            ce = [Q.saf(:,1) Q.lh2(:,1)]';  ad = [Q.saf(:,2) Q.lh2(:,2)]';
            c = datas(c, a3(1:2), ce(:,1), ce(:,k), ad(:,1), ad(:,k), Q.vol_lh2([1 k])');
            c.excel = "Folha 6, secção 11";  c.graf = pares(a3(1:2), ad(:,1), ad(:,k), "PT6A-67D, adverso", lower(extractBefore(nm(i),2)) + extractAfter(nm(i),1) + ", adverso");  C = [C c]; %#ok<AGROW>
        end
    case 7                                                      % PC7, secção 4: cenários de pesos
        W = R.W;  cr = ["Massa" "Energia" "TRL" "CO₂"];
        nm = ["Pesos base" "Massa × 0,8" "Massa × 1,2" "Prioridade: massa" "Prioridade: maturidade" "Prioridade: sustentab." "Sem energia" "Durabilidade"];
        pq = ["" "Reduz em 20 % o peso do critério dominante (guião, secção 12)." "Aumenta em 20 % o peso do critério dominante (guião, secção 12)." "A massa passa a representar 60 % da decisão." "A maturidade tecnológica passa a representar 60 % da decisão." ...
              "A intensidade carbónica do combustível passa a representar 60 % da decisão." "Retira o critério com menor diferença entre alternativas." "Acrescenta um critério de durabilidade com 10 %, com a pontuação máxima para o LH₂, por não haver dados publicados."];
        for i = 1:8
            m = [cr' n(100*W.pesos(1,:)',0)+" %" n(100*W.pesos(i,:)',0)+" %"];  if i == 8, m(5,:) = ["Durabilidade" "0 %" "10 %"]; end
            c = base({nm(i) W.cenarios(i) pq(i) m});  y = W.pont(i,:);  q = y;  q(~W.elegivel) = -inf;  [mx, ie] = max(q);
            rec = "Nenhuma";  if mx > -inf, rec = W.nomes(ie); end
            c.res = ["Pontuação, " + ["SAF";"LH₂";"híbrida"] n(W.pont(1,:)',3) n(y',3) repmat("–",3,1); "Maior pontuação" W.melhor(1) W.melhor(i) "–"; "Arquitetura recomendada" W.escolha rec "–"];
            c.est = zeros(1,5);
            c.frase = "Maior pontuação: " + W.melhor(i) + " (" + n(max(y),3) + ").";
            if rec == "Nenhuma", c.frase = c.frase + " Nenhuma arquitetura cumpre as restrições.";
            elseif rec ~= W.melhor(i), c.frase = c.frase + " Não pode ser recomendada: não cumpre no cenário adverso. Arquitetura recomendada: " + rec + ".";
            elseif rec == W.escolha, c.frase = c.frase + " A recomendação mantém-se.";
            else, c.frase = c.frase + " A recomendação passa a " + rec + "."; end
            c.excel = "Folha 7, linha " + (34+i);  c.graf = pares(W.nomes, W.pont(1,:)', y', "pesos base", lower(extractBefore(W.cenarios(i),2)) + extractAfter(W.cenarios(i),1));  c.graf.eixo = "Pontuação";  c.graf.casas = 3;  C = [C c]; %#ok<AGROW>
        end
end

    function c = fechar(c, folga, vol, pot)                          % cores e conclusão a partir das folgas e do volume
        mg = 0.1*R.M.m_proj;  c.est = [a1_estado(folga, mg) a1_estado(d.m.V_lim - vol, 0.1*d.m.V_lim) a1_estado(pot, 0.05*R.U.pot.instalada(3,1))];
        ok = folga >= 0;  ok(3) = ok(3) && pot >= 0;  ok(2) = ok(2) && vol <= d.m.V_lim;  c.frase = quem(["SAF" "LH₂" "Híbrida"], ok, lower(extractBefore(c.titulo, 2)) + extractAfter(c.titulo, 1));
    end
    function t = fv(f), t = n(R.U.m_lim - f, 0) + " (" + n(f, 0) + ")"; end       % valor absoluto à descolagem e folga até ao limite
    function c = datas(c, a, c0, c1, a0, a1, vol)
        mg = 0.1*R.M.m_proj;  m = numel(a);  c.res = strings(0,4);  c.est = [];
        for r = 1:m
            c.res = [c.res; a(r)+", central" fv([c0(r) c1(r)]) "≤ "+n(R.U.m_lim,0); a(r)+", adverso" fv([a0(r) a1(r)]) "≤ "+n(R.U.m_lim,0)];  c.est = [c.est a1_estado([c1(r) a1(r)], mg)];
        end
        c.res(end+1,:) = ["Volume do LH₂, adverso (m³)" n(vol,2) "≤ "+n(d.m.V_lim,0)];  c.est(end+1) = a1_estado(d.m.V_lim - vol(2), 0.1*d.m.V_lim);
        ok = (a1 >= 0 & c1 >= 0)';  p = R.U.pot;
        if m == 3                                               % a híbrida também tem de manter M 0,42
            c.res(end+1,:) = ["Híbrida, adverso: potência em cruzeiro (kW)" n(p.exigida([3 3]),0) "≤ "+n(p.instalada(3,3),0)];  c.est(end+1) = a1_estado(p.instalada(3,3) - p.exigida(3), 0.05*p.instalada(3,3));  ok(3) = ok(3) && p.exigida(3) <= p.instalada(3,3);
        end
        ok(2) = ok(2) && vol(2) <= d.m.V_lim;  c.frase = quem(a, ok, "cenário central e no adverso");
    end
end

function c = base(L)
c = struct('botao',L{1}, 'titulo',L{2}, 'porque',L{3}, 'muda',L{4}, 'res',strings(0,4), 'est',[], 'frase',"", 'excel',"", 'graf',[]);
end
function g = pares(nomes, x0, x1, n0, n1), g = struct('tipo','pares', 'nomes',nomes, 'x',[x0(:) x1(:)], 'series',[n0 n1], 'eixo',"Folga de massa (kg)", 'casas',0); end
function t = quem(a, ok, onde)
v = ["Cumpre" "Cumprem"];  u = [" Não cumpre: " " Não cumprem: "];
if ~any(ok), t = "Nenhuma arquitetura cumpre no " + onde + ".";  return, end
t = v(1+(sum(ok) > 1)) + " no " + onde + ": " + junta(a(ok)) + ".";
if any(~ok), t = t + u(1+(sum(~ok) > 1)) + junta(a(~ok)) + "."; end
end
function t = junta(a), a(a == "Híbrida") = "híbrida";  t = join(a, ", "); end
function t = abaixo(f), t = "abaixo";  if f < 0, t = "acima"; end, end
function t = n(x, casas), t = replace(compose("%." + casas + "f", x), [".", "-"], [",", "−"]);  t(isnan(x)) = "–"; end
function t = sinal(x, casas), t = n(x, casas);  if x > 0, t = "+" + t; end, end
