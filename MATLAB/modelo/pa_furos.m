function b = pa_furos(TIT, Tc, mg, p4, z, t, a)
%PA_FUROS  Temperatura do metal de uma pá pequena com furos retos (folha PC3, secções 2 e 3).
%   TIT e Tc em K, mg gás por motor (kg/s), p4 pressão à entrada da turbina (Pa),
%   z ar de arrefecimento (fração do gás), t dados térmicos (d.t).
%   a (opcional): erros do caso adverso (hg, hc, perfil) e escala da pá, se já estiver escolhida.
if nargin < 7, a = struct('hg',0, 'hc',0, 'perfil',0); end

%% Geometria: turbina arrefecida da NASA (TP-1018), ajustada ao nosso caudal corrigido
b.escala = sqrt(mg.*sqrt(TIT)./(p4/1e5)/(0.952*sqrt(1478)/9.12));
if isfield(a,'escala'), b.escala = a.escala; end                % a mesma pá noutra condição de voo
b.altura = 10.51*b.escala;                                      % mm
b.corda  = 21.02*b.escala;                                      % mm
b.raio   = 0.81*b.escala;                                       % mm, bordo de ataque
area     = 2*pi*0.05857*0.01051*b.escala.^2;                    % m², coroa das pás móveis
Ag       = 2.52*b.corda.*b.altura/1e6;                          % m², superfície exterior de uma pá
Ac       = t.n_furos*pi*t.d_furo.*b.altura/1000;                % m², paredes dos furos

%% Lado do gás: placa plana turbulenta (Incropera, eq. 7.38), com o caudal que passa entre as pás
b.G   = mg./area*(1/cosd(48.2) + 1/cosd(61.9))/2;               % kg/(m²·s), média entrada/saída
b.Re  = b.G.*b.corda/1000/4.96e-5;                              % ar a 1300 K
b.h_g = 0.037*b.Re.^0.8*0.719^(1/3)*0.082./(b.corda/1000).*(1 + a.hg);

%% Lado do ar: tubo curto (Incropera, eqs. 8.60 e 8.63; C e m para entrada de aresta viva, problema 8.78)
b.m_pa = z.*mg/30;                                              % kg/s por pá (30 pás)
b.Red  = b.m_pa./(t.n_furos*pi*t.d_furo.^2/4).*t.d_furo/3.843e-5;   % ar a 850 K
rd     = max(b.Red, 1);                                         % sem ar o Reynolds é zero e a potência negativa não existe
b.ent  = 1 + 24*rd.^-0.23./(b.altura./(t.d_furo*1000)).^(0.815 - 2.08e-6*rd);   % efeito da entrada: Nu médio / Nu desenvolvido
b.h_c  = 0.023*b.Red.^0.8*0.716^0.4.*b.ent ...
         *0.0596./t.d_furo.*t.nervuras.*(1 - a.hc);

%% Balanço: resistências em série, da pá para o ar
b.T_rel = t.f_rel*(TIT + a.perfil*(TIT - Tc));                  % K, temperatura que a pá em rotação sente
U       = 1./(1./b.h_g + t.t_tbc/t.k_tbc);                      % gás + TBC
b.R_ar  = 1./(b.h_c.*Ac) + 1./(2*b.m_pa*1110);                  % convecção + aquecimento do ar
b.R_gas = 1./(U.*Ag);   b.R_par = t.t_w/t.k_cmsx./Ag;
b.Q     = (b.T_rel - Tc)./(b.R_gas + b.R_par + b.R_ar);         % W por pá
b.Tm    = b.T_rel - b.Q.*b.R_gas;                               % K, metal por fora
b.q     = b.Q./Ag;                                              % W/m²
b.Ts    = b.T_rel - b.q./b.h_g;                                 % K, superfície do TBC
b.dTar  = b.Q./(b.m_pa*1110);                                   % K
b.areas = Ac./Ag;
b.Ag    = Ag;

% Ar que falta ou sobra para o metal ficar em T_lim (usado no varrimento)
Qlim    = (b.T_rel - t.T_lim)./b.R_gas;
sobra   = (t.T_lim - Tc)./Qlim - b.R_par;                       % resistência que o ar pode ter
b.z_novo = min(0.20, z.*b.R_ar./sobra);                         % limite de 20 %: acima disso não é um motor real
b.z_novo(sobra <= 0) = 0.20;
end
