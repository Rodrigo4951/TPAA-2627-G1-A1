function T = a1_resumo(R)
%A1_RESUMO  Resultados principais do projeto, numa tabela (nome, valor, unidade, folha).
%   sentido: 1 mais é melhor, -1 menos é melhor, 0 neutro (só para as cores da GUI)
M=R.M; A=R.A; Tt=R.T; C=R.C; I=R.I; U=R.U; W=R.W; V=R.V;
L = {
'Potência instalada (2 motores)'            M.P_inst/1000      'kW'     'PC1'  0   0
'Energia no veio, com reserva'              M.E_tot            'MJ'     'PC1'  0  -1
'Limite de massa para propulsão e energia'  M.m_proj           'kg'     'PC1'  0   1
'Limite de massa à descolagem, com a margem' U.m_lim            'kg'     'PC1'  0   1
'Potência: menor folga verificada'          100*min(V.folga)   '%'      'PC1'  1   1
'Combustível SAF'                           A.comb(1)          'kg'     'PC2'  0  -1
'Massa da elétrica'                         A.total(4)         'kg'     'PC2'  0  -1
'Eficácia mínima de arrefecimento'          Tt.phi_min(2)      '-'      'PC3'  2  -1
'Ar de arrefecimento (furos retos e TBC)'   100*R.d.t.zeta     '%'      'PC3'  1  -1
'Metal da pá, caso adverso'                 Tt.Tm_adv(3)       'K'      'PC3'  0  -1
'Consumo do ciclo em cruzeiro'              C.cr.c             'g/kWh'  'PC4'  1  -1
'Consumo do ciclo na descolagem'            C.to.c             'g/kWh'  'PC4'  1  -1
'Consumo em cruzeiro, com gases reais'      R.X.cr.c           'g/kWh'  'Extra' 1  -1
'Consumo em cruzeiro, carga parcial e calibrado' R.Cal.projeto(3,2) 'g/kWh'  'PC4'  1  -1
'Diferença face ao CT7-5 real'              100*C.d_real       '%'      'PC4'  1   0
'Massa SAF: propulsão + energia'            I.total(1)         'kg'     'PC5'  0  -1
'Massa LH₂: propulsão + energia'            I.total(2)         'kg'     'PC5'  0  -1
'Folga total / MTOM: projeto, SAF'      100*I.real(7,1)    '%'      'PC5'  1   1
'Folga total / MTOM: Beechcraft 1900D'  100*I.real(7,2)    '%'      'PC5'  1   0
'Volume do tanque de LH₂'                   I.volume(2)        'm³'     'PC5'  2  -1
'SAF: massa à descolagem, central'          U.m_real(1,2)      'kg'     'PC6'  0  -1
'SAF: massa à descolagem, adverso'          U.m_real(1,3)      'kg'     'PC6'  0  -1
'LH₂: massa à descolagem, central'          U.m_real(2,2)      'kg'     'PC6'  0  -1
'LH₂: massa à descolagem, adverso'          U.m_real(2,3)      'kg'     'PC6'  0  -1
'Folga da SAF, central'                     U.folga(1,2)       'kg'     'PC6'  0   1
'Folga da SAF, adverso'                     U.folga(1,3)       'kg'     'PC6'  0   1
'Folga da SAF, adverso, sem margem'         R.P.sem(2)         'kg'     'PC7'  0   1
'Folga do LH₂, central'                     U.folga(2,2)       'kg'     'PC6'  0   1
'Folga do LH₂, adverso'                     U.folga(2,3)       'kg'     'PC6'  0   1
'Folga do LH₂, adverso, sem margem'         R.P.sem(5)         'kg'     'PC7'  0   1
'Volume do LH₂, adverso'                    U.volume(2,3)      'm³'     'PC6'  2  -1
'Fatorial: casos em que a SAF não cumpre'      U.fat.falham(1)    'de 64'  'PC6'  0  -1
'Fatorial: casos em que o LH₂ não cumpre'      U.fat.falham(2)    'de 128' 'PC6'  0  -1
'Pontuação da SAF'                          W.pont(1,1)        '-'      'PC7'  3   1
'Pontuação do LH₂'                          W.pont(1,2)        '-'      'PC7'  3   1
'Pontuação da híbrida'                      W.pont(1,3)        '-'      'PC7'  3   1
'Peso do CO₂ para pontuação igual SAF e LH₂'   100*W.peso_troca   '%'      'PC7'  1   0
'TRL do LH₂ para pontuação igual à da SAF'           W.TRL_min          '-'      'PC7'  1   0};
T = cell2table(L, 'VariableNames', {'resultado','valor','unidade','folha','casas','sentido'});
end
