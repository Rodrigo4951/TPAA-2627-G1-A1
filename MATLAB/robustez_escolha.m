function T = robustez_escolha()
%ROBUSTEZ_ESCOLHA  A TIT e o OPR escolhidos continuam bons se as hipóteses mudarem? (folha PC3, secção 14)
%   Repete o varrimento mudando uma hipótese de cada vez e mede quanto gasta a mais o ponto do projeto.
pasta = fileparts(mfilename('fullpath'));
addpath(pasta, fullfile(pasta,'modelo'), fullfile(pasta,'apoio'));
R = a1_modelo();  d0 = R.d;  M = R.M;
L = {'Base'                                 'c.Va'        d0.c.Va
     'Velocidade axial 120 m/s'             'c.Va'        120
     'Velocidade axial 200 m/s'             'c.Va'        200
     'Cubo/ponta 0,85'                      'c.rc'        0.85
     'Cubo/ponta 0,92'                      'c.rc'        0.92
     'Perfil de temperatura 5 %'            't.perfil'    0.05
     'Perfil de temperatura 15 %'           't.perfil'    0.15
     'Erro da convecção 15 %'               't.erro_h'    0.15
     'Erro da convecção 35 %'               't.erro_h'    0.35
     'Furos de 1 mm'                        't.d_furo'    0.001
     '8 furos'                              't.n_furos'   8
     '12 furos'                             't.n_furos'   12
     'Metal a 1150 K'                       't.T_lim'     1150
     'Metal a 1250 K'                       't.T_lim'     1250
     'Eficiência da turbina 0,87'           'c.npt'       0.87
     'TBC de 0,10 mm'                       't.t_tbc'     1e-4
     'TBC de 0,20 mm'                       't.t_tbc'     2e-4};
for i = 1:size(L,1)
    d = d0;  p = split(string(L{i,2}), '.');  d.(p(1)).(p(2)) = L{i,3};
    B = pc3_varrimento(d, M);  k = B.base20;
    x(i,:) = [B.melhor(3,1:2) B.Bii.zeta(k) B.Bii.c(k) 100*(B.Bii.c(k)/B.melhor(3,4) - 1) 100*(B.Bii.ar(k)/B.melhor(3,6) - 1) 100*([B.melhor(1,4) B.melhor(1,6)]./[B.Bii.c(k) B.Bii.ar(k)] - 1)]; %#ok<AGROW>
end
T = [table(string(L(:,1)), 'VariableNames', {'hipotese'}) ...
     array2table(x, 'VariableNames', {'melhor_TIT','melhor_OPR','ar_no_projeto','c_no_projeto','a_mais_pct','motor_pct','A_consumo_pct','A_motor_pct'})];
disp(T);
fprintf('O ponto do projeto gasta no máximo mais %.1f %% do que o melhor de cada caso.\n', max(T.a_mais_pct));
fprintf('Face à solução sem arrefecimento: consumo %+.1f a %+.1f %%, motor maior %+.0f a %+.0f %%.\n', min(T.A_consumo_pct), max(T.A_consumo_pct), min(T.A_motor_pct), max(T.A_motor_pct));

%% A escolha da TIT e do OPR muda se o cruzeiro for feito em carga parcial?
c = nan(5, 7);
for s = ["Bii" "A"]
    B = R.B.(s);  y = zeros(size(B.TIT));
    for i = 1:numel(y)
        e = entradas_ciclo(d0, M, "cruzeiro");    e.TIT = B.TIT(i);  e.OPR = B.OPR(i);  e.npc = B.npc(i);  e.zeta = B.zeta(i);
        t = entradas_ciclo(d0, M, "descolagem");  t.TIT = B.TIT(i);  t.OPR = B.OPR(i);  t.npc = B.npc(i);  t.zeta = B.zeta(i);
        a = ciclo_turbohelice(e);  b = ciclo_turbohelice(t);
        disponivel = M.P_inst*a.p2/b.p2*sqrt(b.T2/a.T2)*a.w/b.w;
        y(i) = carga_parcial(e, M.P_cr/disponivel).c;
    end
    if s == "Bii", c = reshape(y, 5, 7)'; else, cA = min(y); end
end
[cm, k] = min(c(:));  [i, j] = ind2sub(size(c), k);
fprintf('\nConsumo em cruzeiro com cada motor à carga pedida (g/kWh), B.ii\n');
disp(array2table(round(c,1), 'VariableNames', "OPR " + R.B.OPR, 'RowNames', R.B.TIT + " K"));
fprintf('Melhor ponto: %.0f K e OPR %.0f, com %.1f g/kWh. Sem arrefecimento: +%.1f %%.\n', R.B.TIT(i), R.B.OPR(j), cm, 100*(cA/cm-1));

%% A escolha da TIT e do OPR muda com a composição real dos gases? (mesmo ar e mesma eficiência em cada ponto)
B = R.B.Bii;  y = zeros(size(B.TIT));
for i = 1:numel(y)
    e = entradas_ciclo(d0, M, "cruzeiro");  e.TIT = B.TIT(i);  e.OPR = B.OPR(i);  e.npc = B.npc(i);
    y(i) = ciclo_cp_variavel(e, "SAF", @(T3) B.zeta(i)).c;
end
[ym, k] = min(y);  p = R.B.base20;
fprintf('\nGases reais: melhor ponto a %.0f K e OPR %.0f, com %.1f g/kWh. Ponto do projeto: %.1f g/kWh (%+.1f %%).\n', B.TIT(k), B.OPR(k), ym, y(p), 100*(y(p)/ym-1));
fprintf('Diferença entre o ciclo adotado e o dos gases reais nas %d combinações: %.1f a %.1f %%.\n', numel(y), 100*min(B.c./y-1), 100*max(B.c./y-1));
if nargout == 0, clear T, end
end
