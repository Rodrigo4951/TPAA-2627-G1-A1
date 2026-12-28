function Q = pc3_circuito(d, T)
%PC3_CIRCUITO  Resistências térmicas, revestimento e eficácia em função do ar (folha PC3, secções 11 a 13).
%   Mesmo modelo de pa_furos, apresentado camada a camada. Aula S7, diapositivos 8 a 11 e 14.
t = d.t;  c = d.c;  b = T.to;  Tg = b.T_rel;  Tc = T.Tc(2);

%% 11. Circuito: R (10⁻⁴ m²K/W), parte do total, queda (K) e temperatura no fim (K)
Q.nomes = ["Gás quente: convecção exterior" "Revestimento cerâmico (TBC)" "Parede de metal" "Furos: convecção interior" "Aquecimento do ar ao longo do furo"];
r = 1e4*[1/b.h_g; t.t_tbc/t.k_tbc; t.t_w/t.k_cmsx; 1/(b.h_c*b.areas); b.Ag/(2*b.m_pa*1110)];
parte = r/sum(r);  queda = parte*(Tg - Tc);
Q.R = [r parte queda Tg - cumsum(queda); sum(r) 1 Tg-Tc Tc];
aula = 1400 - (1400-650)*(1/800)/(1/800 + 0.002/22 + 1/1200);            % HAYNES 230, aula S7
Bi   = t.t_w/t.k_cmsx/(1/b.h_g + t.t_tbc/t.k_tbc);
Q.verif = [aula 968.8; Q.R(2,4) T.Tm(3); Bi 0.1];  Q.verif(:,3) = Q.verif(:,1) - Q.verif(:,2);

%% 12. Revestimento: resistência e fração de ar de cada alternativa
Q.lig = [0.1 10.2];                                                       % mm e W/(m·K), NiCoCrAlY
Q.alt_nome = ["Adotado: YSZ por plasma, 0,15 mm" "Com a camada de ligação no cálculo" "Espessura do TFE731: 0,125 mm" "YSZ por EB-PVD, ou plasma envelhecido (1,54 W/mK)" "Idem, com 5 % de ar de arrefecimento"];
Rt = [t.t_tbc/t.k_tbc, t.t_tbc/t.k_tbc + Q.lig(1)/1000/Q.lig(2), 0.000125/t.k_tbc, t.t_tbc/1.54, t.t_tbc/1.54];
z  = [t.zeta t.zeta t.zeta t.zeta 0.05];
for i = 1:5, Q.alt(i,:) = metal(Rt(i), z(i)); end
Q.alt_folga = t.T_lim - Q.alt(:,2);  Q.alt_cumpre = veredicto(Q.alt(:,2) <= t.T_lim);

%% 13. Eficácia em função do ar
Q.z = [0.025 0.03 0.035 0.04 t.zeta 0.05 0.06]';  Tga = c.TIT + t.perfil*(c.TIT - Tc);
for i = 1:7
    x = metal(t.t_tbc/t.k_tbc, Q.z(i));
    Q.phi(i,:) = [(c.TIT - x(1))/(c.TIT - Tc), (Tga - x(2))/(Tga - Tc), x(2)];
end
Q.phi_cumpre = veredicto(Q.phi(:,3) <= t.T_lim);

    function x = metal(R, zeta)                                           % K, [central adverso]
        q = t;  q.t_tbc = R*q.k_tbc;
        n = struct('hg',0, 'hc',0, 'perfil',0, 'escala',b.escala);  a = struct('hg',t.erro_h, 'hc',t.erro_h, 'perfil',t.perfil, 'escala',b.escala);
        x = [pa_furos(c.TIT, Tc, T.mg(2), T.p4(2), zeta, q, n).Tm, pa_furos(c.TIT, Tc, T.mg(2), T.p4(2), zeta, q, a).Tm];
    end
end
