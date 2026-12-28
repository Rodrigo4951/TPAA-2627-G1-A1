function T = pc3_termica(d, M, C)
%PC3_TERMICA  Os furos retos chegam para arrefecer a pá? (folha PC3, secções 2 a 5 e 7)
%   Soluções: A sem arrefecimento · B.i furos retos · B.ii furos retos e TBC.
%   Condições: cr cruzeiro, to descolagem (a descolagem dimensiona).
t = d.t;  c = d.c;
T.nomes = ["A: sem arrefecimento" "B.i: furos retos" "B.ii: furos retos e TBC"];
sem = t;  sem.t_tbc = 0;
nom = struct('hg',0, 'hc',0, 'perfil',0);
adv = struct('hg',t.erro_h, 'hc',t.erro_h, 'perfil',t.perfil);

%% 2. Geometria e escoamento: a mesma pá nas duas condições
T.T2 = [C.cr.T2 C.to.T2];   T.Tc = [C.cr.T3 C.to.T3];           % K, [cruzeiro descolagem]
mg_to = C.m_ar/2*(1 - C.to.zar)*(1 + C.to.f);                   % kg/s por motor
mg_cr = mg_to*C.cr.p2/C.to.p2*sqrt(C.to.T2/C.cr.T2);            % caudal corrigido constante
T.mg = [mg_cr mg_to];   T.p4 = [C.cr.p4 C.to.p4];
T.to = pa_furos(c.TIT, T.Tc(2), T.mg(2), T.p4(2), t.zeta, t, nom);
voo  = nom;  voo.escala = T.to.escala;                          % em cruzeiro a pá é a mesma
T.cr = pa_furos(c.TIT, T.Tc(1), T.mg(1), T.p4(1), t.zeta, t, voo);
T.entre  = 0.8*T.to.corda/t.n_furos - t.d_furo*1000;            % mm de metal entre furos
T.frente = T.to.raio - t.d_furo*1000/2;                         % mm de parede no bordo de ataque

%% 3. Balanço de calor: [A B.i B.ii]
i1 = pa_furos(c.TIT, T.Tc(2), T.mg(2), T.p4(2), t.zeta, sem, nom);
i2 = pa_furos(c.TIT, T.Tc(2), T.mg(2), T.p4(2), t.zeta, sem, adv);
b2 = pa_furos(c.TIT, T.Tc(2), T.mg(2), T.p4(2), t.zeta, t, adv);
i3 = pa_furos(c.TIT, T.Tc(1), T.mg(1), T.p4(1), t.zeta, sem, voo);
Tr = T.to.T_rel;
T.R_tbc = [0 0 t.t_tbc/t.k_tbc];
T.q     = [0 i1.q T.to.q]/1000;                                 % kW/m²
T.dTar  = [0 i1.dTar T.to.dTar];                                % K
T.Tm    = [Tr i1.Tm T.to.Tm];                                   % K, valores centrais
T.Ts    = T.to.Ts;                                              % K, superfície do TBC
T.phi_min = (c.TIT - t.T_lim)./(c.TIT - T.Tc);                  % [cruzeiro descolagem], Anexo, secção 10
T.phi     = (c.TIT - T.Tm)/(c.TIT - T.Tc(2));                   % obtida, na descolagem
T.phi_cr  = (c.TIT - T.cr.Tm)/(c.TIT - T.Tc(1));
Tga = c.TIT + t.perfil*(c.TIT - T.Tc(2));                       % K, gás do caso adverso
T.cumpre  = veredicto(T.Tm <= t.T_lim);
T.Tm_adv  = [b2.T_rel i2.Tm b2.Tm];
T.phi_adv = [Tga - t.T_lim, Tga - T.Tm_adv(3)]/(Tga - T.Tc(2)); % [mínima obtida], caso adverso
T.cumpre_adv = veredicto(T.Tm_adv <= t.T_lim);
T.Tm_cr   = [t.f_rel*c.TIT i3.Tm T.cr.Tm];
fr = (Tr - T.Tm)/(Tr - T.Tc(2));                                % fração arrefecida, com os mesmos caudais
T.TIT_max = (T.Tc(2) + (t.T_lim - T.Tc(2))./(1 - fr))/t.f_rel;  % K, metal em T_lim, valores centrais

