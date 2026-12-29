# Documentos do Projeto Integrador A1

| Pasta | Documento | Estado |
|---|---|---|
| `relatorio` | Relatório, até 15 páginas de corpo principal | Estrutura, quadros, equações e figuras. Falta o texto do grupo |
| `caderno` | Caderno de decisão | Completo. Faltam nomes, datas e rotação de tarefas |
| `declaracao_ia` | Declaração de utilização de IA | Rascunho a confirmar pelo grupo |
| `revisao_pares` | Crítica a outra equipa e resposta | Modelo por preencher |
| `comum` | Classe `tpaa.cls`, logótipo e referências | Partilhado por todos |

**Compilar:** na pasta do documento, `latexmk -pdf nome.tex` (pdfLaTeX e Biber). No Overleaf, enviar a pasta `Documentos` inteira e escolher o ficheiro principal.

**Escrever o relatório:** cada secção está num ficheiro de `relatorio/seccoes`. Substituir cada `\escrever{...}` pelo texto. No fim, trocar `\orientacoestrue` por `\orientacoesfalse` em `relatorio.tex`: desaparecem as caixas de orientação e o número de páginas passa a ser o real.

**Citar:** `\cite{p9}` dá [9]. O número é o da folha Referências do Excel.

**Figuras:** `gerar_figuras.m`, na pasta `relatorio`, volta a criá-las a partir do modelo MATLAB.
