function T = a1_saidas(R)
%A1_SAIDAS  Os resultados do projeto que a aba Explorar mostra, por etapa.
%   T: etapa (1 a 7), nome, unidade, casas, sentido (1 mais é melhor, -1 menos é melhor, 0 neutro), limite (NaN se não houver), valor
M=R.M; A=R.A; V=R.V; H=R.H; Q=R.T; B=R.B; C=R.C; S=R.S; X=R.X; I=R.I; U=R.U; Z=R.Z; F=R.F; G=R.G; W=R.W; K=R.L; O=R.O; N=R.N; J=R.J; d=R.d;
k = 1000;  lim = M.m_proj;
L = {
1 'Potência em cruzeiro'                         'kW'     0  0 NaN  M.P_cr/k
1 'Potência instalada (2 motores)'               'kW'     0  0 NaN  M.P_inst/k
1 'Potência média na subida'                     'kW'     0  0 NaN  M.P(3)/k
1 'Energia no veio, com reserva'                 'MJ'     0 -1 NaN  M.E_tot
1 'Massa disponível para propulsão e energia'    'kg'     0  1 NaN  M.m_proj
1 'Sustentação em cruzeiro, C_L'                 ''       3  0 NaN  M.CL
1 'Arrasto em cruzeiro'                          'N'      0 -1 NaN  M.D
1 'Folga de potência: cruzeiro'                  '%'      1  1 0    100*V.folga(1)
1 'Folga de potência: topo da subida'            '%'      1  1 0    100*V.folga(2)
1 'Folga de potência: um motor inoperativo'           '%'      1  1 0    100*V.folga(4)
1 'Folga de potência: topo, a 300 ft/min'    '%'      1  1 0    100*V.topo(2,3)
1 'Razão de subida máxima no topo'               'ft/min' 0  1 NaN  V.topo(3,1)
1 'Hélice: eficiência máxima teórica'            ''       3  1 NaN  H.maxima(1)
1 'Hélice: Mach na ponta da pá'                  ''       3 -1 1    H.mach(1)
2 'Consumo adotado na missão'            'g/kWh'  1 -1 NaN  d.a.c_cr*k
2 'Combustível SAF'                              'kg'     0 -1 NaN  A.comb(1)
2 'Hidrogénio (LH₂)'                             'kg'     0 -1 NaN  A.comb(2)
2 'Massa dos motores'                            'kg'     0 -1 NaN  A.turb(1)
2 'Massa da instalação'                          'kg'     0 -1 NaN  A.inst(1)
2 'Tanque de LH₂: massa'                         'kg'     0 -1 NaN  A.tanque(2)
2 'Tanque de LH₂: índice gravimétrico'           ''       3  1 NaN  d.a.ig
2 'Tanque de LH₂: volume'                        'm³'     2 -1 d.m.V_lim A.volume(2)
2 'Tanque de LH₂: diâmetro'                      'm'      2 -1 NaN  A.tq.De
2 'Tanque de LH₂: parede usada / mínima'         ''       2  1 1    Z.margem
2 'Tanque de LH₂: massa da espuma'               'kg'     1 -1 NaN  noIsol(R, Z.espuma)
2 'Tanque de LH₂: H₂ perdido no solo'            'kg'     1 -1 NaN  noIsol(R, Z.perdido)
2 'Tanque de LH₂: filas de bancos ocupadas'    'filas'  1 -1 NaN  max(F.filas)
2 'Volume dos depósitos de SAF'                  'm³'     2 -1 d.m.V_lim A.volume(1)
2 'Massa da híbrida'                             'kg'     0 -1 lim  A.total(3)
2 'Bateria da híbrida'                           'kg'     0 -1 NaN  A.bat(3)
2 'Volume da híbrida'                            'm³'     2 -1 d.m.V_lim A.volume(3)
2 'Massa da elétrica'                            'kg'     0 -1 lim  A.total(4)
2 'Bateria mínima para viabilizar a elétrica'         'Wh/kg'  0 -1 NaN  A.pack_min_e
2 'LH₂ com pilha de combustível: massa'          'kg'     0 -1 lim  A.pilha.total(3)
2 'LH₂ com a melhor pilha do Anexo: massa'       'kg'     0 -1 lim  A.pilha.total(4)
3 'Ar mínimo de arrefecimento'                 '%'      1 -1 NaN  100*R.lig.z_min
3 'Ar de arrefecimento adotado'                    '%'      1 -1 NaN  100*d.t.zeta
3 'Temperatura do ar de arrefecimento'           'K'      0 -1 NaN  Q.Tc(2)
3 'Metal da pá, valores centrais'                'K'      0 -1 d.t.T_lim Q.Tm(3)
3 'Metal da pá, caso adverso'                    'K'      0 -1 d.t.T_lim Q.Tm_adv(3)
3 'Metal da pá sem revestimento, caso adverso'   'K'      0 -1 d.t.T_lim Q.Tm_adv(2)
3 'Superfície do revestimento (TBC)'             'K'      0 -1 d.t.T_tbc Q.Ts
3 'Folga até ao limite do revestimento (TBC)'   'K'      0  1 0    d.t.T_tbc - Q.Ts
3 'Eficácia de arrefecimento obtida'             ''       2  1 NaN  Q.phi(3)
3 'Eficácia de arrefecimento mínima'             ''       2 -1 NaN  Q.phi_min(2)
3 'Altura da pá da turbina'                      'mm'     1  1 NaN  Q.to.altura
3 'Metal entre furos'                            'mm'     2  1 NaN  Q.entre
3 'Folga até ao limite da liga (CMSX-10)'       'K'      0  1 0    Q.mat.margem_adv(2)
3 'Folga até ao limite do Inconel 738'          'K'      0  1 0    Q.mat.margem_adv(1)
3 'Folga até ao limite do SiC/SiC'              'K'      0  1 0    Q.mat.margem_adv(3)
3 'Ar do rotor: desvio face a motores reais'             '%'      1  0 NaN  100*R.Q.dif(1)
4 'Consumo do ciclo em cruzeiro'                 'g/kWh'  1 -1 NaN  C.cr.c
4 'Consumo do ciclo na descolagem'               'g/kWh'  1 -1 NaN  C.to.c
4 'Consumo do ciclo à carga de cruzeiro'         'g/kWh'  1 -1 NaN  K.c
4 'Carga do motor em cruzeiro'                   '%'      1  0 NaN  100*K.carga
4 'Eficiência térmica em cruzeiro'               '%'      1  1 NaN  100*C.cr.eta
4 'Eficiência do compressor adotada'               ''       3  1 NaN  d.c.npc
4 'Trabalho específico na descolagem'            'kJ/kg'  1  1 NaN  C.to.w
4 'Caudal de ar por motor'                       'kg/s'   2 -1 NaN  C.m_motor
4 'Altura da última pá do compressor'            'mm'     2  1 NaN  C.h_pa
4 'Temperatura à saída do compressor'            'K'      0  0 NaN  C.to.T3
4 'Temperatura à saída da turbina'               'K'      0  0 NaN  C.to.T5
4 'Consumo com gases reais, cruzeiro'            'g/kWh'  1 -1 NaN  X.cr.c
4 'LH₂: energia consumida face à SAF'                ''       4 -1 NaN  d.a.f_H2
4 'Diferença face ao CT7-5 real'                 '%'      1  0 NaN  100*C.d_real
4 'Erro do modelo com os dados do CT7-5'         '%'      1  0 NaN  100*S.d_ref
5 'Massa SAF: propulsão e energia'               'kg'     0 -1 lim  I.total(1)
5 'Massa LH₂: propulsão e energia'               'kg'     0 -1 lim  I.total(2)
5 'Massa à descolagem, SAF'                      'kg'     0 -1 U.m_lim I.m_desc(1)-M.m_margem
5 'Massa à descolagem, LH₂'                      'kg'     0 -1 U.m_lim I.m_desc(2)-M.m_margem
5 'Energia gasta na missão, SAF'                 'MJ'     0 -1 NaN  I.E_in(1)
5 'Energia gasta na missão, LH₂'                 'MJ'     0 -1 NaN  I.E_in(2)
5 'Eficiência global, SAF'                       '%'      2  1 NaN  100*I.eta(1)
5 'Permutador de H₂'                             'kg'     1 -1 NaN  I.perm
5 'Alimentação de LH₂'                           'kg'     1 -1 NaN  I.parcelas(5,2)
6 'Massa à descolagem da SAF, adverso'         'kg'     0 -1 U.m_lim U.m_real(1,3)
6 'Massa à descolagem do LH₂, adverso'         'kg'     0 -1 U.m_lim U.m_real(2,3)
6 'Massa à descolagem da híbrida, adverso'     'kg'     0 -1 U.m_lim U.m_real(3,3)
6 'Folga da SAF, favorável'                      'kg'     0  1 0    U.folga(1,1)
6 'Folga da SAF, central'                        'kg'     0  1 0    U.folga(1,2)
6 'Folga da SAF, adverso'                        'kg'     0  1 0    U.folga(1,3)
6 'Folga da SAF, central, sem margem'           'kg'     0  1 0    R.P.sem(1)
6 'Folga da SAF, adverso, sem margem'           'kg'     0  1 0    R.P.sem(2)
6 'Folga do LH₂, adverso, sem margem'           'kg'     0  1 0    R.P.sem(5)
6 'Folga da híbrida, adverso, sem margem'       'kg'     0  1 0    R.P.sem(8)
6 'Folga do LH₂, favorável'                      'kg'     0  1 0    U.folga(2,1)
6 'Folga do LH₂, central'                        'kg'     0  1 0    U.folga(2,2)
6 'Folga do LH₂, adverso'                        'kg'     0  1 0    U.folga(2,3)
6 'Folga da híbrida, favorável'                  'kg'     0  1 0    U.folga(3,1)
6 'Folga da híbrida, central'                    'kg'     0  1 0    U.folga(3,2)
6 'Folga da híbrida, adverso'                    'kg'     0  1 0    U.folga(3,3)
6 'Volume do LH₂, adverso'                       'm³'     2 -1 d.m.V_lim U.volume(2,3)
6 'Pior folga da SAF em 64 combinações'          'kg'     0  1 0    U.fat.pior(1)
6 'Pior folga do LH₂ em 128 combinações'         'kg'     0  1 0    U.fat.pior(2)
6 'SAF: combinações que não cumprem'               'de 64'  0 -1 NaN  U.fat.falham(1)
6 'LH₂: combinações que não cumprem'               'de 128' 0 -1 NaN  U.fat.falham(2)
6 'Tecnologia atual: folga da SAF, adverso'      'kg'     0  1 0    G.saf(2,2)
6 'Tecnologia atual: folga do LH₂, central'      'kg'     0  1 0    G.lh2(1,2)
6 'Tecnologia atual: folga da híbrida, central'  'kg'     0  1 0    G.hib(1,2)
6 'Tecnologia atual: folga do LH₂, adverso'      'kg'     0  1 0    G.lh2(2,2)
6 'Tecnologia atual: folga da híbrida, adverso'  'kg'     0  1 0    G.hib(2,2)
6 'Tecnologia de 2040: folga da SAF, adverso'      'kg'     0  1 0    G.saf(2,3)
6 'Tecnologia de 2040: folga do LH₂, adverso'      'kg'     0  1 0    G.lh2(2,3)
6 'Tecnologia de 2040: folga da híbrida, adverso'  'kg'     0  1 0    G.hib(2,3)
6 'Tecnologia de 2040: folga da elétrica'          'kg'     0  1 0    G.ele(3)
6 'Combustível por km, sem reserva'              'kg/km'  3 -1 NaN  U.kg_km
7 'Pontuação da SAF'                             ''       3  1 NaN  W.pont(1,1)
7 'Pontuação do LH₂'                             ''       3  1 NaN  W.pont(1,2)
7 'Pontuação da híbrida'                         ''       3  1 NaN  W.pont(1,3)
7 'Diferença de pontuação SAF − LH₂'                  ''       3  0 0    W.pont(1,1)-W.pont(1,2)
7 'CO₂e por missão, SAF'                         'kg'     0 -1 NaN  W.CO2(1)
7 'CO₂e por missão, LH₂'                         'kg'     0 -1 NaN  W.CO2(2)
7 'Peso do CO₂ para pontuação igual'      '%'      1  0 NaN  100*W.peso_troca
7 'Idem, com os valores máximos de CO₂e'       '%'      1  0 NaN  100*W.co2_int(2,end)
7 'TRL do LH₂ para pontuação igual'              ''       1  0 NaN  W.TRL_min
7 'Casos em que a SAF é selecionada'  'de 512' 0  0 NaN  sum(J.ganha(1:4))
7 'Conjuntos de pesos favoráveis à SAF'           'de 5'   0  0 NaN  sum(O.melhor == "SAF")
7 'Normalizações favoráveis à SAF'                'de 3'   0  0 NaN  sum(N.melhor == "SAF")
7 'Pontuação da híbrida, com durabilidade'       ''       3  1 NaN  W.pont(8,3)
7 'Voos entre revisões do motor'                 'voos'   0  1 NaN  W.voos};
T = cell2table(L, 'VariableNames', {'etapa','nome','unidade','casas','sentido','limite','valor'});
T.nome = string(T.nome);  T.unidade = string(T.unidade);
end
function x = noIsol(R, y)                                       % valor ao isolamento usado, entre os da fonte
x = interp1(R.Z.isol, y, min(max(R.d.a.isol, 50), 300));
end
