function [d, P] = a1_dados()
%A1_DADOS  Todos os dados de entrada do projeto A1, num só sítio.
%   d = a1_dados()      -> estrutura com os valores (é o que os modelos usam)
%   [d, P] = a1_dados() -> P é a tabela com nome, unidade, limites, célula e fonte
%
%   Para mudar um valor: d = a1_dados(); d.c.OPR = 30; R = a1_modelo(d);
%
%   Grupos: d.m missão (PC1) · d.a arquiteturas (PC2) · d.t térmica (PC3)
%           d.c ciclo (PC4)  · d.l hidrogénio (PC5)   · d.u incerteza (PC6)
%           d.w decisão (PC7)
%
%   Colunas: campo | valor | unidade | mín | máx | célula no Excel | nome | fonte
%   mín e máx: a gama que as fontes dão (origem em a1_gamas). NaN: não se varia, porque é um requisito,
%   uma constante, um valor medido ou porque a fonte só dá um valor.

L = {
% ------------------------------------------------------------------ PC1 · missão
'm.alcance'   450     'km'      NaN    NaN    'PC1!B4'   'Alcance'                                   'Anexo A1 p.1'
'm.altitude'  4500    'm'       NaN    NaN    'PC1!B5'   'Altitude de cruzeiro'                      'Anexo A1 p.1'
'm.mach'      0.42    '-'       NaN    NaN    'PC1!B6'   'Mach de cruzeiro'                          'Anexo A1 p.1'
'm.carga'     1900    'kg'      NaN    NaN    'PC1!B7'   'Carga útil'                                'Anexo A1 p.1'
'm.aeronave'  4200    'kg'      3990   4410   'PC1!B8'   'Massa da aeronave'                         'Anexo A1 p.1 (±5 %)'
'm.MTOM'      8800    'kg'      NaN    NaN    'PC1!B9'   'MTOM'                                      'Anexo A1 p.1'
'm.S'         32      'm²'      NaN    NaN    'PC1!B10'  'Área alar'                                 'Anexo A1 p.1'
'm.CD0'       0.03    '-'       0.027  0.033  'PC1!B11'  'C_D0'                                      'Anexo A1 pp.1, 5 (±10 %)'
'm.k'         0.05    '-'       0.042  0.0607 'PC1!B12'  'k da polar'                                'Anexo A1 pp.1, 5; Raymer [16] e Lawson et al. [72]'
'm.t_res'     45      'min'     NaN    NaN    'PC1!B13'  'Reserva: duração'                          'Anexo A1 p.1'
'm.V_lim'     9       'm³'      NaN    NaN    'PC1!B14'  'Limite de volume'                          'Anexo A1 p.1'
'm.g'         9.80665 'm/s²'    NaN    NaN    'PC1!B18'  'Gravidade'                                 'Anexo A1 p.3'
'm.R'         287.05  'J/(kg·K)' NaN    NaN    'PC1!B19'  'Constante do ar'                           'Anexo A1 p.3'
'm.gama'      1.4     '-'       NaN    NaN    'PC1!B20'  'γ do ar'                                   'Anexo A1 p.3'
'm.np'        0.84    '-'       0.78   0.9    'PC1!B21'  'Eficiência da hélice'                      'Anexo A1, secção 6; Spinelli et al. [1]'
'm.f_cr'      0.9     '-'       NaN    NaN    'PC1!B22'  'Fração do MTOM em cruzeiro'                'Anexo A1 p.6'
'm.margem'    3       '%'       NaN    NaN    'PC1!B23'  'Margem de projeto'                           'Anexo A1, secção 8'
't.T_to'      288.15  'K'       288.15 321.15 'PC3!B11'  'Temperatura do ar na descolagem'           'ISA, nível do mar'
'm.t_taxi'    10      'min'     NaN    NaN    'PC1!B24'  'Táxi: duração'                             'Anexo A1, secção 5'
'm.f_taxi'    0.1     '-'       0.09   0.1    'PC1!B25'  'Táxi: fator de potência'                   'Anexo A1, secção 5; Lammen et al. [4]'
'm.t_to'      1       'min'     NaN    NaN    'PC1!B26'  'Descolagem: duração'                       'Anexo A1, secção 5'
'm.t_sub'     14      'min'     7      14     'PC1!B28'  'Subida: duração'                           'Anexo A1, secção 5'
'm.t_des'     12      'min'     9.8    12.3   'PC1!B30'  'Descida: duração'                          'Anexo A1, secção 5'
'm.f_res'     0.6     '-'       0.48   0.6    'PC1!B32'  'Reserva: fator de potência'                'Anexo A1, secção 5'
'm.P_esp'     0.2441  'kW/kg'   0.181  0.359  'PC1!B63'  'Potência específica instalada'             'Beechcraft 1900D: Cai et al. [3]'
'm.v_sub'     160     'kt'      130    160    'PC1!B64'  'Velocidade de subida (equivalente)'        'Cai et al. [3]'
'm.v_des'     200     'kt'      160    200    'PC1!B68'  'Velocidade de descida (equivalente)'       'Cai et al. [3]'
'm.CLmax'     1.9     '-'       1.6    2.2    'PC1!B82'  'C_L máximo com flaps de descolagem'        'Sun et al. [6], tabela II; Raymer [16], p. 127'
'm.np_v2'     0.64    '-'       0.64   0.78   'PC1!B83'  'Eficiência da hélice a V2'                 'Spinelli et al. [1], tabela 2'
'm.dCD'       0.025   '-'       0.023  0.043  'PC1!B84'  'Aumento de arrasto, motor inoperativo'         'Sun et al. [6], tabela III'
'm.np_sub'    0.73    '-'       0.73   0.9    ''         'Eficiência real da hélice em subida'       'Spinelli et al. [1], tabela 2'
'm.rc_topo'   300     'ft/min'  300    1055   'PC1!B118' 'Topo da subida: razão de referência'             'Eisenhut et al. [12]'
'm.D_hel'     2.794   'm'       NaN    NaN    'PC1!B106' 'Hélice: diâmetro (aeronave representativa)'   'Beechcraft 1900D, 110 in: Hartzell [10]'
'm.rpm'       1700    'rpm'     1700   1950   'PC1!B107' 'Hélice: rotação (aeronave representativa)'    'Beechcraft 1900D: FAA TCDS A24CE [11]'
% ------------------------------------------------------------------ PC2 · arquiteturas
'a.P_ref'     954     'kW'      NaN    NaN    'PC2!B8'   'PT6A-67D: potência de descolagem'          'EASA TCDS IM.E.008 [9]'
'a.m_ref'     233.5   'kg'      195.1  302.4  'PC2!B9'   'PT6A-67D: massa seca'                      'EASA TCDS IM.E.008 [9]'
'a.f_inst'    1.75    '-'       NaN    NaN    'PC2!B10'  'Fator de instalação'                       'Marksel e Prapotnik Brdnik [15], eq. 8'
'a.PCI_H2'    120     'MJ/kg'   NaN    NaN    'PC2!B13'  'PCI do H₂'                                 'Anexo A1, secção 6'
'a.ig'        0.35    '-'       0.15   0.45   'PC2!B15'  'Índice gravimétrico do tanque de LH₂'      'Anexo A1, secção 6 (0,25 a 0,45)'
'a.f_H2'      0.966   '-'       NaN    NaN    'PC4!B17'  'LH₂: energia consumida face à SAF'             'Ciclo com a composição real dos gases (pc4_cp_variavel)'
'a.n_mot'     0.96    '-'       0.93   0.987  'PC2!B17'  'Eficiência do motor elétrico'              'Anexo A1, secção 6'
'a.n_inv'     0.97    '-'       0.94   0.99   'PC2!B18'  'Eficiência do inversor'                    'Anexo A1, secção 6'
'a.e_bat'     400     'Wh/kg'   180    600    'PC2!B19'  'Bateria: energia específica do pack'       'Anexo A1, secção 6 (300 a 600)'
'a.f_util'    0.9     '-'       0.7    0.9    'PC2!B20'  'Bateria: fração utilizável'                'Anexo A1, secção 6'
'a.C_bat'     2       '1/h'     NaN    NaN    'PC2!B21'  'Bateria: descarga máxima'                  'Wassink et al. [22]'
'a.ev_bat'    700     'Wh/L'    700    750    'PC2!B22'  'Bateria: energia por volume'               'Wassink et al. [22]'
'a.p_mot'     8       'kW/kg'   5      12     'PC2!B23'  'Motor elétrico: potência específica'       'Anexo A1, secção 6'
'a.p_inv'     15      'kW/kg'   10     25     'PC2!B24'  'Eletrónica: potência específica'           'Anexo A1, secção 6'
'a.assist'    0.1     '-'       0.05   0.15   'PC2!B25'  'Híbrida: assistência elétrica'             'Finger et al. [23]'
'a.c_cr'      0.3249  'kg/kWh'  0.28   0.368  'PC2!D32'  'PT6A-67D: consumo em cruzeiro'             'Cai et al. [3], tabela VIII'
'a.c_taxi'    860     'g/kWh'   NaN    NaN    'PC4!Q48'  'Proporção entre fases (PW123): táxi'       'Lammen et al. [4], tabela 4'
'a.c_to'      285     'g/kWh'   NaN    NaN    'PC4!Q49'  'Proporção entre fases (PW123): descolagem' 'Lammen et al. [4], tabela 4'
'a.c_sub'     288     'g/kWh'   NaN    NaN    'PC4!Q50'  'Proporção entre fases (PW123): subida'     'Lammen et al. [4], tabela 4'
'a.c_pw'      284     'g/kWh'   NaN    NaN    'PC4!Q51'  'Proporção entre fases (PW123): cruzeiro'   'Lammen et al. [4], tabela 4'
'a.c_des'     615     'g/kWh'   NaN    NaN    'PC4!Q52'  'Proporção entre fases (PW123): descida'    'Lammen et al. [4], tabela 4'
'a.ench'      0.97    '-'       0.9    0.98   'PC2!B98'  'Tanque: enchimento máximo'                 'Winnefeld et al. [14]'
'a.LD'        1.95/1.7 '-'      NaN    NaN    'PC2!B99'  'Tanque: comprimento / diâmetro'            'Tzoumakis et al. [13]'
'a.e_int'     3.26    'mm'      NaN    NaN    'PC2!B100' 'Tanque: parede interna'                    'Tzoumakis et al. [13]'
'a.isol'      100     'mm'      50     300    'PC2!B101' 'Tanque: isolamento'                        'PC2, secção 12; Burschyk et al. [31]: 90'
'a.e_ext'     1.63    'mm'      NaN    NaN    'PC2!B102' 'Tanque: parede externa'                    'Tzoumakis et al. [13]'
'a.p_pil'     2.5     'kW/kg'   0.5    4      'PC2!D113' 'Pilha: potência específica'                'Anexo A1, secção 6 (1,5 a 4,0)'
'a.n_pil'     0.55    '-'       0.39   0.62   'PC2!D114' 'Pilha: eficiência'                         'Anexo A1, secção 6 (0,45 a 0,62)'
'a.p_pil2'    4       'kW/kg'   0.5    4      'PC2!E113' 'Pilha, máximo do Anexo: potência esp.'     'Anexo A1, secção 6'
'a.n_pil2'    0.62    '-'       0.39   0.62   'PC2!E114' 'Pilha, máximo do Anexo: eficiência'        'Anexo A1, secção 6'
'a.p_arr'     4.77    'kW/kg'   4.77   20     ''         'Arrefecimento elétrico: calor por massa'   'Nozinski et al. [33]'
% ------------------------------------------------------------------ PC3 · térmica da pá
't.T_lim'     1200    'K'       1172   1323   'PC3!B12'  'Temperatura limite do metal'               'Limite de projeto: Erickson [42], Schneider [44]; Bermperis et al. [5], estator'
't.zeta'      0.045   '-'       0      0.05   'PC3!B13'  'Ar de arrefecimento (fração do gás)'       'Decisão de projeto (varrimento da PC3)'
't.t_w'       0.00064 'm'       NaN    NaN    'PC3!B14' 'Parede entre o furo e o gás'              'Haas e Kofskey [47], fig. 1'
't.t_tbc'     0.00015 'm'       0      0.0003 'PC3!B16' 'Espessura do TBC (YSZ)'                    'Sourmail [48]: 100 a 200 µm; TFE731: 125 µm [107]'
't.k_tbc'     1       'W/(m·K)' 1      1.54   'PC3!B17'  'Condutividade do TBC (YSZ)'                'Boyle [46]; Qiao et al. [108]: 1,05'
't.T_tbc'     1523    'K'       NaN    NaN    'PC3!B18'  'Temperatura limite do TBC'                 'Carvalho et al. [45]'
't.n_furos'   10      '-'       8      12     'PC3!B19'  'Furos por pá'                              'Decisão de projeto'
't.d_furo'    0.0009  'm'       0.00076 0.001  'PC3!B20' 'Diâmetro dos furos'                       'Decisão de projeto; mínimo de fabrico 0,76 mm [49]'
't.nervuras'  1       '-'       NaN    NaN    'PC3!B21'  'Interior dos furos (1 = lisos)'            'Bevilacqua e Lightfoot [50]'
't.perfil'    0.10    '-'       0.04   0.145  'PC3!B23'  'Perfil de temperatura do combustor (adverso)' 'Hipótese; na classe 0,044 a 0,063 [51]; máximo 0,145 [52]'
't.erro_h'    0.25    '-'       0      0.25   'PC3!B24'  'Erro das correlações de convecção (adverso)'  'Incropera [53]: até 25 %'
't.T_738'     1253    'K'       NaN    NaN    'PC3!B120'  'Limite do Inconel 738'                     'Wang et al. [55]'
't.T_cmsx'    1323    'K'       NaN    NaN    'PC3!C120'  'Limite do CMSX-10'                         'Carvalho et al. [45]'
't.T_sic'     1588    'K'       NaN    NaN    'PC3!D120'  'Limite do SiC/SiC'                         'NASA/TM-2004-213048 [56]'
't.k_738'     24      'W/(m·K)' NaN    NaN    'PC3!B121'  'Condutividade do Inconel 738'              'Nickel Institute [57]'
't.k_cmsx'    21.1    'W/(m·K)' NaN    NaN    'PC3!C121'  'Condutividade do CMSX-10 (liga adotada)'   'Carvalho et al. [45]'
't.k_sic'     14      'W/(m·K)' NaN    NaN    'PC3!D121'  'Condutividade do SiC/SiC'                  'NASA/TM-2004-213048 [56]'
't.SOT'       1350    'K'       1350   1450   'PC3!B132'  'Temperatura à saída do estator (mín.)'     'Hipótese do grupo'
% ------------------------------------------------------------------ PC4 · ciclo
'c.TIT'       1450    'K'       1369   1900   'PC4!B11'  'TIT'                                       'Varrimento da PC3; motores da classe: Strack [40]'
'c.OPR'       20      '-'       10.6   45     'PC4!B12'  'OPR'                                       'Varrimento da PC3; Anexo A1, secção 7 (20 a 45)'
'c.npc'       0.87    '-'       0.84   0.92   'PC4!B7'   'Eficiência politrópica do compressor'      'Andriani et al. [41], tabela 1; mínimo do Anexo A1'
'c.npt'       0.89    '-'       0.85   0.94   'PC4!B8'   'Eficiência politrópica da turbina'         'Mínimo do Anexo A1, secção 7; Bermperis et al. [5]: 0,885'
'c.dp'        4       '%'       2      6      'PC4!B9'   'Perda de pressão no combustor'             'Anexo A1, secção 7'
'c.nb'        0.99    '-'       0.99   0.999  'PC4!B13'  'Eficiência de combustão'                   'Anexo A1, secção 6'
'c.nm'        0.99    '-'       0.98   0.99   'PC4!B4'   'Eficiência mecânica'                       'Anexo A1, secção 6'
'c.ncx'       0.99    '-'       NaN    NaN    'PC4!B15'  'Eficiência da caixa redutora'              'Spinelli et al. [1]'
'c.nd'        0.95    '-'       NaN    NaN    'PC4!B16'  'Eficiência da admissão'                    'El-Sayed [67], caso de estudo 6.4.9'
'c.nn'        0.98    '-'       0.95   0.995  'PC4!B10'  'Eficiência da tubeira'                     'Anexo A1, secção 7'
'c.PCI'       43      'MJ/kg'   41     44     'PC4!B5'   'PCI da SAF'                                'Anexo A1, secção 6 (41 a 44)'
'c.rho'       750     'kg/m³'   730    820    'PC4!B6'   'Densidade da SAF'                          'ASTM D7566 [18], em Kurzawska-Pietrowicz et al. [17]'
'c.c_real'    274.3   'g/kWh'   NaN    NaN    'PC4!R62'  'CT7-5 real: consumo na descolagem'         'Strack [40], tabela 2'
'c.OPR_ref'   16.9    '-'       NaN    NaN    'PC4_sens!B70' 'CT7-5: OPR'                            'Strack [40], tabela 2'
'c.TIT_ref'   1527.6  'K'       NaN    NaN    'PC4_sens!F70' 'CT7-5: TIT'                            'Strack [40], tabela 2'
'c.Va'        150     'm/s'     120    200    'PC4!O101' 'Velocidade axial na última pá'             'El-Sayed [67], secção 13.8'
'c.rc'        0.9     '-'       0.85   0.92   'PC4!O102' 'Raio do cubo / raio da ponta'              'El-Sayed [67], secção 13.8; Zhao et al. [73]'
'c.npc0'      0.9     '-'       0.87   0.92   ''         'Eficiência de um compressor grande'        'Anexo A1, secção 7'
'c.npc_ini'   0.825   '-'       NaN    NaN    'PC4_sens!C53' 'Eficiência inicial do cálculo iterativo' 'Estimativa inicial'
% ------------------------------------------------------------------ PC5 · hidrogénio
'l.k_alim'    12      'kg/m³'   12     24     'PC5!B5'   'LH₂: massa de alimentação por volume'      'Karaiskos et al. [78], eq. 28'
'l.h_liq'     -1.347  'kJ/kg'   NaN    NaN    'PC5!B6'   'Entalpia do para-H₂ a 20 K'                'NIST Chemistry WebBook [39]'
'l.h_gas'     4456.3  'kJ/kg'   NaN    NaN    'PC5!B7'   'Entalpia do para-H₂ a 300 K'               'NIST Chemistry WebBook [39]'
'l.q_perm'    20      'kW/kg'   20     35     'PC5!B8'   'Permutador: calor por massa'               'FlyZero (gestão térmica) [79], p. 7'
'l.p_serv'    2.08    'bar'     1.77   2.08   'PC2!B128' 'Tanque: pressão máxima de serviço'         'Tzoumakis et al. [13], secção 4.2'
'l.f_prova'   1.5     '-'       NaN    NaN    'PC2!B129' 'Tanque: fator de prova'                    'Tzoumakis et al. [13], secção 4.2'
'l.sig_adm'   143     'MPa'     NaN    NaN    'PC2!B130' 'Tanque: tensão admissível, alumínio 2219 soldado'     'Tzoumakis et al. [13], secção 7'
'l.m_fonte'   673.7   'kg'      NaN    NaN    'PC2!B135' 'Tanque da fonte: massa'                    'Tzoumakis et al. [13], tabela A1'
'l.p_max'     2.35    'bar'     1.45   3.5    'PC2!B183' 'Tanque: pressão máxima (absoluta)'          'Tzoumakis et al. [13], secção 4.2'
'l.rho_esp'   32      'kg/m³'   NaN    NaN    'PC2!B171' 'Tanque: densidade da espuma de poliuretano'               'Tzoumakis et al. [13], secção 4.3.3'
'l.t_chao'    10      'h'       0      10     'PC2!B172' 'Tempo entre abastecer e voar (H₂)'         'FlyZero (infraestrutura) [38], p. 45: até 10 h'
'l.passo'     0.76    'm'       NaN    NaN    'PC2!B158' 'Distância entre filas de bancos'           'Dornier 228 [35] e L 410 NG [36]'
% ------------------------------------------------------------------ PC6 · incerteza
'u.d_aer'     0.05    '-'       0.05   0.19   ''         'Variação da massa da aeronave (±)'         'Anexo A1, secção 12'
'u.d_pol'     0.1     '-'       NaN    NaN    ''         'Variação de C_D0 (±)'                      'Anexo A1, secção 12; Lawson et al. [72]'
'u.k_fav'     0.042   '-'       0.042  0.05   'PC6!B7'   'k da polar: favorável'                     'Raymer [16], eq. 12.48, alongamento de 10'
'u.k_adv'     0.0607  '-'       0.05   0.0607 'PC6!D7'   'k da polar: adverso'                       'Lawson et al. [72], tabela 10: Jetstream 31'
'u.np_fav'    0.9     '-'       0.84   0.9    'PC6!B8'   'Hélice: favorável'                         'Anexo A1, secção 7'
'u.np_adv'    0.78    '-'       0.73   0.84   'PC6!D8'   'Hélice: adverso'                           'Anexo A1, secção 7'
'u.ig_fav'    0.45    '-'       0.35   0.45   'PC6!B9'   'Índice do tanque: favorável'               'Anexo A1, secção 6'
'u.ig_adv'    0.25    '-'       0.15   0.35   'PC6!D9'   'Índice do tanque: adverso'                 'Anexo A1, secção 6'
'u.bat_fav'   600     'Wh/kg'   400    600    'PC6!B10'  'Bateria: favorável'                        'Anexo A1, secção 12'
'u.bat_adv'   300     'Wh/kg'   180    400    'PC6!D10'  'Bateria: adverso'                          'Anexo A1, secção 12'
'u.c_inst'    368     'g/kWh'   324.9  368    'PC6!D118' 'Consumo do 1900D com perdas de instalação' 'Pham et al. [82], tabela 4'
'u.prj_m'     -0.13   '-'       -0.13  -0.02  'PC6!C117' 'Projeção 2035+: kg/kW'                     'Habermann et al. [2], tabela 2'
'u.prj_c'     -0.14   '-'       -0.15  -0.07  'PC6!D117' 'Projeção 2035+: consumo'                   'Habermann et al. [2], tabela 2'
'u.ig_hoje'   0.20    '-'       0.15   0.2    'PC6!C208' 'Atual: índice do tanque'                    'McKinsey [20]: 0,15 a 0,20'
'u.ig_hoje_a' 0.15    '-'       0.15   0.2    'PC6!C209' 'Atual: índice do tanque, adverso'           'McKinsey [20]: 0,15 a 0,20'
'u.bat_hoje'  250     'Wh/kg'   180    300    'PC6!C210' 'Atual: bateria'                             'Gopalasingam et al. [86]: 180 a 300'
'u.bat_hoje_a' 180    'Wh/kg'   180    300    'PC6!C211' 'Atual: bateria, adverso'                    'Gopalasingam et al. [86]: 180 a 300'
'u.mot_hoje'  6       'kW/kg'   NaN    NaN    'PC6!C212' 'Atual: motor elétrico'                      'Pastra et al. [21], tabela IV'
'u.mot_2040'  10.8    'kW/kg'   10.8   20.4   'PC6!D212' '2040: motor elétrico'                      'Pastra et al. [21], tabela IV (conservador)'
% ------------------------------------------------------------------ PC7 · decisão
'w.massa'     0.40    '-'       0      1      'PC7!B35'  'Peso da massa'                             'Rank-sum: PC7, secção 9'
'w.energia'   0.25    '-'       0      1      'PC7!C35'  'Peso da energia'                           'Rank-sum: PC7, secção 9'
'w.trl'       0.25    '-'       0      1      'PC7!D35'  'Peso da maturidade (TRL)'                  'Rank-sum: PC7, secção 9'
'w.co2'       0.1     '-'       0      1      'PC7!E35'  'Peso do CO₂'                               'Rank-sum: PC7, secção 9'
'w.TRL_saf'   7       '-'       1      9      'PC7!B21'  'TRL da SAF (100 %)'                        'PC2, secção 6'
'w.TRL_lh2'   4       '-'       1      9      'PC7!C21'  'TRL do LH₂'                                'PC2, secção 6'
'w.TRL_hib'   5       '-'       1      9      'PC7!D21'  'TRL da híbrida'                            'PC2, secção 6'
'w.fe_saf'    13.9    'g/MJ'    13.9   47.4   'PC7!B19'  'CO₂e da SAF'                               'Peter et al. [19]; ISCC [87]'
'w.fe_lh2'    4.3     'g/MJ'    4.3    11     'PC7!C19'  'CO₂e do LH₂'                               'Peter et al. [19]'
'w.fe_hib'    13.9    'g/MJ'    13.9   47.4   'PC7!D19'  'CO₂e da híbrida'                           'Peter et al. [19]'
'w.fe_saf_p'  47.4    'g/MJ'    13.9   47.4   'PC7!B47'  'CO₂e da SAF, valor máximo'                    'Peter et al. [19]'
'w.fe_lh2_p'  11      'g/MJ'    4.3    11     'PC7!C47'  'CO₂e do LH₂, valor máximo'                    'Peter et al. [19]; ICCT [88]'
'w.h_rev'     4000    'h'       3600   4000   ''         'Horas entre revisões do motor'             'GE Catalyst [84]'
'w.n_bat'     1500    'ciclos'  NaN    NaN    ''         'Ciclos da bateria'                         'Molinaro e Fioriti [89]'
};

