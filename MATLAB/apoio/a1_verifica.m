function V = a1_verifica(R)
%A1_VERIFICA  Quadros de cumprimento da GUI: verificações, resultados por etapa, requisitos, matriz, cenários e margens.
%   Cada quadro tem cab (cabeçalho), txt (texto) e est (0 sem requisito, 1 cumpre, 2 folga curta, 3 não cumpre).
%   Não faz contas novas: só compara resultados de a1_modelo com os limites.
d = R.d;  M = R.M;  U = R.U;  W = R.W;  G = R.G;
mg = struct('massa', 0.1*M.m_proj, 'vol', 0.1*d.m.V_lim, 'T', 25, 'pot', 0.05, 'pts', 0.05, 'peso', 5, 'trl', 1, 'np', 0.05);
V.margens = mg;

%% Faixa de cima: as verificações com limite, e a decisão
f = [min(R.V.folga), M.m_proj-R.I.total(1), U.folga(1,3), U.folga(2,3), d.m.V_lim-U.volume(2,3), d.t.T_lim-R.T.Tm_adv(3), NaN];
m = [mg.pot, mg.massa, mg.massa, mg.massa, mg.vol, mg.T, 1];
[~, o] = sort(W.pont(1,:), 'descend');  a = find(W.nomes == W.escolha);  if isempty(a), a = o(1); end      % a escolha respeita primeiro as restrições
b = o(find(o ~= a, 1));  van = W.pont(1,a) - W.pont(1,b);
V.topo.cab = ["Potência" "Massa SAF" "Folga SAF, adverso" "Folga LH₂, adverso" "Volume LH₂, adverso" "Metal da pá, adverso" "Consumo ciclo" "Arquitetura"];
V.topo.txt = [n(M.P_inst/1000,0)+" kW"  n(R.I.total(1),0)+" kg"  n(U.folga(1,3),0)+" kg"  n(U.folga(2,3),0)+" kg"  n(U.volume(2,3),2)+" m³"  n(R.T.Tm_adv(3),0)+" K"  n(R.C.cr.c,1)+" g/kWh"  W.nomes(a)+"  "+n(W.pont(1,a),3)
              "≥ "+n(max(R.V.exigida),0)+" kW"  "≤ "+n(M.m_proj,0)+" kg"  "≥ 0 kg"  "≥ 0 kg"  "≤ "+n(d.m.V_lim,0)+" m³"  "≤ "+n(d.t.T_lim,0)+" K"  "sem limite"  W.nomes(b)+"  "+n(W.pont(1,b),3)];
[e, t] = a1_estado([f van], [m mg.pts]);
t(8) = "Reduzida";  if e(8) == 1, t(8) = "Ampla"; end
if e(8) == 3, e(8) = 2; end                                     % outra tem mais pontos, mas não cumpre as restrições
if W.escolha == "Nenhuma", e(8) = 3;  t(8) = "Não cumpre"; end
V.topo.est = e;  e1 = e;  V.topo.txt(3,:) = t;
o = [1 6 2 3 4 5 8];  V.topo.cab = V.topo.cab(o);  V.topo.txt = V.topo.txt(:,o);  V.topo.est = V.topo.est(o);     % ordem de trabalho
V.topo.etapa = [1 3 5 6 6 6 7];

