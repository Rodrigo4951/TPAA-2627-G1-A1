function W = pc7_decisao(d, M, A, I, U)
%PC7_DECISAO  Que arquitetura se recomenda, e o que faria mudar? (folha PC7)
%   Vetores na ordem [SAF, LH₂, híbrida].
w = d.w;  m = d.m;
W.nomes = ["SAF" "LH₂" "Híbrida"];

%% 1 e 2. Objetivos físicos e Pareto (menor é melhor)
W.massa  = [I.total A.total(3:4)];                              % inclui a elétrica, só para a admissibilidade
W.volume = [I.volume A.volume(3:4)];
W.admissivel = repmat("Excluída", 1, 4);
W.admissivel(W.massa <= M.m_proj & W.volume <= m.V_lim) = "Admissível";
W.adverso = U.cumpre(:,3)';
W.m_desc = [I.m_desc A.m_desc(3)];                              % kg
W.E_in   = [I.E_in A.E_in(3)];                                  % MJ
W.FE     = [w.fe_saf w.fe_lh2 w.fe_hib];                        % g CO₂e/MJ
W.CO2    = W.E_in.*W.FE/1000;                                   % kg por missão: só informação e Pareto
W.TRL    = [w.TRL_saf w.TRL_lh2 w.TRL_hib];
W.pareto_E   = dominada(W.m_desc, W.E_in);
W.pareto_CO2 = dominada(W.m_desc, W.CO2);

%% 4. Matriz de decisão, para as admissíveis no caso central: nota = melhor / valor (TRL: valor / melhor). Hwang e Yoon [97], eqs. 2.2, 2.4 e 3.24
%   O CO₂ entra pela intensidade carbónica do combustível (g/MJ). O total da missão repetia a energia.
W.nota = [min(W.m_desc)./W.m_desc; min(W.E_in)./W.E_in; W.TRL/max(W.TRL); min(W.FE)./W.FE];
p = [w.massa w.energia w.trl w.co2];
h_voo  = sum(M.t(1:5))/3600;                                    % h por voo
W.voos = w.h_rev/h_voo;                                         % voos entre revisões do motor
pri = @(j, x) prioridade(p, j, x);
W.pesos = [p
           [0.8*p(1) p(2:4)]/(0.8*p(1) + sum(p(2:4)))
           [1.2*p(1) p(2:4)]/(1.2*p(1) + sum(p(2:4)))
           pri(1, 0.6); pri(3, 0.6); pri(4, 0.6)
           pri(2, 0)
           0.9*p];
W.cenarios = ["Base" "Massa × 0,8" "Massa × 1,2" "Prioridade à massa" "Prioridade à maturidade" ...
              "Prioridade à sustentabilidade" "Sem o critério da energia" "Com 10 % para a durabilidade"];
W.pont = W.pesos*W.nota;
W.pont(8,:) = 0.9*W.pont(1,:) + 0.1*[1 1 min(1, w.n_bat/W.voos)];
[~, im] = max(W.pont, [], 2);
W.melhor = W.nomes(im)';

%% Escolha em três passos: admissíveis no central, pontuação e confirmação no cenário adverso (aula S11, diapositivos 22 a 26)
W.elegivel = W.admissivel(1:3) == "Admissível" & W.adverso == "Cumpre";
q = W.pont(1,:);  q(~W.elegivel) = -inf;  [x, ie] = max(q);
W.escolha = "Nenhuma";  if x > -inf, W.escolha = W.nomes(ie); end

%% Peso do CO₂ a partir do qual o LH₂ passa à frente (restantes pesos na mesma proporção)
W.limiar = @(difnota, trl) limiar_co2(p, W.nota, difnota, trl/max(W.TRL));
W.peso_troca = W.limiar(W.nota(4,2) - W.nota(4,1), W.TRL(2));
FE = [w.fe_saf w.fe_lh2; w.fe_saf_p w.fe_lh2_p; w.fe_saf w.fe_lh2_p; w.fe_saf_p w.fe_lh2];
for i = 1:4
    n = min(FE(i,:))./FE(i,:);                                  % a híbrida usa o mesmo fator da SAF
    W.co2_int(i,:) = [FE(i,:) n W.limiar(n(2)-n(1), W.TRL(2))];
end
W.trl_x      = [4 5 6 7];
W.trl_limiar = arrayfun(@(x) W.limiar(W.nota(4,2) - W.nota(4,1), x), W.trl_x);
W.trl_vence  = repmat("SAF", 1, 4);  W.trl_vence(p(4) >= W.trl_limiar) = "LH₂";
W.TRL_min    = W.TRL(2) + (W.pont(1,1) - W.pont(1,2))/(p(3)/max(W.TRL));
end

function t = dominada(x, y)
% Uma solução é dominada se outra for melhor ou igual nas duas e estritamente melhor numa
n = numel(x);  t = repmat("Não dominada", 1, n);
for i = 1:n
    if any(x <= x(i) & y <= y(i) & (x < x(i) | y < y(i))), t(i) = "Dominada"; end
end
end

function q = prioridade(p, j, x)
% Dá o peso x ao critério j e encolhe os outros na mesma proporção
if p(j) > 1 - 1e-9, q = (1-x)*ones(size(p))/(numel(p)-1);      % os outros estão a zero: repartem por igual
else, q = (1-x)*p/(1-p(j)); end
q(j) = x;
end

function w = limiar_co2(p, nota, dif, nTRL)
% Iguala as pontuações: (1−w)·ΔS = w·Δnota do CO₂
dS = (p(1)*(nota(1,1)-nota(1,2)) + p(2)*(nota(2,1)-nota(2,2)) + p(3)*(nota(3,1)-nTRL))/(1-p(4));
w  = dS/(dS + dif);
end
