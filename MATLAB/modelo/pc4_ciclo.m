function C = pc4_ciclo(d, M, A)
%PC4_CICLO  Como se comporta o motor? (folha PC4, passos N3 a T64 e N97 a P108)
c = d.c;  m = d.m;

%% Ciclo em cruzeiro e na descolagem (solução B.ii: furos retos e TBC)
e = entradas_ciclo(d, M, "cruzeiro");    e.zeta = d.t.zeta;  C.cr = ciclo_turbohelice(e);
e = entradas_ciclo(d, M, "descolagem");  e.zeta = d.t.zeta;  C.to = ciclo_turbohelice(e);
C.m_ar = M.P_inst/(C.to.w*1000);                                % kg/s, 2 motores (a descolagem dimensiona)

%% Combustível na missão: proporção entre fases do PW123, nível do ciclo
C.c_seg = C.cr.c*A.psfc/A.psfc(4);                              % g/kWh
C.m_seg = C.c_seg.*M.P/1000.*M.t/3600/1000;                     % kg
C.comb  = sum(C.m_seg);
C.E_in  = C.comb*c.PCI;                                         % MJ
C.eta_g = m.np*sum(M.P.*M.t)/1e6/C.E_in;

%% Verificação independente
% Breguet para hélice, com o consumo em kg/J
C.breguet = M.m_cr*(1 - exp(-m.alcance*1000*m.g*(C.cr.c/3.6e9)/(m.np*M.L/M.D)));
C.d_breguet = C.m_seg(4)/C.breguet - 1;
C.d_real    = C.to.c/c.c_real - 1;                              % face ao CT7-5 real

%% Eficiência do compressor e tamanho das pás (descolagem)
C.m_motor = C.m_ar/2;                                           % kg/s por motor
C.rho3    = C.to.p3/(m.R*C.to.T3);
[C.h_pa, C.npc_est, C.corr] = eficiencia_tamanho(C.m_motor, C.rho3, c);
end
