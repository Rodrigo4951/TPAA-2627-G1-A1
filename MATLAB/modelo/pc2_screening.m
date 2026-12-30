function A = pc2_screening(d, M, K)
%PC2_SCREENING  Quais das quatro arquiteturas cabem em massa e volume? (folha PC2)
%   Os vetores têm a ordem [SAF, LH₂, híbrida, elétrica].
m = d.m;  a = d.a;  c = d.c;
A.nomes = ["SAF" "LH₂" "Híbrida" "Elétrica"];
P  = M.P/1000;  t = M.t/3600;  Pinst = M.P_inst/1000;                       % kW, h
n_el = a.n_mot*a.n_inv;

%% 2. Combustível por segmento: consumo real do PT6A-67D, com a proporção entre fases do PW123
A.psfc     = a.c_cr*[a.c_taxi a.c_to a.c_sub a.c_pw a.c_des a.c_pw]/a.c_pw; % kg/kWh
A.comb_seg = P.*t.*A.psfc;                                                  % kg
P_ass      = a.assist*M.P(2)/1000;                                          % kW elétricos da híbrida
A.P_el_h   = [0 P_ass P_ass 0 0 0];
A.P_tb_h   = P - A.P_el_h;
A.comb_h   = A.P_tb_h.*t.*A.psfc;

%% 14. Reserva e descida: consumo com o motor a baixa potência (não entra no balanço de massa)
i  = [6 5];  pw = [100 86; 1775 507];                                       % PW123: táxi e descolagem, kW e kg/h (Lammen et al. [4], tabela 4)
f  = P(i)/Pinst;  Pq = f*pw(2,1);
q  = pw(1,2) + diff(pw(:,2))/diff(pw(:,1))*(Pq - pw(1,1));                  % caudal interpolado, kg/h
kq = q./Pq*1000/a.c_pw;                                                     % consumo face ao cruzeiro
mq = P(i).*t(i)*a.c_cr.*kq;                                                 % kg
A.baixa = [f; Pq; q; kq; mq; A.comb_seg(i); mq - A.comb_seg(i)]';

%% 3. Massa, volume e energia
A.P_term = [Pinst Pinst max(A.P_tb_h) 0];                                   % kW
A.P_elet = [0 0 P_ass Pinst];
A.P_bat  = A.P_elet/n_el;
E_el_h   = sum(A.P_el_h.*t);                                                % kWh no veio
A.E_bat  = [0 0 E_el_h/(n_el*a.f_util) M.E_tot/3.6/(n_el*a.f_util)];        % kWh nominais
comb     = sum(A.comb_seg);
A.comb   = [comb comb*a.f_H2*c.PCI/a.PCI_H2 sum(A.comb_h) 0];               % kg (LH₂: energia da SAF × f_H2)
A.turb   = A.P_term*a.m_ref/a.P_ref;                                        % kg
A.inst   = A.turb*(a.f_inst - 1);                                           % kg
A.tanque = [0 A.comb(2)*(1/a.ig - 1) 0 0];                                  % kg
A.bat    = massa_bateria(A.E_bat, A.P_bat, a.e_bat, a.C_bat);               % kg
A.mot    = A.P_elet/a.p_mot;                                                % kg
A.elet   = A.P_bat/a.p_inv;                                                 % kg
A.parcelas = [A.comb; A.turb; A.inst; A.tanque; A.bat; A.mot; A.elet];
A.total  = sum(A.parcelas, 1);                                              % kg
A.folga  = M.m_proj - A.total;                                              % kg
A.m_desc = m.aeronave + m.carga + M.m_margem + A.total;                     % kg
A.tq     = tanque_lh2(A.comb(2), a);
A.f_V    = A.tq.V_ext/A.tq.V_liq;
A.volume = [A.comb(1)/c.rho, A.tq.V_ext, ...
            A.comb(3)/c.rho + A.bat(3)*a.e_bat/(a.ev_bat*1000), A.bat(4)*a.e_bat/(a.ev_bat*1000)];
A.E_in   = [A.comb(1)*c.PCI, A.comb(2)*a.PCI_H2, ...
            A.comb(3)*c.PCI + E_el_h/n_el*3.6, M.E_tot/n_el];               % MJ

%% 4. Restrições rígidas
A.ok_massa  = veredicto(A.folga >= 0);
A.ok_volume = veredicto(A.volume <= m.V_lim);
A.passa     = repmat("Excluída", 1, 4);
A.passa(A.folga >= 0 & A.volume <= m.V_lim) = "Passa";

%% 5. Condições de reabertura (energia mínima do pack, Wh/kg)
lim = @(i) M.m_proj - (A.total(i) - A.bat(i));
A.pack_min_h = max(A.E_bat(3)*1000/lim(3), A.P_bat(3)*1000/(a.C_bat*lim(3)));
A.pack_min_e = max(A.E_bat(4)*1000/lim(4), A.P_bat(4)*1000/(a.C_bat*lim(4)));
dif = A.total(3) - A.total(1);
if A.bat(3) > dif, A.pack_saf = a.e_bat*A.bat(3)/(A.bat(3) - dif); else, A.pack_saf = NaN; end

