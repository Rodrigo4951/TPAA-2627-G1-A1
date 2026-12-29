function K = pc6_intervalos(d, M)
%PC6_INTERVALOS  Valores favorável, central e adverso de cada entrada (PC6, secção 1).
%   Cada campo é um vetor [favorável central adverso].
%   Entram nos cenários conjuntos todos menos f_m: os extremos de kg/kW são de outros motores, com outro consumo.
m = d.m;  a = d.a;  u = d.u;
K.d_aer = [-1 0 1]*u.d_aer*m.aeronave;                  % kg
K.CD0   = [1-u.d_pol 1 1+u.d_pol]*m.CD0;
K.k     = [u.k_fav   m.k     u.k_adv];                  % Raymer [16], eq. 12.48, e medido no Jetstream 31 [72]
K.np    = [u.np_fav  m.np    u.np_adv];
K.ig    = [u.ig_fav  a.ig    u.ig_adv];
K.bat   = [u.bat_fav a.e_bat u.bat_adv];                % Wh/kg

% Fatores tirados de motores certificados (PC6, secção 10)
K.kgkW_base = a.m_ref/a.P_ref;
K.kgkW  = [u.motores{:,2}]./[u.motores{:,3}];           % PT6A-67F, CT7-5A2, CT7-9B, GE H85
K.r_ct7 = K.kgkW(2)/K.kgkW_base;                        % massa do CT7-5A2 / PT6A-67D
K.c_ct7 = u.motores{2,4}/(a.c_cr*1000);                 % consumo do CT7-5 / PT6A-67D
K.c_ins = u.c_inst/(a.c_cr*1000);                       % mesmo avião, com perdas de instalação
K.f_m   = [min(K.kgkW)/K.kgkW_base 1 max(K.kgkW)/K.kgkW_base];     % o mais leve e o mais pesado por kW
K.f_c   = [1+u.prj_c 1 K.c_ins];                        % mesmo motor: projeção 2035+ [2] e perdas de instalação [82]

% Fator de potência: turbina, instalação e combustível escalam com ele
K.kappa = (K.CD0 + K.k*M.CL^2)/M.CD*m.np./K.np;
K.m_lim = M.m_proj - K.d_aer;                           % kg disponíveis em cada cenário
end
