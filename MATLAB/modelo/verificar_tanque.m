function Z = verificar_tanque(d, A, U)
%VERIFICAR_TANQUE  O tanque de LH₂ aguenta a pressão? Quanto H₂ evapora? (folha PC2, secção 10)
%   Compara com um tanque de alumínio estudado em detalhe: Tzoumakis et al. (2024),
%   doi.org/10.3390/aerospace11020161 (465 kg de H₂, espuma de poliuretano).
%   É uma verificação de ordem de grandeza: não substitui um estudo estrutural.
l = d.l;  a = d.a;  D = A.tq.D;  Lc = A.tq.Lc;

%% Pressão: parede fina, t = p·r/σ. O isolamento não conta: a espuma não suporta carga
Z.t_min  = l.p_serv*0.1*l.f_prova*D/2/l.sig_adm*1000;           % mm (bar·0,1 = MPa)
Z.margem = a.e_int/Z.t_min;                                     % parede usada / parede mínima
Z.cumpre = veredicto(Z.margem >= 1);

%% Massa: o tanque da fonte reduzido ao nosso tamanho, pela área da parede
Z.area   = D*(D + Lc)/(1.7*(1.7 + 1.95));                       % a fonte tem 1,7 m de diâmetro e 1,95 m de cilindro
Z.indice = A.comb(2)/(A.comb(2) + l.m_fonte*Z.area);            % comparar com d.a.ig

%% Calor: Q = condução·(fator de forma) + apoios, ajustado aos seis casos da fonte (tabela 11)
%         isolamento (mm)  calor (W)  comprimento total (m), com 2,2 m de diâmetro exterior
fonte = [ 50  1614.7   2.825;  100  864.82  3.10;  150  612.33  3.40
         200   490.19  3.75;   250  419.61  4.15;  300  379.17  4.65];
Z.isol  = fonte(:,1);   e = fonte(:,1)/1000;
Z.fonte = fonte;
Z.S_fonte = fator_forma(2.2 - 2*e, fonte(:,3) - 2.2, e);        % m
Z.reta  = polyfit(Z.S_fonte, fonte(:,2), 1);                    % [W/m, W]
Z.erro  = max(abs(polyval(Z.reta, Z.S_fonte)./fonte(:,2) - 1));
Z.calor = Z.reta(1)*fator_forma(D, Lc, e) + Z.reta(2)*Z.area;   % W, no nosso tanque

%% H₂ evaporado: em voo o motor gasta-o, no chão perde-se
Z.evapora = Z.calor*3.6/l.h_vap;                                % kg/h
Z.noite   = 10*Z.evapora;                                       % kg em 10 h
Z.gasto_min = A.comb_seg(1)/(d.m.t_taxi/60)*d.c.PCI/a.PCI_H2*a.f_H2;   % kg/h de H₂ em táxi

%% Volume com cada isolamento
vol = @(D, Lc) pi*(D + 2*(a.e_int/1000 + e + a.e_ext/1000)).^2/4*Lc + pi*(D + 2*(a.e_int/1000 + e + a.e_ext/1000)).^3/6;
Z.volume     = vol(D, Lc);                                      % m³, central
Z.volume_adv = vol(U.tq.D(3), a.LD*U.tq.D(3));                  % m³, adverso

%% Que isolamento usar? Espuma transportada + H₂ perdido no chão (PC2, secção 12)
esf = @(x) pi/4*Lc*x.^2 + pi/6*x.^3;                            % m³, cilindro com duas meias esferas
Di  = D + 2*a.e_int/1000;
Z.espuma  = l.rho_esp*(esf(Di + 2*e) - esf(Di));                % kg
Z.perdido = l.t_chao*Z.evapora;                                 % kg
Z.soma    = Z.espuma + Z.perdido;                               % kg
Z.De      = Di + 2*e + 2*a.e_ext/1000;                          % m, diâmetro externo
Z.cabe    = sum(min([l.avioes{:,2}; l.avioes{:,3}]) >= Z.De, 2);  % em quantos aviões representativos
[~, i]    = min(Z.soma);  Z.melhor = Z.isol(i);                 % mm
end

function S = fator_forma(D, L, e)
% Condução através do isolamento (m): cilindro mais esfera (Incropera [53], tabela 3.3)
r1 = D/2;  r2 = r1 + e;  S = 2*pi*L./log(r2./r1) + 4*pi./(1./r1 - 1./r2);
end