%% Resultados de cada etapa: {nome, valor, casas, unidade, sinal do limite, limite, margem}
A = R.A;  T = R.T;  C = R.C;  I = R.I;  kg = " kg";  s = {"" NaN NaN};      % s: sem limite
Z = {{"Potência instalada"         M.P_inst/1000     0 " kW"    "≥ " max(R.V.exigida) mg.pot*max(R.V.exigida)
      "Potência em cruzeiro"       M.P_cr/1000       0 " kW"    s{:}
      "Energia no veio"            M.E_tot           0 " MJ"    s{:}
      "Massa disponível"           M.m_proj          0 kg       s{:}}
     {"Massa SAF"                  A.total(1)        0 kg       "≤ " M.m_proj mg.massa
      "Massa LH₂"                  A.total(2)        0 kg       "≤ " M.m_proj mg.massa
      "Massa híbrida"              A.total(3)        0 kg       "≤ " M.m_proj mg.massa
      "Massa elétrica"             A.total(4)        0 kg       "≤ " M.m_proj mg.massa
      "Volume do LH₂"              A.volume(2)       2 " m³"    "≤ " d.m.V_lim mg.vol}
     {"Metal, valores centrais"    T.Tm(3)           0 " K"     "≤ " d.t.T_lim mg.T
      "Metal, caso adverso"        T.Tm_adv(3)       0 " K"     "≤ " d.t.T_lim mg.T
      "Eficácia φ, centrais"       T.phi(3)          2 ""       "≥ " T.phi_min(2) 0.05
      "Eficácia φ, caso adverso"   T.phi_adv(2)       2 ""       "≥ " T.phi_adv(1) 0.05
      "Ar de arrefecimento"        100*d.t.zeta      1 " %"     s{:}}
     {"Consumo em cruzeiro"        C.cr.c            1 " g/kWh" s{:}
      "Consumo na descolagem"      C.to.c            1 " g/kWh" s{:}
      "Cruzeiro, carga parcial"    R.L.c             1 " g/kWh" s{:}
      "Face ao CT7-5 real"         100*C.d_real      1 " %"     s{:}
      "Cruzeiro, ciclo calibrado"  R.Cal.projeto(3,2) 1 " g/kWh" s{:}}
     {"Massa SAF"                  I.total(1)        0 kg       "≤ " M.m_proj mg.massa
      "Massa LH₂"                  I.total(2)        0 kg       "≤ " M.m_proj mg.massa
      "Volume SAF"                 I.volume(1)       2 " m³"    "≤ " d.m.V_lim mg.vol
      "Volume LH₂"                 I.volume(2)       2 " m³"    "≤ " d.m.V_lim mg.vol}
     {"Folga SAF, adverso"         U.folga(1,3)      0 kg       "≥ " 0 mg.massa
      "Folga LH₂, adverso"         U.folga(2,3)      0 kg       "≥ " 0 mg.massa
      "Folga híbrida, adverso"     U.folga(3,3)      0 kg       "≥ " 0 mg.massa
      "Volume LH₂, adverso"        U.volume(2,3)     2 " m³"    "≤ " d.m.V_lim mg.vol}
     {"Pontuação SAF"              W.pont(1,1)       3 ""       s{:}
      "Pontuação LH₂"              W.pont(1,2)       3 ""       s{:}
      "Pontuação híbrida"          W.pont(1,3)       3 ""       s{:}}};
for k = 1:7
    q = Z{k};  V.etapa(k).txt = strings(0,3);  V.etapa(k).est = [];
    for i = 1:size(q,1)
        if q{i,5} == "", ei = 0;  lim = "–";
        else, fo = q{i,2} - q{i,6};  if q{i,5} == "≤ ", fo = -fo; end, ei = a1_estado(fo, q{i,7});  lim = q{i,5} + n(q{i,6}, q{i,3}*(q{i,6} ~= round(q{i,6}))); end      % limite inteiro: sem casas
        V.etapa(k).txt(i,:) = [q{i,1} n(q{i,2}, q{i,3})+q{i,4} lim];  V.etapa(k).est(i) = ei;
    end
end

%% 1. Requisitos por arquitetura
h = [G.saf(2,2) G.lh2(2,2) G.hib(2,2) NaN];
x = {"Massa, central (kg)"      "≤ "+n(M.m_proj,0)   W.massa               M.m_proj-W.massa            mg.massa 0
     "Folga no adverso (kg)"     "≥ 0"                [U.folga(:,3)' NaN]   [U.folga(:,3)' NaN]         mg.massa 0
     "Volume, central (m³)"     "≤ "+n(d.m.V_lim,0)  W.volume              d.m.V_lim-W.volume          mg.vol   2
     "Volume, adverso (m³)"             "≤ "+n(d.m.V_lim,0)  [U.volume(:,3)' NaN]  d.m.V_lim-[U.volume(:,3)' NaN] mg.vol 2
     "Folga no adverso, tecnologia atual (kg)" "≥ 0"              h                     h                           mg.massa 0};
V.req.cab = ["Requisito" "Limite" "SAF" "LH₂" "Híbrida" "Elétrica"];
for i = 1:size(x,1)
    V.req.txt(i,:) = [x{i,1} x{i,2} n(x{i,3}, x{i,6})];  V.req.est(i,:) = [0 0 a1_estado(x{i,4}, x{i,5})];
end
pior = max(V.req.est(1:4,3:6), [], 1);  c = ["-" "Cumpre" "Folga reduzida" "Não cumpre"];
V.req.txt(6,:) = ["Conclusão" "" c(pior+1)];  V.req.est(6,:) = [0 0 pior];

%% 2. Matriz de decisão: verde a melhor nota, amarelo até 0,10 abaixo, vermelho o resto
nm = ["Massa" "Energia" "TRL" "CO₂ (g/MJ)"];  V.mat.cab = ["Critério" "Peso" "SAF" "LH₂" "Híbrida"];
for i = 1:4
    y = W.nota(i,1:3);  V.mat.txt(i,:) = [nm(i) n(100*W.pesos(1,i),0)+" %" n(y,3)];  V.mat.est(i,:) = [0 0 nota(y)];
end
y = W.pont(1,:);  V.mat.txt(5,:) = ["Pontuação" "100 %" n(y,3)];  V.mat.est(5,:) = [0 0 nota(y)];

