# Projeto A1: aeronave commuter de 19 lugares

Projeto Integrador de TPAA 2026/27, Universidade de Aveiro.

**Grupo**: Gustavo Saturno (111603), Rodrigo Malheiro (115320), Tulio Gonçalves (112879).

Este projeto dimensiona e compara quatro sistemas propulsivos (SAF, LH₂, híbrido e elétrico) para a missão do Anexo A1: 450 km, 4500 m, Mach 0,42 e MTOM de 8800 kg.

**Resultado:** turbo-hélice a SAF, a única arquitetura que cumpre massa e volume nos cenários central e adverso.

## 1. Executar o caso nominal

Abrir a pasta `MATLAB` no MATLAB e escrever:

```matlab
main_A1
```

O comando lê os dados, corre os cálculos da PC1 à PC7, apresenta os resultados e abre as 30 figuras. Valores esperados:

| Resultado | Valor | Folha |
|---|---|---|
| Potência instalada, dois motores | 2148 kW | PC1 |
| Limite de massa, com a margem de projeto: propulsão e energia / avião completo | 2436 / 8536 kg | PC1 |
| Metal da pá no caso adverso (limite 1200 K) | 1171 K | PC3 |
| Consumo do ciclo em cruzeiro | 210,3 g/kWh | PC4 |
| Massa de propulsão e energia: SAF / LH₂ | 1707 / 1763 kg | PC5 |
| Central, folga (massa à descolagem): SAF / LH₂ / híbrida | 729 (7807) / 673 (7863) / 508 (8028) kg | PC6 |
| Adverso, folga (massa à descolagem): SAF / LH₂ / híbrida | 232 (8304) / −265 (8801) / −79 (8615) kg | PC6 |
| Pontuação: SAF / LH₂ / híbrida | 0,922 / 0,890 / 0,844 | PC7 |

Os limites de massa são definidos com a margem de projeto, 3 % do MTOM (Anexo A1, secção 8): 8800 − 264 = 8536 kg à descolagem. A folga é a distância a esse limite.

Os mesmos cálculos estão, passo a passo, em `A1 Project Mission.xlsx`.

### Relação entre o Excel e o MATLAB

São dois cálculos independentes do mesmo modelo: partem dos mesmos dados e das mesmas equações, e nenhum lê o outro durante o cálculo. Não há ciclos de dependência.

| Sentido | O que passa | Efeito no outro |
|---|---|---|
| Excel → MATLAB | Textos das folhas e referências (`dados/`), para a interface | Só apresentação |
| MATLAB → Excel | Estudos que o Excel não faz: gases reais e Cantera (PC4, linhas 125 a 130), robustez da TIT e do OPR (PC3, secção 14), interações (PC6, secção 19) e curva de carga parcial (Fig. 4.4) | Valores fixos, assinalados nas folhas. Só um entra no balanço: a energia do LH₂ face à SAF, 0,966 (PC4, B17), que não depende de nenhum resultado do balanço |

Quando se altera um dado do projeto: alterar no Excel, alterar em `modelo/a1_dados.m`, repetir os estudos fixos e comparar os resultados.

## 2. Conteúdo do pacote

| Ficheiro ou pasta | Conteúdo |
|---|---|
| `A1 Project Mission.xlsx` | Projeto completo: folhas 1 a 7 (PC1 a PC7), folhas de apoio, riscos (7.1), limitações (7.2), gráficos, rastreabilidade das equações e referências |
| `A1_Project_Flux.canvas` e `.png` | Fluxograma dos cálculos e das decisões (o `.canvas` abre no Obsidian) |
| `Documentos/` | Relatório, caderno de decisão, declaração de IA e revisão por pares, em LaTeX e PDF |
| `Milestones/` | Plano de trabalho e apresentações entregues |
| `MATLAB/` | Os mesmos cálculos em código, com interface |
| `MATLAB/modelo/` | Cálculo físico: uma função por passo |
| `MATLAB/apoio/` | Apresentação: gráficos, quadros, textos e gamas dos parâmetros. Sem cálculo físico |
| `MATLAB/dados/` | Referências e textos das folhas, copiados do Excel |

## 3. Versões

