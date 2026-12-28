# Projeto A1 em MATLAB

Commuter de 19 lugares: mesmos cálculos, resultados e gráficos do ficheiro `A1 Project Mission.xlsx`.

## Como correr

| Objetivo | Comando no MATLAB (com esta pasta aberta) |
|---|---|
| Resultados e os 29 gráficos | `main_A1` |
| A interface | `A1_GUI` |
| Confirmar que é igual ao Excel | `validar_excel` |
| Testes físicos ao modelo | `testes_A1` |
| Validar o ciclo com o Cantera | `validar_cantera` |
| Robustez da TIT e do OPR selecionados face a outras hipóteses | `robustez_escolha` |
| Interações entre as incertezas do ciclo e da pá | `analise_total` |

Não requer toolboxes. Testado no MATLAB R2026b.
`validar_cantera` requer adicionalmente: Cantera 3.2 no Python que o MATLAB usa (`py -m pip install cantera`).

## A interface

- **Estrutura**: cada aba apresenta o objetivo da etapa, uma figura ou um quadro e a respetiva conclusão. O detalhe está no botão `i`.
- **Verificações**, em cima: sete resultados com a cor do cumprimento. A seleção abre a etapa correspondente.
- **Abas 1 a 7**: as etapas do projeto (PC1 a PC7), pela ordem de trabalho. As setas passam à figura seguinte.
- **Explorar**: escolhe-se a etapa, o parâmetro e o valor, e a tabela mostra o efeito em todos os resultados do projeto, etapa a etapa.
  A seleção de um resultado apresenta a curva em toda a gama. As alterações são cumulativas e refletem-se nas figuras das etapas.
  "Independente" indica ausência de dependência. "Não document." indica uma dependência expectável, sem dados que a quantifiquem (`apoio/a1_lacunas.m`).
- **Ligações**: a GUI usa `a1_ligado`. No ponto de projeto, coincide com `a1_modelo` e com o Excel. Fora dele, as alterações propagam-se: TIT → ar da pá → ciclo → consumo → combustível → tanque → folga → decisão.
- **Gamas**: cada parâmetro varia apenas na gama documentada nas fontes (`apoio/a1_gamas.m`). Requisitos do enunciado, constantes, valores medidos e dados com um só valor publicado são apresentados, mas não alteráveis.
- **Parâmetros**, à esquerda: os de maior efeito na figura aberta. A lista completa de cada etapa está no menu por cima. Escreve-se com vírgula ou ponto.
- **Guardar**: guarda a figura à vista, em PNG (300 dpi) ou PDF. O número e o título ficam no nome do ficheiro.
- **Número das figuras**: o primeiro número é a etapa (Fig. 4.2 = segunda figura da PC4). É o mesmo no Excel.
- **Botão `i`**: explica a etapa, a figura ou o quadro.
- **Referências**: junto de cada parâmetro aparece só o número. A seleção da fonte apresenta a referência completa; a lista está no menu Referências. Os números são os da folha Referências do Excel.
- **Cores**: verde cumpre, amarelo cumpre com folga reduzida, vermelho não cumpre, azul alterado face à base.
- **Cores dos gráficos**: cada cor representa sempre a mesma grandeza, na interface e no Excel (SAF azul, LH₂ laranja, híbrida roxa, motor do projeto azul-ardósia, motores reais cinzento). A lista está em `apoio/a1_cores.m` e no `i` do fundo da janela.
  Os limiares do amarelo (10 % da massa, 25 K na pá, ...) são uma convenção de leitura, definida em `apoio/a1_verifica.m`, e não alteram os cálculos.
- Os textos das explicações estão em `apoio/a1_etapas.m`, `apoio/a1_info.m` e `apoio/a1_parametros.m`.
- Os quadros completos das folhas exportam-se em Ficheiro > Exportar quadros para Excel.

## Percurso dos cálculos

`a1_modelo.m` chama uma função por passo, pela ordem em que os dados são precisos:

PC1 a PC7 são as folhas 1 a 7 do Excel (PC3_varrimento é a 3.1, PC4_sens a 4.1 e PC6_fatorial a 6.1).

 Ordem | Função | Folha | Objetivo
