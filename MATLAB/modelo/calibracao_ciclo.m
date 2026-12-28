function K = calibracao_ciclo(d, R)
%CALIBRACAO_CICLO  Aproxima o consumo do ciclo ao de motores reais (folha PC4, linhas 190 a 209).
%   Método da aula 10: ajustar com alguns motores e testar com os que ficam reservados.
%   Ajuste: CT7-5 e TPE331-11. Teste: TPE331-15, PW120A e o derivado do CT7-5 (OPR 20,8).
%   O resultado estima o consumo absoluto. Não entra no balanço de massa, que usa o PT6A-67D.
cl = d.c.classe;  te = d.c.teste;
K.nome = ["GE CT7-5" "Garrett TPE331-15" "Garrett TPE331-11" "PW120A" "GE CT7-5 derivado"];
P    = [1215 cl{:,2} te{:,2}];                                 % kW
real = [d.c.c_real cl{:,5} te{:,5}];                            % g/kWh, descolagem
for i = 1:2                                                     % motores de teste: têm pás arrefecidas, como o CT7-5
    e = entradas_ciclo(d, R.M, "descolagem");  e.OPR = te{i,3};  e.TIT = te{i,4};  e.zeta = d.t.zeta;
    s = ciclo_turbohelice(e);
    K.ciclo(i,:) = [e.OPR e.npc s.T3 e.npt e.TIT e.cpg e.gg s.zar s.f s.T5 s.wt s.w s.c];
end
mod  = [R.S.fq(4:end,13)' K.ciclo(:,13)'];                      % modelo com o OPR e a TIT de cada motor
k    = real./mod;
K.P_mot = P;  K.real = real;  K.mod = mod;                      % por motor, para a GUI
K.papel = ["Ajuste" "Teste" "Ajuste" "Teste" "Teste"];
K.OPR = [d.c.OPR_ref cl{:,3} te{:,3}];  K.TIT = [d.c.TIT_ref cl{:,4} te{:,4}];
K.fixo    = k(1);                                               % um coeficiente, ajustado no CT7-5
K.declive = (k(1) - k(3))/(P(1) - P(3));                        % dois coeficientes, ajustados no CT7-5 e no TPE331-11
fator     = @(p) k(3) + K.declive*(min(p, P(1)) - P(3));        % constante acima da potência do CT7-5
K.origem  = k(3);
K.fator_de = fator;
K.desvio  = [mod./real - 1; mod*K.fixo./real - 1; mod.*fator(P)./real - 1]';     % linhas: motores
K.pior    = [max(abs(K.desvio(:,1))) max(abs(K.desvio(2:5,2))) max(abs(K.desvio([2 4 5],3)))];   % só nos pontos de teste
K.P       = R.M.P_inst/2000;  K.fator = fator(K.P);             % motor do projeto
comb      = R.C.comb + R.C.m_seg(4)*R.L.aumento;                % kg, com a carga parcial de cruzeiro
sem       = [1; R.C.to.c; R.L.c; comb];  com = sem*K.fator;
folga     = R.I.folga(1) + R.A.comb(1) - [comb comb*K.fator];
K.projeto = [sem com com./sem-1; folga folga(2)/folga(1)-1];
% Hipóteses alternativas: admissão com perdas, caixa redutora e cp variável (linhas 211 a 217)
c = [R.S.X(R.S.nome == "Admissão 0,95",22); R.S.X(R.S.nome == "Admissão πd 0,97",22); R.S.X(R.S.nome == "Caixa redutora 0,95",22); R.X.cr.c];
K.alt = [c c/R.C.cr.c-1];
end
