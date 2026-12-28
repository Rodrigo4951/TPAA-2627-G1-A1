%% Testes ao modelo: contas que têm de dar certo por razões físicas, não por comparação
pasta = fileparts(mfilename('fullpath'));
addpath(pasta, fullfile(pasta,'modelo'), fullfile(pasta,'apoio'));
R = a1_modelo();  d = R.d;  n = 0;  falhas = 0;
t = @(nome, ok) fprintf('%-6s %s\n', subsref(["FALHA" "ok"], substruct('()', {1+ok})), nome);

ar = gas_ideal("SAF", 0);
L = {
% Conservação
'Balanço global de energia do ciclo fecha a zero'         abs(R.C.cr.fecho) < 1e-9 && abs(R.C.to.fecho) < 1e-9
'Soma das energias dos segmentos = energia total'         abs(sum(R.M.E) - R.M.E_tot) < 1e-9
'Parcelas da massa somam o total'                         max(abs(sum(R.A.parcelas) - R.A.total)) < 1e-9
'Energia do LH₂ = energia da SAF × f_H2'                  abs(R.A.E_in(2)/R.A.E_in(1) - d.a.f_H2) < 1e-9
'f_H2 dos dados = o que o ciclo com H₂ dá (±0,002)'       abs(1 + R.X.dE_H2(1) - d.a.f_H2) < 0.002
% Casos com solução exata
'Ciclo ideal: η = 1 − 1/OPR^((γ−1)/γ)'                    abs(R.S.eta_ideal(1) - R.S.eta_ideal(2)) < 1e-9
'Atmosfera a 4500 m: 57,7 kPa e 0,777 kg/m³ (Anexo)'      abs(R.M.p/1000 - 57.7) < 0.05 && abs(R.M.rho - 0.777) < 0.0005
'Valor crítico de η_p põe a folga adversa a zero'         critico(d, 'np', R.U.crit.np)
'Valor crítico do índice do tanque idem'                  critico(d, 'ig', R.U.crit.ig)
% Verificação independente
'Breguet a menos de 3 % do combustível de cruzeiro'       abs(R.C.d_breguet) < 0.03
'Combustível por km e por kg de MTOM a menos de 10 % do 1900D' abs(R.U.kg_km/0.82*7815/d.m.MTOM - 1) < 0.10
% Tanque de LH₂
'Calor no isolamento reproduz a fonte a menos de 1 %'     R.Z.erro < 0.01
'Parede da fonte: 1,86 mm no cilindro (tabela 13)'        abs(2.08*0.1*1.5*0.85/143*1000 - 1.86) < 0.01
'Índice estimado do tanque a menos de 0,05 do usado'      abs(R.Z.indice - d.a.ig) < 0.05
% Tanque na fuselagem e hélice
'Cabina com o diâmetro do tanque -> o mesmo tanque'       mesma(d, R) < 1e-9
'Cabina mais estreita -> tanque mais comprido e maior'    all(diff(sortrows([R.F.D_max R.F.comprimento R.F.volume(:,1)])) .* [1 -1 -1] > 0, 'all')
'Hélice: eficiência usada abaixo da máxima teórica'       all(R.H.usada < R.H.maxima)
'Hélice maior -> máximo teórico mais alto'                all(muda(d,'m','D_hel',3.2).H.maxima > R.H.maxima)
% Tamanho das pás da turbina
'Pás: com os dados da NASA a escala é 1'                  abs(pa_furos(1478, 600, 0.952, 9.12e5, 0.04, d.t).escala - 1) < 1e-12
'Pás: mais pressão -> pá mais baixa'                      muda(d,'c','OPR',35).T.to.altura < R.T.to.altura
'Pás: o calor que entra é o que o ar leva'                calor_pa(R) < 1e-9
'Pás: sem ar o metal fica à temperatura do gás'           abs(quase_sem_ar(d, R) - R.T.to.T_rel) < 2
'Pás: mais ar, TBC ou furos -> metal mais frio'           muda(d,'t','zeta',0.06).T.to.Tm < R.T.to.Tm && R.T.Tm(3) < R.T.Tm(2) && muda(d,'t','n_furos',12).T.to.Tm < R.T.to.Tm
'Varrimento: converge até 10 % de ar (< 1,5 %)'           R.B.Bii.conv < 0.015
'Varrimento: o projeto gasta até 1 % mais do que o mínimo' R.B.Bii.c(R.B.base20)/R.B.melhor(3,4) - 1 < 0.01
'Varrimento: e pede um motor mais pequeno do que o mínimo' R.B.Bii.ar(R.B.base20) < R.B.melhor(3,6)
'Varrimento: o ar mínimo dá T_lim no caso adverso'        abs(no_limite(d, R) - d.t.T_lim) < 1
'Ar do projeto acima do mínimo e até 1 ponto'             d.t.zeta > R.B.Bii.zeta(R.B.base20) && d.t.zeta < R.B.Bii.zeta(R.B.base20) + 0.01
% Ligações entre parâmetros (a1_ligado, usado na GUI)
'Ligações: no ponto de projeto dá o mesmo que o modelo'   max(abs(a1_saidas(a1_ligado(quase(d))).valor - a1_saidas(a1_ligado(d)).valor)) < 1e-4 && isequal(a1_ligado(d).U.folga, R.U.folga)
'Ligações: o ar mínimo é o do varrimento da PC3'          abs(a1_ligado(d).lig.z_min - R.B.Bii.zeta(R.B.base20)) < 1e-9
'Ligações: mais TIT -> mais ar -> mais consumo -> mais massa' cadeia(d)
'Ligações: o total junta o efeito direto e o indireto'    total(d)
'Ligações: os pesos somam sempre 1'                       abs(sum(cell2mat(struct2cell(so_pesos(a1_ligado(com(d,'w','co2',0.3)).d.w)))) - 1) < 1e-12
'Explorar: as lacunas apontam para nomes que existem'     nomes_certos(d)
'Gamas: todas têm origem e o valor do projeto está dentro' gamas_certas()
% Apresentação
'Todos os quadros da GUI abrem sem erro'                  quadros(R)
'As 29 figuras têm explicação completa'                   explicadas()
'Decisão: pontuação superior sem cumprir não é escolhida'  tresTRL(d)
'Folga total: a do projeto é maior do que a do 1900D'       R.I.real(6,1) > R.I.real(6,2) && abs(R.I.real(6,1) - M_folga(R)) < 1e-9
'Métodos de agregação: o adotado é o da PC7; todos dão a SAF' isequal(R.N.pont(1,:), R.W.pont(1,:)) && all(R.N.melhor == "SAF")
'Referências: todas as citadas existem na lista'           citadas()
'Etapas: 7 completas e figuras numeradas sem falhas'       numeradas()
'Todos os parâmetros têm descrição'                         all(isKey(a1_parametros(), a1_campos()))
'Cores: verde, amarelo e vermelho nos limites certos'     isequal(a1_estado([5 1 0 -1 NaN], 2), [1 2 2 3 0])
'Estados da GUI iguais aos do modelo (folga no adverso)'  isequal(a1_verifica(R).req.est(2,3:5) < 3, (R.U.folga(:,3) >= 0)')
% Propriedades do H₂, carga parcial e pesos
'H₂ a 1 atm: 70,8 kg/m³ (Anexo) e 446 kJ/kg'              abs(h2_saturado(1.01325) - 70.8) < 0.05 && abs(calor_h2(1.01325) - 446) < 0.2
'H₂: mais pressão -> menos denso -> tanque maior'         muda(d,'l','p_max',3).A.tq.V_ext > R.A.tq.V_ext
'Carga parcial a 100 % devolve o ponto de projeto'        abs(parcial(R, 1) - R.C.cr.c) < 1e-9
'Carga parcial: a potência obtida é a pedida (0,01 %)'    abs(R.L.it(6,4)/R.L.carga - 1) < 1e-4
'Menos carga -> mais consumo'                             parcial(R, 0.6) > parcial(R, 0.8)
'Topo da subida: a razão máxima dá folga nula'            abs(R.V.topo(3,3)) < 1e-9 && abs(R.V.topo(1,3) - R.V.folga(3)) < 1e-9
'Pesos: a base é o rank-sum da ordem do grupo'            all(abs(R.O.usados - R.O.pesos(1,:)) < 1e-9)
'Pesos: todos os métodos somam 1'                         all(abs(sum(R.O.pesos, 2) - 1) < 1e-9)
'A energia do LH₂ não altera a nota do CO₂'                isequal(muda(d,'a','f_H2',0.9).W.nota(4,:), R.W.nota(4,:))
'Pesos: no peso de viragem do CO₂ há empate'              abs(R.O.viragem(4) - R.W.peso_troca) < 1e-9
'Influência: os pontos somam a vantagem da SAF'           abs(sum(R.O.pontos) - (R.W.pont(1,1) - R.W.pont(1,2))) < 1e-12
'SAF com maior pontuação em 8 das 24 ordens'           R.O.ordens_saf == 8
'TRL na razão mínima face ao CO₂ dá empate'               abs(empate(R)) < 1e-12
'Carga em cruzeiro dentro dos motores publicados'         R.L.dentro == "Sim"
'Domínio exato = simulação com 200 000 pesos (±1 %)'      abs(simula(R) - R.O.dominio(1)) < 0.01
% Decisão com tudo a variar
'Decisão: caso central igual à diferença da PC7 (só 2 finalistas)' abs(central(R) - (R.W.pont(1,1) - R.W.pont(1,2))) < 1e-3
'Decisão: mais TRL do LH₂ -> a SAF nunca ganha mais'      all(R.J.ganha(5:8) <= R.J.ganha(1:4))
% Comparação por datas: tem de dar o mesmo que correr todo o modelo com esses dados
'Tudo hoje = modelo completo com dados de hoje'           datas(d, R, 2) < 1e-6
'Tudo 2040 = modelo completo com dados de 2040'           datas(d, R, 3) < 1e-6
'Coluna Projeto = cenários da PC6'                        max(abs([R.G.saf(:,1); R.G.lh2(:,1); R.G.hib(:,1)] - reshape(R.U.folga(1:3,2:3)',[],1))) < 1e-9
% cp variável (NASA TM-4513)
'Ar a 25 °C: cp de 1004 a 1006 e R = 287,05'              abs(ar.cp(298.15) - 1005) < 1 && abs(ar.R - 287.05) < 0.05
'cp é a derivada da entalpia (a 1500 K)'                  abs((ar.h(1500.5)-ar.h(1499.5)) - ar.cp(1500)) < 0.01
'cp e entropia contínuos aos 1000 K'                      abs(ar.cp(999.999)-ar.cp(1000)) < 1 && abs(ar.s(999.999)-ar.s(1000)) < 1
'Ciclo com cp variável fecha a energia'                   fecho(d, R) < 1e-6
'Os gases do H₂ têm mais água e mais cp do que os da SAF' R.X.H2cr.cp4 > R.X.cr.cp4
% Tendências esperadas
'Mais TIT -> mais trabalho específico'                    muda(d,'c','TIT',1800).C.cr.w > R.C.cr.w
'Melhor compressor -> menos consumo'                      muda(d,'c','npc',0.90).C.cr.c < R.C.cr.c
'Mais isolamento -> evapora menos e ocupa mais'           all(diff(R.Z.evapora) < 0) && all(diff(R.Z.volume) > 0)
'Tanque: a espuma da fonte pesa 191 kg'                   abs(espuma_fonte(d, R)/191.445 - 1) < 0.01
'Isolamento usado: o de menor soma'                       R.Z.melhor == d.a.isol
'Menos tempo no chão -> menos isolamento'                 muda(d,'l','t_chao',2).Z.melhor < R.Z.melhor
'Mais alcance -> mais combustível, mesma potência'        muda(d,'m','alcance',600).A.comb(1) > R.A.comb(1) && muda(d,'m','alcance',600).M.P_inst == R.M.P_inst
'Pá mais quente permitida -> menos ar'                    muda(d,'t','T_lim',1250).B.melhor(3,3) < R.B.Bii.zeta(R.B.base20)
'Melhor tanque -> LH₂ mais leve, SAF igual'               muda(d,'a','ig',0.45).I.total(2) < R.I.total(2) && muda(d,'a','ig',0.45).I.total(1) == R.I.total(1)
'Mais peso do CO₂ não muda o ponto de troca'              abs(pesos(d,0.3) - R.W.peso_troca) < 1e-9
'Regressão: R² = 1 − interações, entre 0,95 e 1'          all(R.U.fat.R2 > 0.95 & R.U.fat.R2 < 1)};

for i = 1:size(L,1), t(L{i,1}, L{i,2});  n = n + 1;  falhas = falhas + ~L{i,2}; end
fprintf('\n%d testes, %d falhas\n', n, falhas);

function d = com(d, g, c, v), d.(g).(c) = v; end
function d = quase(d), d.c.Tref = d.c.Tref*(1 + 1e-12); end      % obriga a fazer as contas todas
function ok = cadeia(d)
a = a1_ligado(d);  b = a1_ligado(com(d,'c','TIT',1600));
ok = b.d.t.zeta > a.d.t.zeta && b.d.a.c_cr > a.d.a.c_cr && b.I.total(1) > a.I.total(1) && b.A.tanque(2) > a.A.tanque(2) && b.U.folga(1,3) < a.U.folga(1,3);
end
function ok = total(d)
% A TIT muda o consumo diretamente e através do ar da pá. Com o ar preso ao valor do projeto só fica a parte direta
e = com(d,'c','TIT',1600);  t = a1_ligado(e);  direto = a1_modelo(e);  p = t.d;  p.t.zeta = d.t.zeta;  sem_ar = a1_modelo(p);
ok = t.C.cr.c > sem_ar.C.cr.c && t.C.cr.c > direto.C.cr.c;
end
function w = so_pesos(w), w = struct('a',w.massa,'b',w.energia,'c',w.trl,'d',w.co2); end
function ok = tresTRL(d), d.w.TRL_lh2 = 9;  R = a1_modelo(d);  ok = R.W.melhor(1) == "LH₂" && R.W.escolha == "SAF"; end
function x = M_folga(R), x = R.d.m.MTOM - (R.I.m_desc(1) - R.M.m_margem); end
function ok = gamas_certas()
[~, P] = a1_dados();  G = a1_gamas();  ok = isequal(sort(P.campo'), G.keys) && all(P.valor >= P.minimo - 1e-12 & P.valor <= P.maximo + 1e-12);
for i = 1:height(P)
    g = G(P.campo{i});  livre = ismember(g.tipo, ["publicada" "definicao" "ensaio"]);  ok = ok && strlength(g.origem) > 5 && livre == (P.maximo(i) > P.minimo(i));
    if g.tipo == "publicada", ok = ok && (contains(g.origem, "[") || contains(g.origem, "Anexo")); end
end
end
function ok = nomes_certos(d)
L = a1_lacunas();  s = a1_saidas(a1_ligado(d));  c = split(join(string(L.campos)));
ok = all(ismember(string(L.resultado), s.nome)) && all(ismember(c, string(a1_campos()))) && numel(unique(s.nome)) == height(s);
end
function ok = explicadas()
I = a1_info();  c = struct2cell(I(:));  ok = numel(I) == 29 && all(strlength(string(c(:))) > 0) && all(ismember(split(join(string({I.campos}))), string(a1_campos())));
end
function ok = citadas()
[~, P] = a1_dados();  k = str2double(string(regexp(strjoin(P.fonte, ' '), '\[(\d+)\]', 'tokens')));  F = a1_refs();
ok = all(ismember(k, F.n)) && isequal(F.n', 1:height(F));
end
function ok = numeradas()
% Em cada etapa as figuras têm de ser 1, 2, 3... e o número da etapa tem de bater certo com o grupo
E = struct2cell(a1_etapas());  I = a1_info();  q = split(string({I.num})', ".");  ok = size(E,3)*size(E,2)*size(E,1) == 42 && all(strlength(string(E(:))) > 0) && all("PC" + q(:,1) == string({I.grupo})');
for k = 1:7, x = sort(str2double(q(q(:,1) == string(k), 2)));  ok = ok && isequal(x', 1:numel(x)) && ~isempty(x); end
end
function c = a1_campos(), [~, P] = a1_dados();  c = P.campo; end
function ok = quadros(R)
m = a1_mapa(R);  ok = true;
for i = 1:height(a1_folhas()), try, a1_folhas(m, i); catch e, ok = false;  fprintf('  quadro %d: %s\n', i, e.message); end, end
end
function y = empate(R), q = R.O.usados;  q(3) = R.O.razao_min*q(4);  y = q*R.O.dif'; end
function h = calor_h2(p), [~, h] = h2_saturado(p); end
function c = parcial(R, x)
e = entradas_ciclo(R.d, R.M, "cruzeiro");  e.zeta = R.d.t.zeta;  c = carga_parcial(e, x).c;
end
function f = simula(R)
s = rng(1);  x = -log(rand(200000,4));  rng(s);  f = mean((x./sum(x,2))*R.O.dif' > 0);
end
function x = central(R)
% Com as folgas centrais, a fórmula da pc7_multi tem de dar a diferença de pontos da PC7
a = R.d.m.MTOM - R.U.folga(1:2,2)';  x = R.d.w.massa*min(a)*(1/a(1) - 1/a(2)) + R.J.fixa(1);
end
function m = espuma_fonte(d, R)
% Com as medidas do tanque da fonte (1,7 m, cilindro de 1,95 m) tem de dar a massa da tabela 11
A = R.A;  A.tq.D = 1.7;  A.tq.Lc = 1.95;  d.a.e_int = 0;
m = verificar_tanque(d, A, R.U).espuma(5);
end
function e = calor_pa(R)
% Calor pela parede do gás = calor levado pelo ar (balanço de energia da pá)
b = R.T.to;  e = abs((b.T_rel - b.Tm)/b.R_gas - b.m_pa*1110*b.dTar)/b.Q;
end
function Tm = quase_sem_ar(d, R)
b = pa_furos(d.c.TIT, R.T.Tc(2), R.T.mg(2), R.T.p4(2), 1e-7, d.t);  Tm = b.Tm;
end
function Tm = no_limite(d, R)
% Última passagem do varrimento: com o ar encontrado, o metal tem de ficar em T_lim
B = R.B.Bii;  k = R.B.base20;  x = B.passagens(105+k,:);  a = struct('hg',d.t.erro_h,'hc',d.t.erro_h,'perfil',d.t.perfil);
b = pa_furos(x(1), x(5), x(10), x(11), B.zeta(k), d.t, a);  Tm = b.Tm;
end
function e = mesma(d, R)
% Uma cabina com o diâmetro exato do tanque tem de devolver o tanque da secção 8
d.l.avioes = {'teste', R.A.tq.De, 9};  Q = a1_modelo(d);
e = abs(Q.F.volume(1) - R.A.tq.V_ext) + abs(Q.F.comprimento - R.A.tq.Lc - R.A.tq.De);
end
function e = datas(d, R, k)
% Corre o modelo inteiro com os dados da data k e compara as folgas
G = R.G;  d.a.m_ref = d.a.m_ref*G.kgkW(k);  d.a.p_mot = G.p_mot(k);
d.a.c_cr = d.a.c_cr*G.consumo(k);
d.a.ig = G.ig(1,k);  d.u.ig_adv = G.ig(2,k);  d.a.e_bat = G.bat(1,k);  d.u.bat_adv = G.bat(2,k);
Q = a1_modelo(d);
e = max(abs([Q.U.folga(1,2:3) Q.U.folga(2,2:3) Q.U.folga(3,2:3) Q.A.folga(4)] - [G.saf(:,k)' G.lh2(:,k)' G.hib(:,k)' G.ele(k)]));
end
function y = fecho(d, R)
% Energia que entra = energia que sai, com entalpias (kJ/kg de ar)
s = R.X.cr;  ar = gas_ideal("SAF", 0);  gas = gas_ideal("SAF", s.f);  z = s.zar;
y = abs(ar.h(s.T2) + (1-z)*s.f*d.c.nb*d.c.PCI*1e6 - (1-z)*(1+s.f)*gas.h(s.T5) - z*ar.h(s.T3) - 1000*(s.wt - s.wc))/1000;
end
function R = muda(d, g, c, v), d.(g).(c) = v;  R = a1_modelo(d); end
function ok = critico(d, qual, v)
% Repete o cenário adverso com o valor crítico: a folga tem de dar zero
if strcmp(qual,'np'), d.u.np_adv = v;  j = 1; else, d.u.ig_adv = v;  j = 2; end
R = a1_modelo(d);  ok = abs(R.U.folga(j,3)) < 1e-6;
end
function w = pesos(d, x)
f = (1-x)/(1-d.w.co2);  d.w.massa = f*d.w.massa;  d.w.energia = f*d.w.energia;  d.w.trl = f*d.w.trl;  d.w.co2 = x;
R = a1_modelo(d);  w = R.W.peso_troca;
end
