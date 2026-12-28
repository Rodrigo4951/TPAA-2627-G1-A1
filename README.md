# Projeto A1 em MATLAB

Commuter de 19 lugares: mesmos cálculos, resultados e gráficos do ficheiro `A1 Project Mission.xlsx`.

## Como correr

| Quero | Escrever no MATLAB (com esta pasta aberta) |
|---|---|
| Resultados e os 29 gráficos | `main_A1` |
| A interface | `A1_GUI` |
| Confirmar que é igual ao Excel | `validar_excel` |
| Testes físicos ao modelo | `testes_A1` |
| Validar o ciclo com o Cantera | `validar_cantera` |
| Ver se a TIT e o OPR escolhidos aguentam outras hipóteses | `robustez_escolha` |
| Ver se as incertezas do ciclo e da pá interagem | `analise_total` |

Não precisa de toolboxes. Testado no MATLAB R2026b.
Só `validar_cantera` precisa de mais: Cantera 3.2 no Python que o MATLAB usa (`py -m pip install cantera`).

## A interface

- **Uma coisa de cada vez**: cada aba mostra uma pergunta, uma figura (ou um quadro) e a conclusão numa frase. O pormenor está no botão `i`.
- **Verificações**, em cima: sete resultados com a cor do cumprimento. Um clique abre a etapa respetiva.
- **Abas 1 a 7**: as etapas do projeto (PC1 a PC7), pela ordem de trabalho. As setas passam à figura seguinte.
- **Varrimento** e **Comparação**: servem para testar alterações. O varrimento usa o parâmetro escolhido à esquerda. A comparação mostra só o que mudou.
- **Parâmetros**, à esquerda: os que mais mudam a figura aberta. A lista completa de cada etapa está no menu por cima. Escreve-se com vírgula ou ponto.
- **Guardar**: guarda a figura à vista, em PNG (300 dpi) ou PDF. O número e o título ficam no nome do ficheiro.
- **Número das figuras**: o primeiro número é a etapa (Fig. 4.2 = segunda figura da PC4). É o mesmo no Excel.
- **Botão `i`**: explica a etapa, a figura ou o quadro.
- **Referências**: junto de cada parâmetro aparece só o número. Clicar na fonte mostra a referência completa; a lista está no menu Referências. Os números são os da folha Referências do Excel.
- **Cores**: verde cumpre, amarelo cumpre com folga curta, vermelho não cumpre, azul alterado face à base.
- **Cores dos gráficos**: a mesma cor quer dizer sempre o mesmo, na interface e no Excel (SAF azul, LH₂ laranja, híbrida roxa, o nosso motor azul-ardósia, motores reais cinzento). A lista está em `apoio/a1_cores.m` e no `i` do fundo da janela.
  As margens do amarelo (10 % da massa, 25 K na pá, ...) são só uma ajuda de leitura: estão em `apoio/a1_verifica.m` e não mudam os cálculos.
- Os textos das explicações estão em `apoio/a1_etapas.m`, `apoio/a1_info.m` e `apoio/a1_parametros.m`.
- Os quadros completos das folhas exportam-se em Ficheiro > Exportar quadros para Excel.

## Percurso dos cálculos

`a1_modelo.m` chama uma função por passo, pela ordem em que os dados são precisos:

PC1 a PC7 são as folhas 1 a 7 do Excel (PC3_varrimento é a 3.1, PC4_sens a 4.1 e PC6_fatorial a 6.1).

