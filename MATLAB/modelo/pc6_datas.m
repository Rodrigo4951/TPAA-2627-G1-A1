function G = pc6_datas(d, M, K, A, I, V)
%PC6_DATAS  A mesma data para todas as arquiteturas: tudo hoje ou tudo em 2040 (folha PC6, secções 17 e 21).
%   O projeto usa dados atuais para o que já existe e hipóteses de 2040 para o que ainda não existe.
%   Colunas: projeto · tudo hoje · tudo 2040
u = d.u;  a = d.a;  al = d.l.k_alim/a.rho_H2;
G.nomes = ["Projeto" "Tecnologia atual" "Tecnologia de 2040"];

%% Dados de cada data
G.kgkW    = [1       1            1+u.prj_m];                   % face ao PT6A-67D
G.consumo = [1       1            1+u.prj_c];                   % face ao PT6A-67D
G.ig      = [a.ig    u.ig_hoje    a.ig                          % índice do tanque: central
             K.ig(3) u.ig_hoje_a  K.ig(3)];                     %                   adverso
G.bat     = [a.e_bat u.bat_hoje   a.e_bat                       % bateria, Wh/kg: central
             K.bat(3) u.bat_hoje_a K.bat(3)];                   %                 adverso
G.p_mot   = [a.p_mot u.mot_hoje   u.mot_2040];                  % kW/kg

%% Folga de massa: linhas central e adverso
eq = A.turb + A.inst;
for i = 1:2
    j = i + 1;  ka = K.kappa(j);  lim = K.m_lim(j);  co = G.consumo*K.f_c(j);     % coluna 2 central, 3 adverso
    G.saf(i,:) = lim - eq(1)*G.kgkW - A.comb(1)*co*ka;           % só o combustível escala com a potência
    H2 = A.comb(2)*ka*co;
    G.lh2(i,:) = lim - (eq(2)*G.kgkW + I.perm*co) - H2.*(1./G.ig(i,:) + al);
    G.hib(i,:) = lim - (A.comb(3)*co*ka + eq(3)*G.kgkW + A.P_elet(3)./G.p_mot + A.elet(3) ...
                        + massa_bateria(A.E_bat(3), A.P_bat(3), G.bat(i,:), a.C_bat));
end
tq = tanque_lh2(A.comb(2)*K.kappa(3)*K.f_c(3)*G.consumo, a);  G.vol = tq.V_ext;
G.ele = M.m_proj - (massa_bateria(A.E_bat(4), A.P_bat(4), G.bat(1,:), a.C_bat) + A.P_elet(4)./G.p_mot + A.elet(4));

%% Quem cumpre no cenário adverso
okP = V.exigida(1)*K.kappa(3) <= A.P_term(1:3)';                 % potência em cruzeiro no adverso
ok = [G.saf(2,:) >= 0 & okP(1); G.lh2(2,:) >= 0 & G.vol <= d.m.V_lim & okP(2); G.hib(2,:) >= 0 & okP(3)];
nome = ["SAF" "LH₂" "híbrida"];
for k = 1:3, G.cumprem(k) = join(nome(ok(:,k)'), ", "); end
G.cumprem(ismissing(G.cumprem)) = "";

%% Pontuação em cada horizonte, com os pesos, o TRL e o CO₂e da PC7 (secção 21). Linhas: SAF, LH₂, híbrida
w = d.w;  T = [w.TRL_saf w.TRL_lh2 w.TRL_hib];  FE = [w.fe_saf w.fe_lh2 w.fe_hib];
fo = [G.saf(1,:); G.lh2(1,:); G.hib(1,:)];                      % folga central
G.m_desc = [I.m_desc A.m_desc(3)]' + fo(:,1) - fo;              % kg
G.E_in   = [I.E_in(1)*G.consumo; I.E_in(2)*G.consumo; A.E_in(3) + A.comb(3)*d.c.PCI*(G.consumo - 1)];   % MJ
G.pont   = w.massa*min(G.m_desc)./G.m_desc + w.energia*min(G.E_in)./G.E_in + w.trl*T'/max(T) + w.co2*min(FE)./FE';
q = G.pont;  q(~(ok & fo >= 0)) = -inf;  [x, k] = max(q);       % só é elegível quem cumpre no central e no adverso
nome = ["SAF" "LH₂" "Híbrida"];  G.escolha = nome(k);  G.escolha(x == -inf) = "Nenhuma";
G.TRL_min = T(2) + (G.pont(1,:) - G.pont(2,:))*max(T)/w.trl;    % TRL do LH₂ para pontuação igual à da SAF
end