|---|---|---|---|
| 1 | `pc1_missao` | PC1 | Potência, energia e massa disponível |
| 2 | `pc6_intervalos` | PC6, secção 1 | Valores favorável, central e adverso |
| 3 | `pc2_screening` | PC2 | Seleção preliminar das quatro arquiteturas |
| 4 | `pc3_varrimento` | PC3, secção 6 e PC3_varrimento | TIT, OPR e arrefecimento de menor consumo |
| 5 | `pc4_ciclo` | PC4 | Desempenho do ciclo |
| 5b | `pc3_termica` | PC3, secções 2-5 e 7 | Verificação térmica da pá e sensibilidade |
| 6 | `pc4_tendencias` | PC4_sens | Tendências do consumo |
| 7 | `pc4_cp_variavel` | não está no Excel | Validação da análise quente e efeito do H₂ |
| 8 | `pc3_consequencias` | PC3, secções 8 e 10 | Verificação do ar de arrefecimento e efeito no consumo |
| 9 | `pc5_integracao` | PC5 | Integração e folga total face ao Beechcraft 1900D |
| 10 | `pc1_verificacao` | PC1, linhas 80-92 | Verificação da potência instalada |
| 11 | `pc6_incerteza` | PC6 | Cenários, sensibilidade e fatorial |
| 12 | `pc6_datas` | PC6, secção 17 | Horizonte tecnológico comum |
| 13 | `verificar_tanque` | PC2, secções 10 e 12 | Resistência, evaporação e isolamento do tanque de LH₂ |
| 14 | `verificar_fuselagem` | PC2, secção 11 | Integração do tanque numa aeronave de 19 lugares |
| 15 | `verificar_helice` | PC1, linhas 104-113 | Verificação da eficiência da hélice |
| 16 | `pc7_decisao` | PC7 | Restrições, pontuação e recomendação |
| 17 | `carga_parcial` | PC4, "Carga parcial" | Consumo em carga parcial |
| 18a | `pc7_metodos` | PC7, secção 11 | Influência do método de agregação |
| 18b | `pc7_pesos` | PC7, secções 9 e 10 | Origem e limiares dos pesos |
| 19 | `pc7_multi` | PC6, secção 18 | Análise multiparamétrica da decisão |

Funções físicas usadas por várias folhas: `atmosfera`, `ciclo_turbohelice`, `pa_furos`, `tanque_lh2`, `eficiencia_tamanho`, `massa_bateria`, `gas_ideal`, `h2_saturado`, `ciclo_cp_variavel`.

## As três análises do ciclo

| Análise | Gases | Cruzeiro (g/kWh) | Descolagem (g/kWh) |
|---|---|---|---|
| Fria | cp do ar em todo o motor | 204,7 | 225,6 |
 **Quente (adotada)**  cp 1148, γ 1,333 | **223,4** | **246,7** |
| cp variável | NASA TM-4513, combustão completa | 212,5 | 232,2 |
| Cantera (validação) | GRI-Mech 3.0, equilíbrio químico | 213,1 | 232,9 |

- O cálculo próprio e o Cantera diferem 0,3 %. Sem dissociação (`validar_cantera(false)`) diferem 0,02 %.
- A análise quente apresenta um consumo 5 a 6 % superior ao do cp variável: é conservadora.
- A massa não é afetada: o balanço utiliza a massa e o consumo reais do PT6A-67D (Beechcraft 1900D).
- Com os gases do H₂, o LH₂ consome menos 3,3 % de energia do que a SAF: `d.a.f_H2 = 0,967` (PC4, B19 no Excel).

## Pastas

- `modelo/` — os cálculos do projeto.
  Os dados estão todos em `a1_dados.m`, com unidade, intervalo, célula do Excel e fonte.
- `apoio/` — apresentação: gráficos, quadros, ligação às células do Excel. Sem cálculo físico.
- `dados/referencias.json` — a lista numerada das fontes, igual à do Excel.
- `dados/folhas_excel.json` — textos e disposição das folhas, copiados do Excel na versão de 28/12/2026.
  Utilizados apenas na exportação dos quadros. Alterações posteriores aos **textos** do Excel não são refletidas. Os números são sempre calculados.

## Alterar um valor sem a GUI

```matlab
d = a1_dados();
d.c.OPR = 30;            % c = ciclo; ver os nomes em a1_dados.m
R = a1_modelo(d);
R.C.cr.c                 % consumo em cruzeiro, g/kWh
```

## Limitações

As medidas da cabina e da hélice são de aeronaves reais de 19 lugares, usados como **representativos da classe**. O Anexo não as define.

As mesmas do Excel: modelo 0D, ciclo otimista face ao CT7-5, arrefecimento apenas da pá, combustível não utilizável não incluído.
A recomendação respeita primeiro as restrições de massa e volume (central e adverso) e só depois a pontuação.

Valores muito fora dos intervalos de `a1_dados` conduzem a resultados sem validade física; a GUI avisa a vermelho.