%% 3. Cenários de pesos: a escolha da base mantém-se?
V.cen.cab = ["Cenário" "SAF" "LH₂" "Híbrida" "Diferença" "Maior pontuação"];
for i = 1:8
    y = W.pont(i,:);  q = y;  q(a) = -inf;  v = y(a) - max(q);
    V.cen.txt(i,:) = [W.cenarios(i) n(y,3) n(v,3) W.melhor(i)];  V.cen.est(i,:) = [0 0 0 0 0 a1_estado(v, mg.pts)];
end
V.cen.escolha = W.nomes(a);

%% 4. Folgas até um requisito falhar ou a escolha mudar
p = 100*W.pesos(1,:);  H = R.O;  c = U.crit;
z = {"Peso do CO₂ (%)"                 p(4)             "≤ " 100*W.peso_troca    -1 mg.peso 1 "Maior pontuação do LH₂"
     "Peso do TRL (%)"                 p(3)             "≥ " 100*H.viragem(3)    +1 mg.peso 1 "Maior pontuação do LH₂"
     "TRL do LH₂"                      d.w.TRL_lh2      "≤ " W.TRL_min           -1 mg.trl  1 "Maior pontuação do LH₂"
     "Eficiência da hélice, adverso"   d.u.np_adv       "≥ " c.np                +1 mg.np   3 "SAF não cumpre a massa"
     "Aumento de consumo (%)"       0                "≤ " 100*c.consumo       -1 10      1 "SAF não cumpre a massa"
     "Metal da pá, adverso (K)"        R.T.Tm_adv(3)    "≤ " d.t.T_lim           -1 mg.T    0 "Rever TIT ou ar"
     "Potência instalada (kW)"         M.P_inst/1000    "≥ " max(R.V.exigida)    +1 mg.pot*max(R.V.exigida) 0 "Rever razão de subida"};
V.mar.cab = ["Grandeza" "Valor" "Limite" "Folga" "Estado" "Consequência"];
for i = 1:size(z,1)
    fo = z{i,5}*(z{i,2} - z{i,4});  [e, t] = a1_estado(fo, z{i,6});  lim = z{i,3} + n(z{i,4}, z{i,7});
    if isnan(z{i,4}), lim = "sem limiar"; end
    V.mar.txt(i,:) = [z{i,1} n(z{i,2}, z{i,7}) lim n(fo, z{i,7}) t z{i,8}];  V.mar.est(i,:) = [0 0 0 0 e 0];
end

%% 5. Formas de pontuar: a escolha é a mesma?
V.met.cab = ["Método de agregação" "SAF" "LH₂" "Híbrida" "Maior pontuação"];
for i = 1:5, V.met.txt(i,:) = [R.N.nomes(i) n(R.N.pont(i,:),3) R.N.melhor(i)];  V.met.est(i,:) = [0 0 0 0 1 + 2*(R.N.melhor(i) ~= W.nomes(a))]; end
V.met.frase = W.nomes(a) + " com a maior pontuação em " + sum(R.N.melhor == W.nomes(a)) + " de 5 métodos de agregação.";

%% Conclusão de cada quadro, numa frase
ok = W.nomes(pior(1:3) < 3 & pior(1:3) > 0);  if isempty(ok), ok = "nenhuma"; end
V.req.frase = "Arquiteturas que cumprem todos os requisitos: " + join(ok, ", ") + ".";
V.mat.frase = "Arquitetura recomendada: " + W.escolha + ". Pontuação de " + n(W.pont(1,a),3) + ", face a " + n(W.pont(1,b),3) + " (" + W.nomes(b) + ").";
if W.escolha == "Nenhuma", V.mat.frase = "Nenhuma arquitetura cumpre as restrições nos cenários central e adverso."; end
if sum(W.elegivel) == 1, V.mat.frase = V.mat.frase + " É a única que cumpre as restrições no cenário adverso."; end
if W.escolha ~= "Nenhuma" && W.escolha ~= W.melhor(1), V.mat.frase = V.mat.frase + " A maior pontuação é a de " + W.melhor(1) + ", que não cumpre as restrições."; end
if e1(1) == 3, V.mat.frase = V.mat.frase + " Potência instalada insuficiente."; end
if e1(6) == 3, V.mat.frase = V.mat.frase + " Temperatura do metal da pá acima do limite."; end
V.cen.frase = W.nomes(a) + " com a maior pontuação em " + sum(W.melhor == W.nomes(a)) + " de 8 cenários de pesos.";
curtas = V.mar.est(:,5);  V.mar.frase = "Folgas reduzidas: " + sum(curtas == 2) + " de " + numel(curtas) + ".";
if any(curtas == 3), V.mar.frase = V.mar.frase + " Limites excedidos: " + sum(curtas == 3) + "."; end
end

function e = nota(y)
e = 2*ones(size(y));  dif = max(y) - y;  e(dif < 1e-9) = 1;  e(dif > 0.1) = 3;
end
function t = n(x, casas)
t = replace(compose("%." + casas + "f", x), [".", "-"], [",", "−"]);  t(isnan(x)) = "–";
end
