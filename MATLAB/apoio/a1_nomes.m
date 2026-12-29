function n = a1_nomes(codigo)
%A1_NOMES  Nome da folha do Excel de cada código usado nas notas (PC1, PC3_varrimento, ...).
C = ["PC1" "PC2" "PC3" "PC3_varrimento" "PC4" "PC4_sens" "PC4_tabela" "PC5" "PC6" "PC6_fatorial" "PC7" "PC7_riscos" "PC7_limites" "Gráficos"];
N = ["1. Missão e potência" "2. Arquiteturas" "3. Arrefecimento da pá" "3.1 Varrimento TIT e OPR" "4. Ciclo do motor" "4.1 Tendências do ciclo" "4.2 Tabela A-17" ...
     "5. Integração" "6. Incerteza" "6.1 Fatorial" "7. Decisão" "7.1 Riscos" "7.2 Limitações" "Gráficos"];
n = N(C == string(codigo));
end