| Programa | Versão | Necessário para |
|---|---|---|
| MATLAB | R2026b, sem toolboxes | Tudo o que está em `MATLAB/` |
| Microsoft Excel | Microsoft 365 | Abrir e recalcular a folha |
| Python e Cantera | Python 3.13 e Cantera 3.2 (`py -m pip install cantera`) | Só `validar_cantera` |

## 4. Dados, unidades e fontes

- **Dados de entrada:** todos em `modelo/a1_dados.m`. Cada linha tem valor, unidade, gama, célula do Excel, nome e fonte.
- **Unidades:** SI nos cálculos. A unidade está indicada em cada dado e em cada resultado. O consumo é apresentado em g/kWh.
- **Fontes:** `[n]` é o número na folha Referências do Excel (116 referências). A coluna "Aplicação ao projeto" indica se a fonte é da classe de 19 lugares, de potência semelhante, de uma aeronave maior ou de física geral.
- **Equações:** a origem de cada uma está na folha Rastreabilidade do Excel.
- **Símbolos:** as fórmulas do ciclo usam a notação de El-Sayed, secção 6.4.3.1. Exceção: a caixa redutora é ηgb (ηg no livro), porque ηg é o índice do tanque de LH₂. Nos textos mantêm-se os nomes do Anexo A1: TIT (T04), OPR (πc) e PCI (Q_R). No código, a correspondência está no início de `ciclo_turbohelice.m`.
- **Gamas:** a origem de cada uma está em `apoio/a1_gamas.m`. Os requisitos do enunciado, as constantes e os dados com um só valor publicado são fixos.
- **Hipóteses para 2040:** estão assinaladas na coluna "Tipo" do Excel e discutidas na PC6, secção 17.

Para alterar um dado:

```matlab
d = a1_dados();
d.c.OPR = 30;          % grupos: m missão, a arquiteturas, t térmica, c ciclo, l hidrogénio, u incerteza, w decisão
R = a1_modelo(d);
R.C.cr.c               % consumo em cruzeiro, g/kWh
```

## 5. Sequência de cálculo

`a1_modelo.m` corre todas as funções, com a ordem indicada no próprio ficheiro. Por etapa:

| Etapa | Objetivo | Funções principais |
|---|---|---|
| PC1 | Potência, energia e massa disponível | `pc1_missao`, `pc1_verificacao`, `verificar_helice` |
| PC2 | Seleção preliminar das quatro arquiteturas; tanque de LH₂ | `pc2_screening`, `verificar_tanque`, `verificar_fuselagem` |
| PC3 | Escolha de TIT, OPR e ar; temperatura da pá e revestimento | `pc3_varrimento`, `pc3_termica`, `pc3_circuito`, `pc3_consequencias` |
| PC4 | Ciclo, tendências, carga parcial e calibração | `pc4_ciclo`, `pc4_tendencias`, `pc4_cp_variavel`, `carga_parcial`, `calibracao_ciclo` |
| PC5 | Fecho de massa, volume e energia das finalistas | `pc5_integracao` |
| PC6 | Cenários, sensibilidade, valores críticos e fatorial | `pc6_intervalos`, `pc6_incerteza`, `pc6_datas`, `sensibilidade_normalizada` |
| PC7 | Admissibilidade, matriz, pesos, cenário adverso, riscos e limitações | `pc7_decisao`, `pc7_folgas`, `pc7_metodos`, `pc7_pesos`, `pc7_multi`, `pc7_riscos` |

O ciclo (`modelo/ciclo_turbohelice.m`) segue El-Sayed, secção 6.4.3.1. Os gases são tratados como ar, com um cp por zona (compressor, combustor e turbina) retirado da Tabela A-17 (`modelo/entalpia_ar.m`) às temperaturas do ciclo. O ar que arrefece a pá não recebe combustível (eq. 5.56).

A decisão tem três passos: admissibilidade no caso central, matriz de decisão entre as admissíveis e confirmação no cenário adverso.

## 6. Verificação e validação

