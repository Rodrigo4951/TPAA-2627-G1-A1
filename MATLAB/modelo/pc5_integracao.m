function I = pc5_integracao(d, M, A, C)
%PC5_INTEGRACAO  Com tudo somado, as finalistas cabem no avião? (folha PC5)
%   Vetores na ordem [SAF, LH₂].
m = d.m;  l = d.l;  a = d.a;  c = d.c;

%% 2. Aquecer o H₂ de 20 K (líquido) a 300 K (gás), na descolagem
I.m_H2  = M.P_inst_to/1000*A.psfc(2)*a.f_H2*c.PCI/a.PCI_H2/3600; % kg/s
I.dh    = l.h_gas - l.h_liq;                                    % kJ/kg
I.calor = I.m_H2*I.dh;                                          % kW
I.fracao = I.calor/(I.m_H2*a.PCI_H2*1000);
I.perm  = I.calor/l.q_perm;                                     % kg

%% 3. Balanço de massa fechado
I.parcelas = [A.turb(1:2); A.inst(1:2); A.comb(1:2); 0 A.tanque(2); ...
              0 l.k_alim*A.comb(2)/a.rho_H2; 0 I.perm];         % kg
I.total  = sum(I.parcelas, 1);
I.folga  = M.m_proj - I.total;
I.m_desc = m.aeronave + m.carga + M.m_margem + I.total;
I.extra  = sum(I.parcelas(4:6,:), 1);                           % tanque + alimentação + permutador

% Comparação: se se usasse o consumo do ciclo
I.comb_ciclo  = C.comb*[1 a.f_H2*c.PCI/a.PCI_H2];
I.total_ciclo = [I.total(1) - A.comb(1) + I.comb_ciclo(1), ...
                 A.turb(2) + A.inst(2) + I.comb_ciclo(2)*(1/a.ig + l.k_alim/a.rho_H2) + I.perm];

%% 4. Volume, energia e eficiência global
I.volume  = A.volume(1:2);
I.folga_V = m.V_lim - I.volume;                                 % m³
I.E_in    = A.E_in(1:2);                                        % MJ
I.eta     = m.np*M.E_tot./I.E_in;
I.E_in_ciclo = C.E_in*[1 a.f_H2];                               % MJ, com o consumo do ciclo
I.eta_ciclo = m.np*M.E_tot./I.E_in_ciclo;
I.ok_massa  = veredicto(I.total <= M.m_proj);
I.ok_volume = veredicto(I.volume <= m.V_lim);

%% 9. A folga total de massa face a uma aeronave real: Beechcraft 1900D, Cai et al. (2023), tabelas I e VIII
%   Linhas: MTOM, massa vazia com propulsão, carga útil, disponível para combustível, combustível para o alcance
%   do projeto com reserva, margem (kg), margem/MTOM, alcance adicional (km). Colunas: projeto (SAF), 1900D
%   Hipótese: a missão de referência da fonte (382 nmi, 579 kg) parte à massa máxima; o resto do combustível é a reserva.
km = 579/(382*1.852);                                           % kg/km do 1900D, sem reserva
x  = [m.MTOM 7815; m.aeronave + sum(I.parcelas(1:2,1)) 4932; m.carga 1896];
x(4,:) = x(1,:) - x(2,:) - x(3,:);
x(5,:) = [A.comb(1), km*m.alcance + x(4,2) - 579];
x(6,:) = x(4,:) - x(5,:);  x(7,:) = x(6,:)./x(1,:);
x(8,:) = x(6,:)./[A.comb_seg(4)/m.alcance km];
I.real = x;
end
