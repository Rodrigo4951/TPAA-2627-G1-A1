function M = pc1_missao(d)
%PC1_MISSAO  Missão e requisitos: quanta massa sobra, que potência e que energia.
%   Equivale à folha PC1 (linhas 15 a 77 e 95 a 102).
m = d.m;

%% Massa que sobra para propulsão e energia
M.m_disp   = m.MTOM - m.aeronave - m.carga;     % kg
M.m_margem = m.margem/100*m.MTOM;               % kg
M.m_proj   = M.m_disp - M.m_margem;             % kg  <- limite de todas as arquiteturas

%% Ar e aerodinâmica em cruzeiro
[M.T, M.p, M.rho] = atmosfera(m.altitude, m);
M.a    = sqrt(m.gama*m.R*M.T);                  % velocidade do som, m/s
M.V    = m.mach*M.a;                            % m/s
M.q    = 0.5*M.rho*M.V^2;                       % Pa
M.m_cr = m.f_cr*m.MTOM;                         % kg
M.L    = M.m_cr*m.g;                            % N   (voo nivelado: L = peso)
M.CL   = M.L/(M.q*m.S);
M.CD   = m.CD0 + m.k*M.CL^2;                    % polar parabólica
M.D    = M.q*m.S*M.CD;                          % N   (T = D)
M.P_prop = M.D*M.V;                             % W
M.P_cr   = M.P_prop/m.np;                       % W no veio

%% Potência instalada: kW/kg de um avião real de 19 lugares
M.P_inst_to = m.P_esp*m.MTOM*1000;              % W

%% Subida e descida integradas em cinco troços de altitude
M.subida  = trocos(m, m.v_sub, m.t_sub, m.MTOM, +1);
M.descida = trocos(m, m.v_des, m.t_des, M.m_cr, -1);

%% Segmentos: táxi, descolagem, subida, cruzeiro, descida, reserva
M.nomes = ["Táxi" "Descolagem" "Subida" "Cruzeiro" "Descida" "Reserva"];
M.t_cr  = m.alcance*1000/M.V;                                               % s
M.t = [m.t_taxi m.t_to m.t_sub M.t_cr/60 m.t_des m.t_res]*60;               % s
M.P = [m.f_taxi*M.P_cr, M.P_inst_to, sum(M.subida.E)*1e6/(m.t_sub*60), ...
       M.P_cr, sum(M.descida.E)*1e6/(m.t_des*60), m.f_res*M.P_cr];          % W
M.E = M.P.*M.t/1e6;                                                         % MJ
M.fator  = M.P/M.P_cr;
M.P_inst = max(M.P);                            % W   <- dimensiona o motor
M.E_tot  = sum(M.E);                            % MJ  <- dimensiona o combustível
end

function s = trocos(m, v_kt, t_min, massa, sinal)
% P = (D·V ± massa·g·razão)/ηpr em cada troço; na descida o peso ajuda (sinal −)
i = 0:4;  if sinal < 0, i = 4:-1:0; end
Veq  = v_kt*0.514444;                           % m/s, velocidade equivalente
q    = 0.5*1.225*Veq^2;
s.h  = (i + 0.5)*m.altitude/5;
[~, ~, s.rho] = atmosfera(s.h, m);
s.V  = Veq*sqrt(1.225./s.rho);
s.CL = massa*m.g/(q*m.S)*ones(1,5);
s.razao = m.altitude/(t_min*60);                % m/s
s.P  = max(0, (q*m.S*(m.CD0 + m.k*s.CL.^2).*s.V + sinal*massa*m.g*s.razao)/m.np/1000);  % kW
s.t  = t_min/5*ones(1,5);                       % min
s.E  = s.P.*s.t*60/1000;                        % MJ
end