d = struct();
for i = 1:size(L,1)
    p = split(L{i,1}, '.');
    d.(p{1}).(p{2}) = L{i,2};
end

% Motores certificados (PC6, secção 10): nome, massa seca (kg), potência máxima (kW), consumo (g/kWh)
% Além do PT6A-67D, que é o de referência. Fichas da EASA [9] e [83]; consumo de Strack [40]
d.u.motores = {'PT6A-67F', 259.3, 1268, NaN
               'CT7-5A2',  355.2, 1294, 280
               'CT7-9B',   365.1, 1394, NaN
               'GE H85',   201.0,  634, NaN};    % do L 410 NG, de 19 lugares: brochura do fabricante [36]

% Motores da classe para validar o ciclo (PC4, linha 132): nome, potência equivalente (kW, com o jato), OPR, TIT (K), consumo na descolagem (g/kWh)
% Strack [40], tabela 2. O CT7-5 está em d.c.OPR_ref, d.c.TIT_ref e d.c.c_real; os TPE331 não têm pás arrefecidas
d.c.classe = {'TPE331-15', 1277, 10.8, 1391, 293.2
              'TPE331-11',  779, 10.6, 1369, 323.0};
% Motores só para testar a calibração (PC4, linhas 195 e 196). PW120A: SRS [111], tabelas 2.1 e 2.4, com a TIT estimada pela fonte
% CT7-5 derivado: Strack [40], tabela 2; é uma especificação prevista pelo fabricante, não um valor medido
d.c.teste = {'PW120A',         1566, 12.14, 1466,    286
             'CT7-5 derivado', 1734, 20.8,  1583.15, 0.43*608.277};

% Aviões reais de 19 lugares, representativos da classe: largura e altura da cabina (m)
% Dornier 228 e L 410 NG: brochuras dos fabricantes. 1900D: Aarons [37], p. 49
d.l.avioes = {'Dornier 228',      1.328, 1.55
              'Beechcraft 1900D', 1.37,  1.80
              'L 410 NG',         1.87,  1.65};

P = cell2table(L, 'VariableNames', {'campo','valor','unidade','minimo','maximo','celula','nome','fonte'});
k = isnan(P.minimo);  P.minimo(k) = P.valor(k);  P.maximo(k) = P.valor(k);      % não se varia
end