| Evidência | Resultado | Onde está |
|---|---|---|
| Ciclo ideal, com solução exata | Eficiência térmica igual à teórica (57,5 %) | PC4, linha 64 |
| Equação de Breguet, com o mesmo consumo | Diferença de 1,6 % no combustível de cruzeiro | PC4, linha 61; PC6, secção 6 |
| Composição real dos gases (coeficientes da NASA) | Consumo 1,8 % superior em cruzeiro e 2,4 % na descolagem: o ciclo subestima o consumo | `pc4_cp_variavel`; PC4, linha 125 |
| Cantera, com a composição real dos gases | Diferença máxima de 0,4 % face ao cálculo próprio | `validar_cantera`; PC4, linha 128 |
| Cinco motores com dados publicados | Erro até 3,7 % em três dos quatro motores de teste, depois da calibração; 7,7 % no de menor potência | PC4, linhas 132 e 190 |
| Beechcraft 1900D, aeronave de 19 lugares | Combustível por km e por tonelada de MTOM: +6 % | PC6, secção 13 |

Três estudos correm à parte do caso nominal, porque demoram mais ou exigem outro programa. Usam o caso base, pelo que não acompanham os parâmetros alterados na GUI:

| Comando | Objetivo | Resultado |
|---|---|---|
| `validar_cantera` | Compara o ciclo de gases reais com o Cantera | Diferença máxima de 0,4 % no consumo |
| `robustez_escolha` | Repete a escolha de TIT e OPR com 16 hipóteses alternativas | O ponto adotado fica 1,7 a 3,2 % acima do consumo mínimo, com um motor 19 a 28 % mais pequeno (PC3, secção 14; Fig. 3.3) |
| `analise_total` | Mede as interações entre as incertezas do ciclo e da pá | 1,7 % no ciclo e 0,6 % na pá (PC6, secção 19; aba 6, quadro "Interações entre parâmetros e refinamentos") |

## 7. Interface

```matlab
A1_GUI
```

- **Verificações**, em cima: sete resultados face ao limite, no caso central e no cenário adverso. Cada célula indica a folga e, por baixo, o valor absoluto e o limite. Os limites de massa são definidos com a margem de projeto. Verde cumpre, amarelo cumpre com folga reduzida, vermelho não cumpre. Um clique abre a etapa.
- **Parâmetros**, à esquerda: valor, gama e fonte. Só variam dentro da gama documentada.
- **Abas 1 a 7**: 30 figuras e 43 quadros com os resultados de cada etapa, pela ordem do projeto. Um clique numa linha dos quadros mostra as fórmulas, as fontes e as notas.
- **Só no Excel**: cálculo passo a passo, iterações e fundamentação dos dados. O botão `i` de cada aba indica onde estão.
- **Cenários**, nas abas 3, 4, 6 e 7: um botão por cenário analisado, com o que muda, o resultado e a conclusão. O primeiro botão repõe o caso base.
- **Sensibilidade**: altera um parâmetro e mostra o efeito em todos os resultados do projeto.
- **Botão `i`**: explica a etapa, a figura, o quadro ou o cenário. **Guardar**: exporta a figura em PNG ou PDF.

No ponto de projeto, a interface dá os valores do Excel. Fora dele, a alteração propaga-se às grandezas ligadas (`modelo/a1_ligado.m`): por exemplo TIT → ar da pá → ciclo → consumo → combustível → folga → decisão.

## 8. Domínio de validade e limitações

- **Válido para:** missão A1, turbo-hélice de cerca de 1 MW por motor, cruzeiro a 4500 m e Mach 0,42, modelo 0D.
- **Ciclo otimista:** o consumo calculado é 17 % inferior ao de um motor real comparável. Por isso, o balanço de massa utiliza o consumo publicado do PT6A-67D.
- **Pá:** uma temperatura média, sem pontos quentes nem análise de tensões.
- **Não incluído:** combustível não utilizável, posição dos tanques e centro de gravidade.
- **Textos:** os números do MATLAB são sempre calculados. Os textos das folhas em `dados/` são cópias de 29/12/2026 e não acompanham alterações posteriores do Excel.

O registo completo, com efeito, limiar e forma de superar cada limitação, está na folha 7.2.

A utilização de ferramentas de IA está descrita em `Documentos/declaracao_ia`.
