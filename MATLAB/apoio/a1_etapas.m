function E = a1_etapas()
%A1_ETAPAS  Objetivo, entradas, saídas, método e limitações de cada etapa do projeto (PC1 a PC7).
%   E(k).aba (título da aba), objetivo, recebe, passa, calculo, atencao, excel (o que só está no Excel). Usado nas abas da GUI e no botão "i" de cada etapa.
persistent J
if ~isempty(J), E = J; return, end
L = {
'Missão e potência'
'Requisitos da missão: potência, energia e massa disponível'
'requisitos do Anexo A1 (alcance, altitude, Mach, carga útil, MTOM)'
'potência instalada, energia por segmento e massa disponível para propulsão e energia'
'Em cruzeiro, a sustentação iguala o peso e a tração iguala o arrasto (polar parabólica). A potência no veio é o produto do arrasto pela velocidade, dividido pela eficiência propulsiva. A subida e a descida são integradas em cinco troços de altitude. A potência instalada é verificada no topo da subida e com um motor inoperativo.'
'A potência instalada resulta da potência específica (kW/kg) de uma aeronave real de 19 lugares, e não de um cálculo de descolagem.'
'Dados e hipóteses com as fontes; subida e descida calculadas em cinco troços de altitude; lista de requisitos.'

'Arquiteturas'
'Seleção preliminar das arquiteturas face aos limites de massa e de volume'
'potência, energia e massa disponível (PC1)'
'arquiteturas finalistas: SAF e LH₂; a híbrida é avaliada só na seleção preliminar e a elétrica é excluída'
'Para cada arquitetura somam-se as massas de turbina, instalação, combustível, tanque, bateria e máquinas elétricas. A massa e o consumo específicos do motor são os do PT6A-67D. A massa do tanque de LH₂ resulta do índice gravimétrico. A bateria é dimensionada pela condição mais exigente: energia ou potência.'
'Nesta fase, a massa do LH₂ não inclui o sistema de alimentação nem o permutador, contabilizados na PC5.'
'Dados e hipóteses com as fontes; massa e volume linha a linha; evidência do TRL; propriedades do H₂ com a pressão.'

'Arrefecimento da pá'
'Verificação térmica da pá da turbina e seleção do arrefecimento'
'temperatura à entrada da turbina e condições do ciclo (PC4)'
'solução B.ii (furos retos e TBC) e fração de ar de arrefecimento'
'Balanço térmico da pá: o calor recebido do gás é igual ao calor removido pelo ar que circula nos furos. São comparadas três soluções: sem arrefecimento, furos retos, e furos retos com revestimento cerâmico (TBC). Para cada par TIT e OPR determina-se a fração mínima de ar que mantém o metal no limite, no caso adverso.'
'Existe acoplamento com a PC4: a temperatura do ciclo define o ar de arrefecimento, e este altera o ciclo. A análise abrange apenas a pá móvel da turbina de alta pressão, com temperatura média.'
'Dados e fontes; geometria da pá e coeficientes de convecção; varrimento completo, com quatro passagens por ponto (folha 3.1).'

'Ciclo do motor'
'Desempenho do ciclo termodinâmico e parâmetros dominantes'
'potência (PC1) e ar de arrefecimento (PC3)'
'consumo específico em cruzeiro e na descolagem, caudal de ar e temperaturas'
'Análise de um ciclo de turbo-hélice por estações: admissão, compressor, câmara de combustão, turbina e tubeira. O resultado é validado com três motores reais da classe, e com um modelo que inclui a composição dos gases.'
'O modelo subestima o consumo dos motores reais. Por esse motivo, o balanço de massa utiliza o consumo específico real do PT6A-67D.'
'Ciclo passo a passo, com as equações; iterações da carga parcial e casos de tendência (folha 4.1); domínio de validade.'

'Integração'
'Verificação dos requisitos das arquiteturas finalistas integradas'
'massas (PC2), limite térmico da pá (PC3) e ciclo (PC4)'
'massa, volume e energia totais das arquiteturas SAF e LH₂'
'Somam-se as parcelas das etapas anteriores. Na arquitetura LH₂ acrescentam-se o sistema de alimentação e o permutador que aquece o hidrogénio de 20 K a 300 K.'
'Modelo de dimensão zero (0D): a posição do tanque na aeronave não é definida.'
'Balanço de massa linha a linha; interfaces e penalizações de integração; condições de reabertura da híbrida e da elétrica.'

'Incerteza'
'Sensibilidade e robustez dos resultados face à incerteza dos dados'
'arquitetura integrada (PC5) e intervalos de variação documentados'
'folgas de massa nos cenários favorável, central e adverso, e parâmetros dominantes'
'A cada dado incerto atribui-se um valor favorável, um central e um adverso. A análise é feita com um parâmetro de cada vez, com todas as combinações dos extremos (fatorial) e com todos os valores adversos em simultâneo.'
'O cenário adverso reúne todos os valores desfavoráveis em simultâneo. É um caso limite, de baixa probabilidade.'
'Base de cada intervalo; valores dos varrimentos; as 128 combinações do fatorial (folha 6.1); credibilidade do modelo.'

'Decisão'
'Seleção da arquitetura: admissibilidade, matriz de decisão e cenário adverso'
'massa e energia (PC5) e verificação no cenário adverso (PC6)'
'arquitetura recomendada e condições de revisão da decisão'
'A seleção tem três passos. Primeiro, os limites de massa e de volume no caso central definem as soluções admissíveis. Depois, a matriz ordena as admissíveis em massa, energia, TRL e CO₂, com pesos obtidos pelo método rank-sum a partir da ordem de importância definida pelo grupo. Por fim, a recomendação tem de cumprir também no cenário adverso.'
'Uma pontuação superior não compensa o incumprimento de um limite. A recomendação é revista se o LH₂ cumprir o cenário adverso e a sua maturidade aumentar.'
'Fundamentação de cada critério e fontes dos métodos; critérios de classificação dos riscos e das limitações (folhas 7.1 e 7.2).'};
J = cell2struct(reshape(L, 7, []), {'aba','objetivo','recebe','passa','calculo','atencao','excel'}, 1);
E = J;
end
