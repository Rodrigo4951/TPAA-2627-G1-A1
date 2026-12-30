function U = pc6_incerteza(d, M, K, A, C, S, Q, I, V)
%PC6_INCERTEZA  Se as hipóteses estiverem erradas, a decisão muda? (folha PC6)
m = d.m;  a = d.a;  c = d.c;  l = d.l;
base = m.aeronave + m.carga + M.m_margem;                       % kg, tudo menos propulsão e energia
al   = l.k_alim/a.rho_H2;                                       % kg de alimentação por kg de H₂
eq   = [A.turb(1)+A.inst(1), A.turb(2)+A.inst(2)];              % kg, turbina + instalação

%% 2. Cenários conjuntos: linhas SAF, LH₂, híbrida · colunas favorável, central, adverso
U.m_H2  = A.comb(2)*K.kappa.*K.f_c;
bat     = massa_bateria(A.E_bat(3), A.P_bat(3), K.bat, a.C_bat);
% O motor não muda com o cenário: a potência instalada é fixada pelo MTOM (PC1) e chega também no adverso. Só o combustível escala.
U.massa = [eq(1) + A.comb(1)*K.f_c.*K.kappa
           eq(2) + I.perm*K.f_c + U.m_H2./K.ig + al*U.m_H2
           A.total(3) - A.bat(3) - A.comb(3) + bat + A.comb(3)*K.f_c.*K.kappa];