%% 7. Sensibilidade inicial: [valor baixo, valor alto] -> massa total e volume máximo
f_m = K.f_m([1 3]);  f_c = K.f_c([1 3]);  T = A.total;
c2  = t(2)*A.psfc(2) + t(3)*A.psfc(3);                                      % kg/kW poupados pela assistência
as  = [0.05 0.15];
m_as = comb - as*Pinst*c2 + (1-as)*Pinst*a.m_ref/a.P_ref*a.f_inst + as/a.assist*(A.bat(3)+A.mot(3)+A.elet(3));
S.nome = ["SAF: PSFC"; "SAF: kg/kW da turbina"; "SAF: massa da aeronave"
          "LH₂: índice do tanque"; "LH₂: PSFC"; "LH₂: kg/kW da turbina"
          "Híbrida: bateria"; "Híbrida: assistência"; "Híbrida: kg/kW da turbina"; "Híbrida: motor e eletrónica"];
S.x = [f_c; f_m; 0.95 1.05; 0.25 0.45; f_c; f_m; 300 600; as; f_m; NaN NaN];
S.massa = [T(1) + (f_c-1)*A.comb(1)
           T(1) + (f_m-1)*(A.turb(1)+A.inst(1))
           T(1) T(1)
           T(2) - A.tanque(2) + A.comb(2)*(1./[0.25 0.45] - 1)
           T(2) + (f_c-1)*(A.comb(2)+A.tanque(2))
           T(2) + (f_m-1)*(A.turb(2)+A.inst(2))
           T(3) - A.bat(3) + massa_bateria(A.E_bat(3), A.P_bat(3), [300 600], a.C_bat)
           m_as
           T(3) + (f_m-1)*(A.turb(3)+A.inst(3))
           T(3) + A.P_elet(3)*(1./[5 12] - 1/a.p_mot) + A.P_bat(3)*(1./[10 25] - 1/a.p_inv)];
S.folga = M.m_proj - S.massa;
S.folga(3,:) = S.folga(3,:) - (S.x(3,:)-1)*m.aeronave;                      % muda o limite, não a massa
tq = tanque_lh2(A.comb(2)*f_c(2), a);
S.volume = [A.volume(1)*f_c(2); A.volume([1 1 2])'; tq.V_ext; A.volume([2 3])'
            (comb - as(2)*Pinst*c2)/c.rho + as(2)/a.assist*A.bat(3)*a.e_bat/(a.ev_bat*1000); A.volume([3 3])'];
A.sens = S;

%% 9. Calor das cadeias elétricas e LH₂ com pilha: [híbrida, elétrica, pilha do Anexo, melhor pilha]
F.P    = [A.P_bat(3:4) [1 1]*Pinst/n_el];                                   % kW elétricos
F.p    = [a.p_pil a.p_pil2];  F.n = [a.n_pil a.n_pil2];
F.calor = [F.P(1:2) - A.P_elet(3:4), F.P(3:4) - Pinst + F.P(3:4).*(1./F.n - 1)];   % kW
F.arref = [F.calor(1:2) F.P(3:4) - Pinst]/a.p_arr;                          % kg
F.pilha = F.P(3:4)./F.p;                                                    % kg
F.motel = [A.mot(3)+A.elet(3), (A.mot(4)+A.elet(4))*[1 1 1]];               % kg
F.m_H2  = M.E_tot./(n_el*F.n)/a.PCI_H2;                                     % kg de H₂
F.H2    = F.m_H2*(1/a.ig + d.l.k_alim/a.rho_H2);                            % H₂ + tanque + alimentação
F.inst  = A.inst(2);
F.total = [A.total(3:4) + F.arref(1:2), F.arref(3:4) + F.pilha + F.motel(3:4) + F.H2 + F.inst];
F.folga = M.m_proj - F.total;
ka = K.kappa(3);  H2adv = F.m_H2*ka*(1/K.ig(3) + d.l.k_alim/a.rho_H2);
bat_adv = massa_bateria(A.E_bat(3), A.P_bat(3), K.bat(3), a.C_bat);
F.folga_adv = [K.m_lim(3) - (A.total(3) - A.bat(3) + bat_adv + A.comb(3)*(K.f_c(3)*ka - 1) + F.arref(1)), NaN, ...
               K.m_lim(3) - (F.arref(3:4) + F.pilha + F.motel(3:4) + F.inst) - H2adv];
F.p_min = F.P(3:4)./((K.m_lim(3) - H2adv) - F.arref(3:4) - F.motel(3:4) - F.inst);
A.pilha = F;
end