%% 4. Sensibilidade: a mesma pá e o mesmo gás, muda um dado de cada vez
casos = {"Base"                              NaN   {}                 [0 0 0]
         "Gás aquece mais 25 %"              t.erro_h  {}             [t.erro_h 0 0]
         "Furos arrefecem menos 25 %"        t.erro_h  {}             [0 t.erro_h 0]
         "Gás mais quente a meio da pá"      t.perfil  {}             [0 0 t.perfil]
         "Os três juntos: caso adverso"      NaN   {}                 [t.erro_h t.erro_h t.perfil]
         "Maior convecção medida na NASA E³" 8114  {}                 [8114/T.to.h_g-1 0 0]
         "Dia quente, 35 °C (K)"             308.15 {'T_to',308.15}   [0 0 0]
         "Dia quente no caso adverso (K)"    308.15 {'T_to',308.15}   [t.erro_h t.erro_h t.perfil]
         "TIT mínima do Anexo no caso adverso (K)" 1550 {'TIT',1550}  [t.erro_h t.erro_h t.perfil]
         "Menos furos"                       8     {'n_furos',8}      [0 0 0]
         "Mais furos"                        12    {'n_furos',12}     [0 0 0]
         "Furos mais pequenos (m)"           0.0008 {'d_furo',0.0008} [0 0 0]
         "Furos maiores (m)"                 0.001  {'d_furo',0.001}  [0 0 0]
         "Menos ar"                          0.03  {'zeta',0.03}      [0 0 0]
         "Mais ar"                           0.06  {'zeta',0.06}      [0 0 0]
         "TBC perdido"                       0     {'t_tbc',0}        [0 0 0]
         "TBC mais fino (m)"                 0.0001 {'t_tbc',0.0001}  [0 0 0]
         "TBC mais espesso (m)"              0.0002 {'t_tbc',0.0002}  [0 0 0]
         "Parede mais grossa (m)"            0.001 {'t_w',0.001}      [0 0 0]
         "Caso adverso e TBC perdido"        NaN   {'t_tbc',0}        [t.erro_h t.erro_h t.perfil]};
n = size(casos,1);
T.rob.nome = vertcat(casos{:,1});  T.rob.valor = vertcat(casos{:,2});  T.rob.x = zeros(n,3);
for i = 1:n
    q = t;  q.TIT = c.TIT;  a = casos{i,3};  if ~isempty(a), q.(a{1}) = a{2}; end
    e = casos{i,4};  y = q.T_to/t.T_to;                         % dia quente: ar mais quente e mesmo caudal corrigido
    b = pa_furos(q.TIT, T.Tc(2)*y, T.mg(2)/sqrt(y), T.p4(2), q.zeta, q, struct('hg',e(1),'hc',e(2),'perfil',e(3),'escala',T.to.escala));
    T.rob.x(i,:) = [b.h_g b.h_c b.Tm];
end
T.rob.cumpre = veredicto(T.rob.x(:,3) <= t.T_lim);

%% 7. Materiais: que margem dá cada liga?
G.nomes = ["Inconel 738" "CMSX-10" "SiC/SiC"];
G.T = [t.T_738 t.T_cmsx t.T_sic];
G.sem_ar     = veredicto(T.Tm(1) <= G.T);
G.margem     = G.T - T.Tm(3);                                   % K, valores centrais
G.margem_adv = G.T - T.Tm_adv(3);                               % K, caso adverso
% Larson-Miller com a mesma tensão: T·(20 + log t) constante, 1000 h no limite da liga
G.vida  = 10.^(G.T/t.T_lim*(20 + log10(1000)) - 20)/1000;       % múltiplos da vida no limite
G.resta = 10.^(t.T_lim/(t.T_lim+50)*(20 + log10(1000*G.vida)) - 20)./(1000*G.vida);
T.mat = G;
end
