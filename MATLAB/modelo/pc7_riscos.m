function E = pc7_riscos(R)
%PC7_RISCOS  Relevância dos riscos (folha PC7.1) e das limitações (folha PC7.2).
%   Cada risco compara o valor documentado mais desfavorável com o limiar que o projeto admite.
%   E.risco e E.lim: tabelas com os valores. Os textos estão nas folhas do Excel (dados/folhas_excel.json).
d = R.d;  t = d.t;  c = d.c;  T = R.T;  U = R.U;  K = R.K;  A = R.A;  W = R.W;  V = R.V;

%% Pá no caso adverso, com uma condição adicional
adv = struct('hg',t.erro_h, 'hc',t.erro_h, 'perfil',t.perfil, 'escala',T.to.escala);
pa  = @(q, y, e) pa_furos(c.TIT, T.Tc(2)*y, T.mg(2)/sqrt(y), T.p4(2), q.zeta, q, e);
Tm  = T.Tm_adv(3);  Tgr = T.Tm_adv(1);  Tc = T.Tc(2);
p_lim = (Tc + (t.T_lim - Tc)*(Tgr - Tc)/(Tm - Tc) - t.f_rel*c.TIT)/(t.f_rel*(c.TIT - Tc));    % o metal é linear na temperatura do gás
p_max = 0.145;                                                  % perfil máximo publicado [52]
dT    = t.f_rel*(p_max - t.perfil)*(c.TIT - Tc)*(Tm - Tc)/(Tgr - Tc);
sem   = t;  sem.t_tbc = 0;                                       % revestimento perdido
ob    = t;  ob.n_furos = t.n_furos - 2;  ob.zeta = t.zeta*ob.n_furos/t.n_furos;   % dois furos obstruídos: mesmo caudal nos restantes
nom   = struct('hg',0, 'hc',0, 'perfil',0, 'escala',T.to.escala);
tbc   = pa(sem, 1, adv);  furos = pa(ob, 1, adv);  quente = pa(t, 321.15/t.T_to, adv);
ok    = [T.rob.x(T.rob.nome == "TBC perdido", 3), pa(ob, 1, nom).Tm] <= t.T_lim;

%% Um motor inoperativo com C_L máximo de 1,6 (flap simples, limite inferior publicado [6])
m = d.m;  w = m.MTOM*m.g;  CL = 1.6/1.44;
V2 = 1.2*sqrt(2*w/(V.rho2*m.S*1.6));
ex = 2*(w/CL*(m.CD0 + m.k*CL^2 + m.dCD) + 0.024*w)*V2/m.np_v2/1000;
f16 = R.M.P_inst/1000/ex - 1;

%% Riscos: valor desfavorável, limiar, probabilidade, severidade
u = d.u;
X = [K.f_m(3)          1 + U.crit.kgkW                          % massa específica do motor
     0.19              (K.d_aer(3) + U.folga(1,3))/m.aeronave   % crescimento da massa da aeronave [81]
     p_max             p_lim                                    % perfil de temperatura do gás
     0.5               1                                        % mistura máxima de SAF aprovada
     0.34              1                                        % quota mínima de SAF em 2040
     f16               0                                        % folga de potência, um motor inoperativo
     W.co2_int(2,1)    W.co2_int(1,1)                           % CO₂e do SAF
     tbc.Tm            t.T_lim
     furos.Tm          t.T_lim
     K.f_c(3)          1 + U.crit.consumo                       % consumo específico
     u.np_adv          U.crit.np                                % eficiência da hélice
     quente.Tm         t.T_lim                                  % 48 °C
     c.OPR             16.9                                     % OPR máximo dos motores da classe [40]
     0.20              U.crit.ig];                              % índice dos tanques atuais [20]