| Ordem | Função | Folha | Pergunta |
|---|---|---|---|
| 1 | `pc1_missao` | PC1 | Que potência, que energia, quanta massa sobra? |
| 2 | `pc6_intervalos` | PC6 §1 | Valores favorável, central e adverso |
| 3 | `pc2_screening` | PC2 | Quais das quatro arquiteturas cabem? |
| 4 | `pc3_varrimento` | PC3 §6 e PC3_varrimento | Que TIT, OPR e arrefecimento gastam menos? |
| 5 | `pc4_ciclo` | PC4 | Como se comporta o motor? |
| 5b | `pc3_termica` | PC3 §2-5 e §7 | Os furos retos arrefecem a pá? E se um dado mudar? |
| 6 | `pc4_tendencias` | PC4_sens | O que muda o consumo? |
| 7 | `pc4_cp_variavel` | não está no Excel | A análise quente é boa? E com H₂? |
| 8 | `pc3_consequencias` | PC3 §8 e §10 | O ar usado é realista? Quanto custa? |
| 9 | `pc5_integracao` | PC5 | Com tudo somado, cabe? |
| 10 | `pc1_verificacao` | PC1, linhas 80-92 | A potência chega em todas as condições? |
| 11 | `pc6_incerteza` | PC6 | E se estivermos enganados? |
| 12 | `pc6_datas` | PC6 §17 | E com a mesma data para todas? |
| 13 | `verificar_tanque` | PC2 §10 e §12 | O tanque de LH₂ aguenta? Quanto evapora? Que isolamento usar? |
| 14 | `verificar_fuselagem` | PC2 §11 | O tanque cabe num avião de 19 lugares? |
| 15 | `verificar_helice` | PC1, linhas 104-113 | A eficiência da hélice é possível? |
| 16 | `pc7_decisao` | PC7 | Que arquitetura se recomenda? |
| 17 | `carga_parcial` | PC4, "Carga parcial" | E quando o cruzeiro não pede a potência toda? |
| 18a | `pc7_metodos` | PC7 §11 | A escolha depende da forma de pontuar? |
| 18b | `pc7_pesos` | PC7 §9 e §10 | De onde vêm os pesos e até onde podem ir? |
| 19 | `pc7_multi` | PC6 §18 | E com tudo a variar ao mesmo tempo? |

Funções físicas usadas por várias folhas: `atmosfera`, `ciclo_turbohelice`, `pa_furos`, `tanque_lh2`, `eficiencia_tamanho`, `massa_bateria`, `gas_ideal`, `h2_saturado`, `ciclo_cp_variavel`.

## As três análises do ciclo

| Análise | Gases | Cruzeiro (g/kWh) | Descolagem (g/kWh) |
|---|---|---|---|
| Fria | cp do ar em todo o motor | 204,7 | 225,6 |
| **Quente (a do projeto)** | cp 1148, γ 1,333 | **223,4** | **246,7** |
| cp variável | NASA TM-4513, combustão completa | 212,5 | 232,2 |
| Cantera (validação) | GRI-Mech 3.0, equilíbrio químico | 213,1 | 232,9 |

- O cálculo próprio e o Cantera diferem 0,3 %. Sem dissociação (`validar_cantera(false)`) diferem 0,02 %.
- A análise quente gasta 5 a 6 % a mais do que o cp variável: está do lado prudente.
- Nada disto muda a massa: o orçamento usa a massa e o consumo reais do PT6A-67D (Beechcraft 1900D).
- Com os gases do H₂, o LH₂ gasta menos 3,3 % de energia do que a SAF: `d.a.f_H2 = 0,967` (PC4, B19 no Excel).

## Pastas

- `modelo/` — os cálculos. **É esta a parte que é preciso saber explicar.**
  Os dados estão todos em `a1_dados.m`, com unidade, intervalo, célula do Excel e fonte.
- `apoio/` — só apresentação: gráficos, quadros, ligação às células do Excel. Não tem física.
- `dados/referencias.json` — a lista numerada das fontes, igual à do Excel.
- `dados/folhas_excel.json` — textos e disposição das folhas, copiados do Excel na versão de 28/12/2026.
  Só servem para exportar os quadros. Se os **textos** do Excel mudarem, a exportação continua com os antigos. Os números são sempre calculados.

## Mudar um valor sem a GUI

```matlab
d = a1_dados();
d.c.OPR = 30;            % c = ciclo; ver os nomes em a1_dados.m
R = a1_modelo(d);
R.C.cr.c                 % consumo em cruzeiro, g/kWh
```

## Limitações

As medidas da cabina e da hélice são de aviões reais de 19 lugares, usados como **representativos da classe**. O Anexo não as dá.

As mesmas do Excel: modelo 0D, ciclo otimista face ao CT7-5, arrefecimento só da pá, combustível não utilizável não incluído.
As frases de conclusão escritas à mão no Excel não mudam com os parâmetros. Vale a recomendação da aba Decisão da GUI.

Valores muito fora dos intervalos de `a1_dados` dão números sem validade física; a GUI avisa a vermelho.
