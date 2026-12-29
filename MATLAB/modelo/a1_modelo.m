function R = a1_modelo(d)
%A1_MODELO  Corre todo o projeto pela ordem das folhas do Excel.
%   R = a1_modelo()  caso nominal ·  R = a1_modelo(d)  com os dados de a1_dados alterados
if nargin < 1, d = a1_dados(); end
% Temperatura que a pá em rotação sente, face à TIT: triângulo de velocidades da NASA TP-1018, fig. 2
% U/Vcr = 0,621, V/Vcr = 0,946, ângulo de 74,2°. Vcr²/(2·cp·T) = (γ−1)/(γ+1)
% com o γ dos gases que sai do ciclo na descolagem
R.M  = pc1_missao(d);                                   % PC1 potência, energia e massa disponível
gh   = ciclo_turbohelice(entradas_ciclo(d, R.M, "descolagem")).gh;
d.t.f_rel = 1 - (2*0.621*0.946*sind(74.2) - 0.621^2)*(gh-1)/(gh+1);
% Propriedades do H₂ à pressão máxima do tanque (PC2, secção 13)
[d.a.rho_H2, d.l.h_vap] = h2_saturado(d.l.p_max);
R.d  = d;
R.K  = pc6_intervalos(d, R.M);                          % PC6 intervalos (já usados no screening)
R.A  = pc2_screening(d, R.M, R.K);                      % PC2 quatro arquiteturas
R.B  = pc3_varrimento(d, R.M);                          % PC3 que TIT, OPR e arrefecimento?
R.C  = pc4_ciclo(d, R.M, R.A);                          % PC4 ciclo do motor
R.T  = pc3_termica(d, R.M, R.C);                        % PC3 os furos arrefecem a pá?
R.Ct = pc3_circuito(d, R.T);                            % PC3 resistências, revestimento e eficácia
R.S  = pc4_tendencias(d, R.M, R.C, R.B);                % PC4 um dado de cada vez
R.X  = pc4_cp_variavel(d, R.M, R.C, R.S);              % PC4 cp variável, com SAF e com H₂
R.Q  = pc3_consequencias(d, R.C, R.S, R.B);             % PC3 custo do arrefecimento
R.I  = pc5_integracao(d, R.M, R.A, R.C);                % PC5 balanço fechado
R.V  = pc1_verificacao(d, R.M, R.A, R.C, R.I);          % PC1 a potência chega?
R.U  = pc6_incerteza(d, R.M, R.K, R.A, R.C, R.S, R.Q, R.I, R.V);  % PC6 e se estivermos enganados?
R.G  = pc6_datas(d, R.M, R.K, R.A, R.I, R.V);               % PC6 tudo hoje ou tudo 2040
R.Z  = verificar_tanque(d, R.A, R.U);                   % PC2 o tanque de LH₂ aguenta?
R.F  = verificar_fuselagem(d, R.A, R.U);                % PC2 o tanque cabe no avião?
R.H  = verificar_helice(d, R.M, R.V);                   % PC1 a eficiência da hélice é possível?
R.W  = pc7_decisao(d, R.M, R.A, R.I, R.U);              % PC7 decisão
R.P  = pc7_folgas(d, R);                                % PC7 folga com e sem margem de projeto
e = entradas_ciclo(d, R.M, "cruzeiro");  e.zeta = d.t.zeta;
R.L  = carga_parcial(e, R.M.P_cr/(R.V.fracao*R.M.P_inst));   % PC4 cruzeiro com o motor em carga parcial
R.N  = pc7_metodos(R.W);                               % PC7 e com outra forma de pontuar?
R.O  = pc7_pesos(d, R.W);                               % PC7 de onde vêm os pesos?
R.J  = pc7_multi(d, R);                                 % PC6 a decisão com tudo a variar
R.Cal = calibracao_ciclo(d, R);                         % PC4 calibração com motores reais
R.Sn = sensibilidade_normalizada(d, R);                 % PC6 S*, por diferenças centrais
R.E  = pc7_riscos(R);                                   % PC7.1 e PC7.2 riscos e limitações
end