pior = X(:,1) > X(:,2);  k = [4 5 6 11];  pior(k) = X(k,1) < X(k,2);      % nestes quatro, o desfavorável é o valor baixo
P = repmat("Baixa", 14, 1);  P(pior) = "Média";
if pior(4), P(4) = "Alta"; end, if pior(5), P(5) = "Alta"; end            % a condição já se verifica
P([8 9]) = "Média";  P(7 + find(ok)) = "Baixa";                           % acontecimentos: decide o caso central
S = ["Alta";"Alta";"Alta";"Média";"Média";"Média";"Média";"Alta";"Alta";"Alta";"Alta";"Média";"Baixa";"Média"];
E.risco = table("R-" + compose("%02d", (1:14)'), X(:,1), X(:,2), P, S, matriz(P, S), 'VariableNames', {'id','valor','limiar','prob','sev','rel'});

%% Matriz: que riscos ficam em cada par de probabilidade (linhas) e severidade (colunas)
np = ["Alta" "Média" "Baixa"];  ns = ["Baixa" "Média" "Alta"];  E.matriz = strings(3);
for i = 1:3
    for j = 1:3
        q = E.risco.id(P == np(i) & S == ns(j));  if isempty(q), q = "nenhum"; end
        E.matriz(i,j) = matriz(np(i), ns(j)) + ": " + join(q', " ");
    end
end

%% Limitações: efeito estimado, limiar admissível, sentido e âmbito (o do requisito afetado, ou "Objetivo")
fora = A.comb(1) - A.comb_seg(4);                               % combustível fora do cruzeiro
desc = sum(R.M.subida.V.*R.M.subida.t*60) + sum(R.M.descida.V.*R.M.descida.t*60);      % m percorridos em subida e descida
rad  = 5.67e-8*(T.to.T_rel^4 - T.to.Ts^4)/1000/T.q(3);          % radiação, limite superior (corpo negro)
NQ = NaN;
L = {dT                               t.T_lim - Tm         "Otimista"      "R4.1"
     NQ                               NQ                   "Indeterminado" "R4.1"
     V.folga(4) - f16                 V.folga(4)           "Indeterminado" "R2.1"
     max(abs([R.S.d_ref; R.S.classe(:,2)]))                     U.crit.consumo       "Otimista"      "Objetivo"
     U.reta.dif                       U.crit.kgkW          "Otimista"      "R3.1"
     K.r_ct7 - 1                      U.crit.kgkW          "Otimista"      "R3.1"
     K.f_c(3) - 1                     U.folga(1,3)/(fora*K.kappa(3)) "Indeterminado" "R3.1"
     rad                              t.erro_h             "Otimista"      "R4.1"
     NQ                               NQ                   "Otimista"      "Objetivo"
     NQ                               NQ                   "Indeterminado" "Objetivo"
     NQ                               NQ                   "Indeterminado" "Objetivo"
     NQ                               NQ                   "Indeterminado" "Objetivo"
     d.w.co2                          W.peso_troca         "Indeterminado" "Objetivo"
     R.L.aumento                      U.crit.consumo       "Otimista"      "Objetivo"
     sum(T.rob.x(2:3,3) - T.rob.x(1,3)) t.T_lim - T.rob.x(1,3) "Indeterminado" "R4.1"
     T.rob.x(6,3) - T.rob.x(1,3)      t.T_lim - T.rob.x(1,3) "Indeterminado" "R4.1"
     1 - K.ig(3)/K.ig(2)              1 - U.crit.ig_c/K.ig(2) "Indeterminado" "Objetivo"
     0.01                             U.crit.consumo       "Otimista"      "R3.1"
     -A.comb_seg(4)*desc/1000/m.alcance NQ                 "Conservador"   "R1.1"
     U.refin(6)                       NQ                   "Conservador"   "R1.1"
     R.X.cr.c/R.C.cr.c - 1            NQ                   "Conservador"   "Objetivo"
     NQ                               NQ                   "Conservador"   "Objetivo"};
n = size(L,1);  ef = vertcat(L{:,1});  li = vertcat(L{:,2});  se = vertcat(L{:,3});  am = vertcat(L{:,4});
r = strings(n,1);
for i = 1:n
    if se(i) == "Conservador",                  r(i) = "Reduzida";
    elseif isnan(ef(i)) && am(i) ~= "Objetivo", r(i) = "Elevada";
    elseif isnan(ef(i)),                        r(i) = "Moderada";
    elseif ef(i) >= li(i),                      r(i) = "Elevada";
    elseif ef(i) >= 0.1*li(i),                  r(i) = "Moderada";
    else,                                       r(i) = "Reduzida";
    end
end
E.lim = table("L-" + compose("%02d", (1:n)'), ef, li, se, am, r, 'VariableNames', {'id','efeito','limiar','sentido','ambito','rel'});
E.alternante = U.folga(1,3)/(U.kg_km*K.kappa(3));               % km de voo adicional com a folga adversa
end

function r = matriz(P, S)
% Relevância: duas classes altas ou alta com média -> elevada; médias, ou alta com baixa -> moderada
r = repmat("Reduzida", size(P));
r((P == "Média" & S == "Média") | (P == "Baixa" & S == "Alta") | (P == "Alta" & S == "Baixa")) = "Moderada";
r((P == "Alta" & S ~= "Baixa") | (P == "Média" & S == "Alta")) = "Elevada";
end