U.folga  = K.m_lim - U.massa;
U.m_desc = base + K.d_aer + U.massa;                             % com a margem de projeto: compara-se com o MTOM
U.m_real = U.m_desc - M.m_margem;                               % valor absoluto à descolagem: compara-se com U.m_lim
U.m_lim  = m.MTOM - M.m_margem;                                 % kg, limite do avião completo, definido com a margem
U.tq     = tanque_lh2(U.m_H2, a);
U.volume = [A.volume(1)*K.kappa.*K.f_c; U.tq.V_ext; A.volume(3) + A.comb(3)/c.rho*(K.f_c.*K.kappa - 1)];
U.E_in   = A.E_in(1:2)'*(K.kappa.*K.f_c);
% 24. Potência instalada nos cenários: a instalada é fixa; a exigida muda com a polar e com a hélice (kW, potência de descolagem equivalente)
U.pot.exigida   = V.exigida(1)*K.kappa;
U.pot.instalada = [A.P_term(1:2)'; A.P_term(3)]*[1 1 1];         % híbrida: só as turbinas, a bateria cobre a descolagem e a subida
okP = U.pot.exigida <= U.pot.instalada;
W0  = m.MTOM*m.g;  cl = m.CLmax/1.44;
oei = @(T) m.MTOM*(M.P_inst./(2*(W0/cl*(K.CD0 + K.k*cl^2 + m.dCD) + 0.024*W0)*1.2*sqrt(2*W0/(101325/(287.05*T)*m.S*m.CLmax))/m.np_v2)).^(2/3);
U.pot.peso = [oei(308.15); oei(288.15); U.m_real(1:2,:)];   % kg: até onde a potência chega com um motor parado (35 e 15 °C); peso da SAF e do LH₂ sem a margem
U.cumpre = veredicto(U.m_desc <= m.MTOM & U.volume <= m.V_lim & okP);

%% 3. Valores críticos: o primeiro limite a ser atingido, de massa ou de potência em cruzeiro
ka = K.kappa(3);  Hc = U.m_H2;  fc3 = K.f_c(3);  eqH = eq(2) + I.perm*fc3;
rP = V.exigida(1)*1000/M.P_inst;                                % potência exigida / instalada, no central
U.crit.np_massa = K.np(3)*ka*A.comb(1)*fc3/(K.m_lim(3) - eq(1));
U.crit.np    = max(U.crit.np_massa, K.np(3)*ka*rP);
U.crit.ig    = Hc(3)/(K.m_lim(3) - eqH - al*Hc(3));
U.crit.folga_ig20 = K.m_lim(3) - (U.massa(2,3) - Hc(3)/K.ig(3) + Hc(3)/0.2);
U.crit.ig_c  = Hc(2)/(K.m_lim(2) - (eq(2)+I.perm) - al*Hc(2));
U.crit.consumo = U.folga(1,3)/(A.comb(1)*ka) + fc3 - 1;         % acréscimo total, com o que o cenário já inclui
U.crit.kgkW    = U.folga(1,3)/eq(1);

%% 4 e 5. Uma entrada de cada vez: [pior, melhor] face ao central
fCD  = @(CD0, k) (CD0 + k*M.CL^2)/M.CD - 1;                     % variação relativa da potência
Pfat = 2.4*M.P_cr/M.P_inst;                                     % fator 2,4 do Anexo
Pmin = max(V.exigida(1:4))*1000/M.P_inst;                       % o mínimo que ainda cumpre a PC1
mc   = U.massa(1:2,2);                                          % massa central, SAF e LH₂
me   = [A.comb(1); Hc(2)/K.ig(2) + al*Hc(2)];                   % parte que escala com a potência: combustível, H₂ com tanque e alimentação
H2t  = Hc(2)/K.ig(2) + al*Hc(2) + I.perm;                       % kg que escalam com o consumo de H₂
comum = @(j) [-K.d_aer([3 1]); [-(Pfat-1) (1-Pmin)]*eq(j); -fCD(K.CD0([3 1]), K.k(2))*me(j)
              -(K.f_m([3 1])-1)*eq(j); -(K.np(2)./K.np([3 1])-1)*me(j)];
k2 = @(j) -fCD(K.CD0(2), K.k([3 1]))*me(j);
U.oat_saf = [comum(1); -(K.f_c([3 1])-1)*A.comb(1); -A.comb(1)*(c.PCI/41-1), A.comb(1)*(1-c.PCI/44); k2(1)];
U.oat_saf_nome = ["Massa da aeronave ±5 %" "Potência instalada" "C_D0 ±10 %" "kg/kW da turbina" ...
                  "η da hélice" "Consumo específico" "PCI da SAF" "k 0,042 a 0,061"];
U.oat_lh2 = [Hc(2)/K.ig(2) - Hc(2)./K.ig([3 1]); comum(2); -(K.f_c([3 1])-1)*H2t; k2(2)];
U.oat_lh2_nome = ["Índice do tanque" U.oat_saf_nome(1:6) "k 0,042 a 0,061"];

%% 7. Volume de armazenamento
U.vol.saf_rho = A.comb(1)./[730 770];
U.vol.saf_pci = A.volume(1)*c.PCI./[41 44];
vol  = @(isol) tanque_lh2(Hc(2), a, isol).V_ext;
U.vol.lh2_isol = [vol(50) vol(200)];                            % gama publicada pela DLR (2024)

%% 8. Combustível do ciclo: [pior, melhor] face à base (kg)
mf = @(nome) S.X(S.nome == nome, 23);  b0 = mf("Base");
par = {"ηpr 0,78" "ηpr 0,90"; "ηpc 0,82" "ηpc 0,92"; "ηpt 0,87" "ηpt 0,94"; "PCI 41" "PCI 44"
       "TIT −100 K" "TIT +100 K"; "OPR 15" "OPR 45"; "ΔP 2 %" "ΔP 6 %"; "ηpt −1 ponto" "ηpt −1 ponto"
       "ηn 0,96" "ηn 0,995"};
for i = 1:size(par,1)
    x = [mf(par{i,1}) mf(par{i,2}) b0];
    U.oat_ciclo(i,:) = [max(x) min(x)] - b0;
end
U.oat_ciclo_nome = ["η da hélice" "η do compressor" "η da turbina" "PCI" "TIT" "OPR" ...
                    "Perda no combustor" "η da turbina −1 ponto" "η da tubeira"];

%% 9. Efeito de baixar 1 % (parâmetros sem intervalo no Anexo)
tq99 = tanque_lh2(Hc(2), a, a.isol, 0.99*a.rho_H2);
U.menos1 = [mf("ηmt −1 %") - b0; mf("ηb −1 %") - b0; H2t*(1/0.99-1); tq99.V_ext - U.tq.V_ext(2)];
U.menos1_rel = U.menos1./[b0; b0; mc(2); U.tq.V_ext(2)];

%% 10. Reta ajustada aos cinco motores certificados: massa = a0 + b·potência (mínimos quadrados)
mt = d.u.motores;
g.P = [a.P_ref mt{:,3}];  g.m = [a.m_ref mt{:,2}];
g.nomes = ["PT6A-67D" "PT6A-67F" "CT7-5A2" "CT7-9B" "GE H85"];
g.coef = polyfit(g.P, g.m, 1);                                  % [b a0]
g.R2   = 1 - sum((g.m - polyval(g.coef, g.P)).^2)/sum((g.m - mean(g.m)).^2);
g.P_nosso = M.P_inst/2000;  g.m_nosso = A.turb(1)/2;            % por motor
g.m_reta  = polyval(g.coef, g.P_nosso);
g.dif     = g.m_reta/g.m_nosso - 1;
U.reta = g;

%% 11. A mesma decisão com motores reais: [kg/kW, consumo] face à base
fm = [1; K.r_ct7; 1;       1+d.u.prj_m];
fc = [1; K.c_ct7; K.c_ins; 1+d.u.prj_c];
i2 = [2 3];                                                     % central, adverso
U.real.nome = ["Base: PT6A-67D" "CT7-5A2" "PT6A-67D com instalação" "PT6A-67D com projeção 2035+"];
U.real.saf = K.m_lim(i2) - eq(1)*fm - A.comb(1)*fc*K.kappa(i2);
U.real.lh2 = K.m_lim(i2) - (eq(2)*fm + I.perm*fc) - fc*(A.comb(2)*K.kappa(i2).*(1./K.ig(i2) + al));
tqr = tanque_lh2(A.comb(2)*ka*fc, a);
U.real.vol_lh2 = tqr.V_ext;
U.real.ok_saf  = veredicto(U.real.saf(:,2) >= 0);
U.real.ok_lh2  = veredicto(U.real.lh2(:,2) >= 0 & tqr.V_ext <= m.V_lim);
U.real.fatores = [fm fc];

%% 12. Varrimentos da SAF em cinco pontos: valor, folga central, folga adversa, variação
folgaS = @(CD0, k, np, f, j) K.m_lim(j) - eq(1)*f - A.comb(1)*K.f_c(j)*(CD0 + k*M.CL^2)/M.CD*m.np/np;
xs = {[K.CD0(1) mean(K.CD0(1:2)) K.CD0(2) mean(K.CD0(2:3)) K.CD0(3)]
      [K.np(3) mean(K.np(2:3)) K.np(2) mean(K.np(1:2)) K.np(1)]
      [K.f_m(1) K.f_m(2) K.f_m(2)+(K.f_m(3)-1)/3 K.f_m(2)+2*(K.f_m(3)-1)/3 K.f_m(3)]};
for i = 1:5
    x = xs{1}(i);  U.varr{1}(i,:) = [x folgaS(x,K.k(2),K.np(2),1,2) folgaS(x,K.k(3),K.np(3),1,3) x/K.CD0(2)-1];
    x = xs{2}(i);  U.varr{2}(i,:) = [x folgaS(K.CD0(2),K.k(2),x,1,2) folgaS(K.CD0(3),K.k(3),x,1,3) x/K.np(2)-1];
    x = xs{3}(i);  U.varr{3}(i,:) = [x folgaS(K.CD0(2),K.k(2),K.np(2),x,2) folgaS(K.CD0(3),K.k(3),K.np(3),x,3) x-1];
end
lim = K.m_lim(i2) - eq(1);  tot = A.comb(1)*K.f_c(i2);           % limite para o combustível
fmax = min(lim./tot, 1/rP);                                     % maior fator de potência que a massa e a potência admitem
U.varr_crit = [M.CD*fmax.*K.np(i2)/m.np - K.k(i2)*M.CL^2                  % C_D0 máximo
               (K.CD0(i2) + K.k(i2)*M.CL^2)/M.CD*m.np./fmax               % ηpr mínimo
               (K.m_lim(i2) - tot.*K.kappa(i2))/eq(1)];                               % kg/kW máximo

%% 13. Combustível por km, sem reserva (0,82 no Beechcraft 1900D, que tem um MTOM de 7815 kg)
dist = @(s) sum(sqrt(s.V.^2 - s.razao^2).*s.t*60)/1000;         % km no solo
U.kg_km = sum(A.comb_seg(1:5))/(m.alcance + dist(M.subida) + dist(M.descida));

%% 14. Fatorial 2^7: todas as combinações dos extremos (−1 favorável, +1 adverso)
X = 2*(dec2bin(0:127) - '0') - 1;                               % aeronave, CD0, k, ηpr, kg/kW, consumo, tanque
j = (X + 3)/2;  j(j == 2) = 3;                                  % coluna 1 (favorável) ou 3 (adverso)
F.X = X;
F.kappa = (K.CD0(j(:,2))' + K.k(j(:,3))'*M.CL^2)/M.CD*m.np./K.np(j(:,4))';
Fm = K.f_m(j(:,5))';  Fc = K.f_c(j(:,6))';  lim = K.m_lim(j(:,1))';
F.saf = lim - eq(1)*Fm - A.comb(1)*Fc.*F.kappa;
F.lh2 = lim - (eq(2)*Fm + I.perm*Fc) - A.comb(2)*Fc.*F.kappa.*(1./K.ig(j(:,7))' + al);
t1 = tanque_lh2(A.comb(2)*Fc.*F.kappa, a);      F.V = t1.V_ext;
t2 = tanque_lh2(A.comb(2)*Fc.*F.kappa, a, 250);  F.V250 = t2.V_ext;   % se o isolamento fosse o da fonte
% Regressão linear múltipla: folga = média + Σ coeficiente·x (mínimos quadrados)
Y = [F.saf F.lh2];
F.b    = [ones(128,1) X]\Y;                                     % 1.ª linha: média
F.prev = [ones(128,1) X]*F.b;
SQ     = sum((Y - mean(Y)).^2);
F.R2   = 1 - sum((Y - F.prev).^2)./SQ;
F.efeito = 2*F.b(2:8,:);                                        % kg, do favorável ao adverso
F.peso   = 128*F.b(2:8,:).^2./SQ;                               % parte da variação devida a cada entrada
F.pior   = min(Y);
ok2 = F.lh2 >= 0 & F.V <= m.V_lim;
F.falham = [sum(F.saf < 0)/2, sum(~ok2)];
F.so_uma = [sum(F.saf >= 0 & ~ok2), sum(F.saf < 0 & ok2)];
F.falham_V250 = sum(F.V250 > m.V_lim);  F.falham_V = sum(F.V > m.V_lim);  F.falham_m = sum(F.lh2 < 0);
F.nomes = ["Massa da aeronave" "C_D0" "k" "η da hélice" "kg/kW do motor" "Consumo específico" "Índice do tanque"];
U.fat = F;

%% 16. Refinamentos do modelo: efeito de cada um
P = M.P/1000;
U.refin = [(1 - Pfat)*eq(1)
           (P(3) - 1.6*P(4))*m.t_sub/60*A.psfc(3)
           (M.fator(5) - 0.3)*P(4)*m.t_des/60*A.psfc(5)
           C.cr.c/S.X(S.nome=="Análise fria",22) - 1
           S.X(S.nome=="OPR 20, ηpc do tamanho",22)/S.X(S.nome=="OPR 20",22) - 1
           A.comb_seg(4)*((m.CD0 + m.k*(M.CL*(I.m_desc(1) - sum(A.comb_seg(1:3)) - A.comb_seg(4)/2)/M.m_cr)^2)/M.CD - 1)
           A.comb_seg(3)*(m.np/0.73 - 1) + A.comb_seg(4)*(m.np/0.86 - 1)
           Q.custo_andar(2)];
end
