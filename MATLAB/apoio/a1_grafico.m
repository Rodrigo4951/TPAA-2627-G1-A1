function info = a1_grafico(ax, n, R)
%A1_GRAFICO  Desenha o gráfico n nos eixos ax, com os resultados R de a1_modelo.
%   nomes = a1_grafico()          -> títulos dos gráficos
%   info  = a1_grafico(ax, n, R)  -> info.num (número da figura), info.titulo, info.resultado (o essencial) e info.leitura (o pormenor)
%   Os títulos e as explicações estão em a1_info; as cores, em a1_cores.
I = a1_info();
if nargin == 0, info = string({I.titulo}'); return, end

M = R.M; A = R.A; T = R.T; C = R.C; S = R.S; U = R.U; W = R.W; d = R.d;
cor = a1_cores();  tinta = cor.tinta;  bo = cor.bordo;  arq = [cor.saf; cor.lh2; cor.hib];
f0 = @(x) sprintf('%.0f', x);
vg = @(x, k) strrep(sprintf('%.*f', k, x), '.', ',');           % vírgula decimal

cla(ax, 'reset');  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
ax.FontName = 'Arial';  ax.FontSize = 11;  ax.GridColor = [.45 .45 .45];  ax.GridAlpha = 0.35;  ax.GridLineStyle = ':';
ax.XColor = tinta;  ax.YColor = tinta;  ax.Color = 'w';  ax.TickDir = 'in';  ax.LineWidth = 0.75;

switch n
    case 1
        colunas(M.nomes, M.P/1000, 'Potência no veio (kW)');
        [~, i] = max(M.P);
        L = M.nomes(i) + " define a potência instalada: " + f0(M.P_inst/1000) + " kW." + "|Corresponde a " + vg(M.P_inst/M.P_cr,1) + " vezes a potência de cruzeiro.";
    case 2
        colunas(M.nomes, M.E, 'Energia no veio (MJ)');
        L = "Cruzeiro e reserva representam " + f0(100*(M.E(4)+M.E(6))/M.E_tot) + " % da energia.|A descolagem, que define a potência do motor, representa " + f0(100*M.E(2)/M.E_tot) + " %.";
    case 3
        b = bar(ax, 1:4, [A.turb; A.inst; A.comb; A.tanque; A.bat; A.mot+A.elet]', 0.6, 'stacked', 'EdgeColor', bo);
        cc = [cor.real; cor.inst; cor.motor; cor.tanque; cor.bat; cor.elet];
        for i = 1:6, b(i).FaceColor = cc(i,:); end
        yl = yline(ax, M.m_proj, '--', 'Color', cor.lim, 'LineWidth', 2);
        categorias(A.nomes);  ylabel(ax, 'Massa (kg)');  ylim(ax, [0 1.1*max(A.total)]);  faixas(M.m_proj, -1, 0.1*M.m_proj);
        rotulo(1:4, A.total, string(round(A.total)));
        legend(ax, [b yl], {'Turbina','Hélices, nacelas e instalação','Combustível','Tanque de LH₂','Bateria','Motores elétricos e eletrónica','Limite'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Cumprem o limite de " + f0(M.m_proj) + " kg: " + join([A.nomes(A.total <= M.m_proj) repmat("nenhuma", 1, ~any(A.total <= M.m_proj))], ", ") + ".|A massa da elétrica é " + vg(A.total(4)/M.m_proj,1) + " vezes o limite, devido à bateria.";
    case 4
        colunas(T.nomes, T.phi, 'Eficácia de arrefecimento φ', '%.2f');  b = findobj(ax, 'Type', 'Bar');  b.FaceColor = 'flat';  b.CData = [cor.motor_cc; cor.motor_c; cor.motor];
        h = yline(ax, T.phi_min(2), '--', 'Mínima necessária', 'Color', cor.lim, 'LineWidth', 2, 'LabelHorizontalAlignment', 'left'); h.FontSize = 11;
        ylim(ax, [0 1]);  faixas(T.phi_min(2), 1, 0.05);
        ok = T.nomes(T.cumpre == "Cumpre");  if isempty(ok), ok = "nenhuma"; end
        L = "Solução adotada, B.ii: metal a " + f0(T.Tm_adv(3)) + " K no caso adverso (limite " + f0(d.t.T_lim) + " K).|A eficácia mínima é " + vg(T.phi_min(2),2) + ". Soluções que cumprem com os valores centrais: " + join(ok, ", ") + ".";
    case 5
        O = S.tam(6:10,1);
        fixo = arrayfun(@(k) S.X(S.nome==k,22), "OPR "+O);
        lig  = arrayfun(@(k) S.X(S.nome==k,22), "OPR "+O+", ηpc do tamanho");
        h(1) = linha(O, fixo, cor.motor, 'o');  h(2) = linha(O, lig, cor.motor_c, 's');
        no = min(max(d.c.OPR,15),35);  ef = S.tam(6:10,11);         % eficiência estimada em cada OPR
        cp = [C.cr.c, interp1(O, lig, no)];  n1 = strrep(sprintf('%.2f', d.c.npc), '.', ',');  n2 = strrep(sprintf('%.2f', interp1(O, ef, no)), '.', ',');
        h(3) = plot(ax, d.c.OPR*[1 1], cp, 'd', 'LineStyle', 'none', 'MarkerSize', 12, 'MarkerFaceColor', tinta, 'MarkerEdgeColor', bo);
        g = 0.045*(max(lig) - min(fixo));                        % afasta o número do ponto
        rotulo(O', fixo'+g, strrep(compose("%.1f", fixo'), '.', ','));  rotulo(O', lig'+g, strrep(compose("%.1f", lig'), '.', ','));
        xlabel(ax, 'Razão de pressões global (OPR)');  ylabel(ax, 'Consumo em cruzeiro (g/kWh)');  xlim(ax, [12 38]);  ylim(ax, [min(fixo)-4, max(lig)+14]);
        legend(ax, h, {"Eficiência do compressor fixa: " + n1, "Eficiência em função da altura das pás: " + n2 + " a OPR " + f0(no), 'Ponto de projeto'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        [cm, i] = min(lig);
        L = "Consumo mínimo em OPR " + O(i) + ": " + vg(cm,1) + " g/kWh.|Os losangos representam o mesmo ponto de projeto: " + vg(cp(1),1) + " g/kWh com a eficiência publicada (" + n1 + ", usada no ciclo) e " + vg(cp(2),1) + " com a eficiência correspondente à altura das pás (" + n2 + "). O OPR é selecionado pela segunda curva.";
    case 6
        x = [S.fq(1,13) C.to.c S.fq(4,13) d.c.c_real];
        b = barh(ax, 1:4, x, 0.6, 'FaceColor', 'flat', 'EdgeColor', bo);  b.CData = [cor.motor_c; cor.motor; cor.motor_cc; cor.real];
        ax.YDir = 'reverse';  yticks(ax, 1:4);  yticklabels(ax, {'Ar frio','Tabela A-17 (adotada)','Modelo com dados do CT7-5','CT7-5 real'});
        text(ax, x+3, 1:4, strrep(compose("%.1f", x), '.', ','), 'FontSize', 11, 'Color', tinta);  xlabel(ax, 'Consumo na descolagem (g/kWh)');  xlim(ax, [0 1.15*max(x)]);
        L = "Consumo do ciclo " + f0(-100*C.d_real) + " % inferior ao do CT7-5 real.|Com os dados do CT7-5, a diferença é de " + f0(-100*S.d_ref) + " % e corresponde ao erro do modelo.";
    case 7
        g = U.reta;  xx = [450 1600];
        h(1) = plot(ax, g.P, g.m, 'o', 'MarkerSize', 9, 'MarkerFaceColor', cor.real, 'MarkerEdgeColor', bo);
        h(2) = plot(ax, xx, polyval(g.coef, xx), '--', 'Color', cor.real, 'LineWidth', 1.5);
        h(3) = plot(ax, g.P_nosso, g.m_nosso, 'd', 'MarkerSize', 11, 'MarkerFaceColor', tinta, 'MarkerEdgeColor', bo);
        dx = [20 20 -20 20 20];  al = {'left','left','right','left','left'};  j = g.nomes == "GE H85";  dx(j) = -20;  al{j} = 'right';      % à esquerda, para não cruzar a reta
        for i = 1:5, text(ax, g.P(i)+dx(i), g.m(i), g.nomes(i), 'FontSize', 10, 'HorizontalAlignment', al{i}, 'Color', tinta); end
        text(ax, 1000, 170, "massa = " + vg(g.coef(2),1) + " + " + vg(g.coef(1),4) + "·P     R² = " + vg(g.R2,2), 'FontSize', 11, 'Color', [.35 .35 .35]);
        xlabel(ax, 'Potência máxima (kW)');  ylabel(ax, 'Massa seca (kg)');  ylim(ax, [140 440]);  xlim(ax, xx);
        legend(ax, h, {'Motores da classe','Regressão linear','Motor do projeto'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Motor do projeto: " + f0(g.m_nosso) + " kg. Regressão: " + f0(g.m_reta) + " kg (" + strrep(sprintf('%+.1f', 100*g.dif), '.', ',') + " %).|Para " + f0(g.P_nosso) + " kW por motor.";
        L = L + " No cenário adverso, a SAF admite um motor até " + f0(100*U.crit.kgkW) + " % mais pesado.";
    case 8
        b = bar(ax, 1:3, U.folga', 0.8, 'EdgeColor', bo);
        for i = 1:3
            b(i).FaceColor = arq(i,:);
            rotulo(b(i).XEndPoints, U.folga(i,:), string(round(U.folga(i,:))));
        end
        categorias(["Favorável" "Central" "Adverso"]);  ylabel(ax, 'Folga de massa (kg)');  yline(ax, 0, 'Color', tinta);  ys = yline(ax, -R.P.margem, '--', 'Color', tinta, 'LineWidth', 1.5);
        ylim(ax, [min([0; 1.2*U.folga(:)]) 1.12*max(U.folga(:))]);  faixas(0, 1, 0.1*M.m_proj);
        legend(ax, [b ys], [W.nomes "Limite sem margem (MTOM)"], 'Location', 'northeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Folga no adverso: SAF " + f0(U.folga(1,3)) + " kg, LH₂ " + f0(U.folga(2,3)) + " kg, híbrida " + f0(U.folga(3,3)) + " kg.|Massa à descolagem: " + f0(U.m_real(1,3)) + ", " + f0(U.m_real(2,3)) + " e " + f0(U.m_real(3,3)) + " kg. Limite, com a margem de projeto: " + f0(U.m_lim) + " kg.";
    case 9
        F = U.fat;
        h(2) = scatter(ax, F.prev(:,2), F.lh2, 34, cor.lh2, 'filled', 'MarkerEdgeColor', bo);
        h(1) = scatter(ax, F.prev(:,1), F.saf, 34, cor.saf, 'filled', 'MarkerEdgeColor', bo);
        z = [min([F.prev(:); F.saf; F.lh2]) max([F.prev(:); F.saf; F.lh2])];
        h(3) = plot(ax, z, z, '--', 'Color', cor.real, 'LineWidth', 1.5);  yline(ax, 0, 'Color', cor.lim);
        xlim(ax, z + [-.04 .04]*diff(z));  ylim(ax, z + [-.04 .04]*diff(z));  faixas(0, 1, 0.1*M.m_proj);
        xlabel(ax, 'Folga prevista pela regressão (kg)');  ylabel(ax, 'Folga calculada (kg)');
        legend(ax, h, {'SAF','LH₂','Previsto = calculado'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Combinações que não cumprem: " + F.falham(1) + " de 64 na SAF e " + F.falham(2) + " de 128 no LH₂.|A regressão linear reproduz o modelo (R² = " + vg(F.R2(1),3) + " e " + vg(F.R2(2),3) + "): efeitos aditivos.";
    case 10
        F = U.fat;  [~, o] = sort(max(F.peso, [], 2));
        b = barh(ax, 1:7, 100*F.peso(o,:), 0.8, 'EdgeColor', bo);  b(1).FaceColor = cor.saf;  b(2).FaceColor = cor.lh2;
        for i = 1:2, text(ax, b(i).YEndPoints + 0.7, b(i).XEndPoints, f_pct(F.peso(o,i)), 'FontSize', 10, 'Color', tinta); end
        yticks(ax, 1:7);  yticklabels(ax, strrep(F.nomes(o), '_', '\_'));  xlabel(ax, 'Contribuição para a variação da folga (%)');  xlim(ax, [0 1.12*100*max(F.peso(:))]);
        legend(ax, b, {'SAF','LH₂'}, 'Location', 'southeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        [p1, i1] = max(F.peso(:,1));  [p2, i2] = max(F.peso(:,2));
        L = "SAF: " + F.nomes(i1) + " (" + f0(100*p1) + " %). LH₂: " + F.nomes(i2) + " (" + f0(100*p2) + " %).|Parâmetros com maior contribuição para a variação da folga.";
    case 11
        x = (W.pesos(1,:)'.*W.nota)';
        b = bar(ax, 1:3, x, 0.6, 'stacked', 'EdgeColor', bo);  cc = [cor.real; cor.motor; cor.trl; cor.co2];  tc = [tinta; 1 1 1; tinta; 1 1 1];
        for i = 1:4
            b(i).FaceColor = cc(i,:);
            text(ax, 1:3, b(i).YEndPoints - x(:,i)'/2, strrep(compose("%.3f", x(:,i)'), '.', ','), 'HorizontalAlignment', 'center', 'FontSize', 10, 'Color', tc(i,:));
        end
        rotulo(1:3, W.pont(1,:), strrep(compose("%.3f", W.pont(1,:)), '.', ','));
        categorias(W.nomes);  ylabel(ax, 'Pontuação');  ylim(ax, [0 1.15]);
        legend(ax, b, {'Massa','Energia','TRL','CO₂'}, 'Location', 'eastoutside', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Arquitetura recomendada: " + W.escolha + ".|Pontuação: SAF " + vg(W.pont(1,1),3) + ", LH₂ " + vg(W.pont(1,2),3) + ", híbrida " + vg(W.pont(1,3),3) + ".";
    case 12
        p = W.pesos(1,:);  x = linspace(0, 0.6, 61)';
        s = (1-x)*(p(1:3)*W.nota(1:3,:))/(1-p(4)) + x*W.nota(4,:);
        for i = 1:3, h(i) = plot(ax, 100*x, s(:,i), 'Color', arq(i,:), 'LineWidth', 2.2); end
        h(4) = xline(ax, 100*p(4), ':', 'Color', tinta, 'LineWidth', 1.5);
        w0 = W.peso_troca;
        if w0 > 0 && w0 < 0.6
            y0 = (1-w0)*(p(1:3)*W.nota(1:3,1))/(1-p(4)) + w0*W.nota(4,1);
            plot(ax, 100*w0, y0, 'o', 'MarkerSize', 10, 'MarkerFaceColor', tinta, 'MarkerEdgeColor', bo);
            text(ax, 100*w0, y0+0.02, f_pct(w0), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11);
        end
        xlabel(ax, 'Peso do CO₂ na decisão (%)');  ylabel(ax, 'Pontuação');  ylim(ax, [min(0.5, min(s(:))) 1.02]);
        legend(ax, h, {'SAF','LH₂','Híbrida','Peso usado'}, 'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Pontuações iguais de SAF e LH₂ para um peso do CO₂ de " + f0(100*w0) + " %.|Peso adotado: " + f0(100*p(4)) + " %. Acima da igualdade, o LH₂ tem maior pontuação.";
    case 13, tornado(U.oat_saf, U.oat_saf_nome, 'Variação da folga (kg)', true);   L = "Maior efeito: " + maior(U.oat_saf, U.oat_saf_nome) + ".|Valores negativos: perda de folga.";
    case 14, tornado(U.oat_lh2, U.oat_lh2_nome, 'Variação da folga (kg)', true);   L = "Maior efeito: " + maior(U.oat_lh2, U.oat_lh2_nome) + ".|Valores negativos: perda de folga.";
    case 15, tornado(U.oat_ciclo, U.oat_ciclo_nome, 'Variação do combustível (kg)', false); L = "Maior efeito: " + maior(U.oat_ciclo, U.oat_ciclo_nome) + ".|Valores positivos: maior consumo.";
    case {16, 17}
        cv = [cor.cd0; cor.helice; cor.real];  mk = 'os^';  k = n - 14;  nm = ["C_D0" "η da hélice" "kg/kW da turbina"];
        for i = 1:3, h(i) = linha(100*U.varr{i}(:,4), U.varr{i}(:,k), cv(i,:), mk(i)); end
        yline(ax, 0, 'Color', cor.lim);  xlabel(ax, 'Variação do parâmetro face ao valor central (%)');  ylabel(ax, 'Folga de massa da SAF (kg)');
        yv = cellfun(@(x) [min(x(:,k)) max(x(:,k))], U.varr, 'UniformOutput', false);  yv = [yv{:}];  xt = 100*cellfun(@(x) max(abs(x(:,4))), U.varr);  xlim(ax, [-1 1]*1.1*max(xt));
        ylim(ax, [min([0 1.1*yv]) 1.08*max(yv)]);  faixas(0, 1, 0.1*M.m_proj);
        legend(ax, h, cellstr(strrep(nm, '_', '\_')), 'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Folga mínima da SAF: " + f0(min(cellfun(@(x) min(x(:,k)), U.varr))) + " kg.|Valores negativos: incumprimento do limite de massa.";
    case 18
        for i = 1:3, plot(ax, W.m_desc(i), W.E_in(i)/1000, 'o', 'MarkerSize', 12, 'MarkerFaceColor', arq(i,:), 'MarkerEdgeColor', bo); end
        text(ax, W.m_desc, W.E_in/1000 + 0.04, W.nomes, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 11);
        xlabel(ax, 'Massa à descolagem com margem (kg)');  ylabel(ax, 'Energia de entrada (GJ)');
        r = [max(W.m_desc)-min(W.m_desc) max(W.E_in)-min(W.E_in)];
        xlim(ax, [min(W.m_desc) max(W.m_desc)] + [-1 1]*max(20, 0.15*r(1)));  ylim(ax, [min(W.E_in) max(W.E_in)]/1000 + [-1 1]*max(0.1, 0.3*r(2)/1000));
        nd = W.nomes(W.pareto_E == "Não dominada");
        L = "Soluções não dominadas: " + join(nd, ", ") + ".|Ambos os objetivos são de minimização.";
    case 19
        X = R.X;  y = X.tabela(:,1:2);
        b = bar(ax, 1:2, y', 0.8, 'EdgeColor', bo);  cc = [cor.motor_c; cor.motor; cor.cpv];
        for i = 1:3, b(i).FaceColor = cc(i,:);  rotulo(b(i).XEndPoints, y(i,:), strrep(compose("%.1f", y(i,:)), '.', ',')); end
        h = plot(ax, [1.6 2.4], d.c.c_real*[1 1], '--', 'Color', cor.real, 'LineWidth', 2.5);
        categorias(["Cruzeiro" "Descolagem"]);  ylabel(ax, 'Consumo do ciclo (g/kWh)');  ylim(ax, [0 1.3*d.c.c_real]);
        legend(ax, [b h], {'Ar frio','Tabela A-17 (adotada)','Gases reais','CT7-5 real'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Face aos gases reais, o ciclo adotado consome menos " + vg(-100*X.erro_quente(1),1) + " % em cruzeiro e " + vg(-100*X.erro_quente(2),1) + " % na descolagem.|É ligeiramente otimista. Com gases reais e os dados do CT7-5, o consumo é " + f0(-100*X.d_real) + " % inferior ao do CT7-5.";
    case 20
        d2 = d;  d2.a.f_H2 = 1;  R2 = a1_modelo(d2);
        y = [R2.U.folga(2,:); U.folga(2,:)];
        b = bar(ax, 1:3, y', 0.7, 'EdgeColor', bo);  b(1).FaceColor = cor.claro;  b(2).FaceColor = cor.lh2;
        for i = 1:2, rotulo(b(i).XEndPoints, y(i,:), string(round(y(i,:)))); end
        categorias(["Favorável" "Central" "Adverso"]);  ylabel(ax, 'Folga de massa do LH₂ (kg)');  yline(ax, 0, 'Color', tinta);
        ylim(ax, [min([0; 1.2*y(:)]) 1.12*max(y(:))]);  faixas(0, 1, 0.1*M.m_proj);
        legend(ax, b, {'Consumo de energia igual ao da SAF','Com as propriedades dos gases de H₂ (adotado)'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "O LH₂ consome menos " + vg(100*(1-d.a.f_H2),1) + " % de energia do que a SAF.|A pontuação do LH₂ passa de " + vg(R2.W.pont(1,2),3) + " para " + vg(W.pont(1,2),3) + " (SAF " + vg(W.pont(1,1),3) + "). Iguala a da SAF para um TRL de " + vg(W.TRL_min,1) + ".";
    case 21
        Z = R.Z;
        h(1) = linha(Z.volume, Z.evapora, cor.lh2, 'o');  h(2) = linha(Z.volume_adv, Z.evapora, cor.lh2_c, 's');
        h(3) = xline(ax, d.m.V_lim, '--', 'Color', cor.lim, 'LineWidth', 1.5);
        text(ax, Z.volume - 0.12, Z.evapora - 0.4, string(Z.isol) + " mm", 'HorizontalAlignment', 'right', 'FontSize', 10, 'Color', tinta);
        xlabel(ax, 'Volume do tanque (m³)');  ylabel(ax, 'H₂ evaporado (kg/h)');  ylim(ax, [0 1.15*max(Z.evapora)]);  xlim(ax, [3.5 max(10, 1.03*max(Z.volume_adv))]);
        legend(ax, h, {'Cenário central','Cenário adverso','Limite de volume'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        ev = interp1(Z.isol, Z.evapora, min(max(d.a.isol,50),300));
        L = "Com " + f0(d.a.isol) + " mm de isolamento evaporam " + vg(ev,1) + " kg/h.|Em voo, o consumo mínimo do motor é de " + f0(Z.gasto_min) + " kg/h, pelo que não há perdas. No solo perdem-se cerca de " + f0(10*ev) + " kg em 10 h. A espessura da parede é " + vg(Z.margem,1) + " vezes a mínima exigida pela pressão.";
    case 22
        G = R.G;  y = [G.saf(2,:); G.lh2(2,:); G.hib(2,:)];
        b = bar(ax, 1:3, y', 0.8, 'EdgeColor', bo);  g = 0.02*(max(y(:)) - min([y(:); 0]));
        for i = 1:3
            b(i).FaceColor = arq(i,:);
            for k = 1:3
                al = 'bottom';  if y(i,k) < 0, al = 'top'; end
                text(ax, b(i).XEndPoints(k), y(i,k) + g*sign(y(i,k)), f0(y(i,k)), 'HorizontalAlignment', 'center', 'VerticalAlignment', al, 'FontSize', 10, 'Color', tinta);
            end
        end
        categorias(G.nomes);  ylabel(ax, 'Folga de massa no adverso (kg)');  yline(ax, 0, 'Color', tinta);
        ylim(ax, [1.2*min([y(:); 0]) 1.6*max(y(:))]);  faixas(0, 1, 0.1*M.m_proj);
        ys = yline(ax, -R.P.margem, '--', 'Color', tinta, 'LineWidth', 1.5);
        legend(ax, [b ys], [W.nomes "Limite sem margem (MTOM)"], 'Location', 'southeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        c = G.cumprem;  c(c == "") = "nenhuma";
        L = "Cumprem com a tecnologia atual: " + c(2) + ".|Com os dados do projeto: " + c(1) + ". Com a tecnologia de 2040: " + c(3) + ".";
    case 23
        F = R.F;  k = numel(F.nomes);
        b = bar(ax, 1:k, F.volume, 0.75, 'EdgeColor', bo);  b(1).FaceColor = cor.lh2;  b(2).FaceColor = cor.lh2_c;
        for i = 1:2, rotulo(b(i).XEndPoints, F.volume(:,i)', strrep(compose("%.2f", F.volume(:,i)'), '.', ',')); end
        h = yline(ax, d.m.V_lim, '--', 'Color', cor.lim, 'LineWidth', 2);
        categorias(F.nomes + " (" + strrep(compose("%.2f", F.D_max), '.', ',') + " m)");
        ylabel(ax, 'Volume do tanque ajustado (m³)');  ylim(ax, [0 1.3*max([F.volume(:); d.m.V_lim])]);  faixas(d.m.V_lim, -1, 0.1*d.m.V_lim);
        legend(ax, [b h], {'Cenário central','Cenário adverso','Limite de volume'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "O tanque do projeto tem " + vg(F.De,2) + " m de diâmetro e excede a cabina de " + sum(F.cabe == "Não cabe") + " de " + k + " aeronaves representativas.|Ajustado à cabina, ocupa " + f0(min(F.filas)) + " a " + f0(max(F.filas)) + " filas de bancos.";
    case 24
        B = R.B;  x = B.TIT';  y = reshape(B.Bii.c, 5, 7)';  z = reshape(B.Bi.c, 5, 7)';
        z(reshape(B.Bi.zeta, 5, 7)' >= 0.2) = NaN;                % acima de 20 % de ar não é um motor real
        h(1) = linha(x, y(:,2), cor.motor, 'o');  h(2) = linha(x, y(:,3), cor.motor, '^');  h(2).LineStyle = '--';  h(3) = linha(x, z(:,2), cor.motor_c, 's');
        h(4) = plot(ax, B.A.TIT(2), B.A.c(2), 'o', 'MarkerSize', 11, 'LineStyle', 'none', 'MarkerFaceColor', cor.motor_cc, 'MarkerEdgeColor', bo);
        yp = interp1(x, y(:,2), min(max(d.c.TIT, min(x)), max(x)));
        h(5) = plot(ax, d.c.TIT, yp, 'd', 'LineStyle', 'none', 'MarkerSize', 12, 'MarkerFaceColor', tinta, 'MarkerEdgeColor', bo);
        xlabel(ax, 'Temperatura à entrada da turbina (K)');  ylabel(ax, 'Consumo em cruzeiro (g/kWh)');
        xlim(ax, [min([x; B.A.TIT(2)])-40, max(x)+40]);  ylim(ax, [min(y(:,2))-4, max(z(:,2))+4]);
        legend(ax, h, {'B.ii: furos retos e TBC, OPR 20','B.ii, OPR 25','B.i: furos retos, OPR 20','A: sem arrefecimento, OPR 20','Ponto de projeto'}, 'Location', 'northwest', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Consumo mínimo a " + f0(B.melhor(3,1)) + " K e OPR " + f0(B.melhor(3,2)) + ", com " + vg(100*B.melhor(3,3),1) + " % de ar.|TIT adotada: " + f0(d.c.TIT) + " K, com mais " + vg(100*(yp/B.melhor(3,4)-1),1) + " % de consumo e um motor de menor dimensão. No ponto de projeto, o consumo é de " + vg(yp,1) + " g/kWh, face a " + vg(C.cr.c,1) + " no ciclo base, porque a eficiência do compressor depende da altura das pás; no ciclo base é " + strrep(sprintf('%.2f', d.c.npc), '.', ',') + ".";
    case 25
        J = R.J;  y = [J.ganha(1:4); J.ganha(5:8)]';
        b = bar(ax, 1:4, y, 0.75, 'EdgeColor', bo);  b(1).FaceColor = cor.saf;  b(2).FaceColor = cor.saf_c;
        for i = 1:2
            for k = 1:4                                     % junto à linha das 128, o número fica dentro da barra
                if y(k,i) > 110, text(ax, b(i).XEndPoints(k), y(k,i) - 2, string(y(k,i)), 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'FontSize', 10, 'Color', [1 1 1]*(i == 1));
                else, rotulo(b(i).XEndPoints(k), y(k,i), string(y(k,i))); end
            end
        end
        categorias("SAF " + strrep(compose("%.1f", J.FE(:,1)'), '.', ',') + ", LH₂ " + strrep(compose("%.1f", J.FE(:,2)'), '.', ','));
        h = yline(ax, 128, '--', 'Color', tinta, 'LineWidth', 1.5);  ylim(ax, [0 175]);
        xlabel(ax, 'CO₂e de ciclo de vida (g/MJ)');  ylabel(ax, 'Combinações em que a SAF é selecionada');
        legend(ax, [b h], {char("TRL do LH₂ = " + J.TRL(1) + " (atual)"), char("TRL do LH₂ = " + J.TRL(2)), 'Todas (128)'}, 'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Com o TRL atual, a SAF é selecionada em " + sum(J.ganha(1:4)) + " de 512 combinações.|Com mais um nível de TRL do LH₂, em " + sum(J.ganha(5:8)) + ". A maturidade é o fator determinante.";
    case 26
        e = entradas_ciclo(d, M, "cruzeiro");  e.zeta = d.t.zeta;  x = 1:-0.05:0.5;  y = zeros(size(x));
        for i = 1:numel(x), y(i) = carga_parcial(e, x(i)).c; end
        g = 100*[min(R.L.gama) max(R.L.gama)];  yl = [min(y)-3 max(y)+3];
        h(4) = patch(ax, g([1 2 2 1]), yl([1 1 2 2]), cor.real, 'FaceAlpha', .2, 'EdgeColor', 'none');  ylim(ax, yl);
        h(1) = linha(100*x, y, cor.motor, 'o');
        h(2) = plot(ax, 100, C.cr.c, 'd', 'LineStyle', 'none', 'MarkerSize', 12, 'MarkerFaceColor', tinta, 'MarkerEdgeColor', bo);
        h(3) = plot(ax, 100*R.L.carga, R.L.c, 'o', 'LineStyle', 'none', 'MarkerSize', 12, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', tinta, 'LineWidth', 2);
        xlabel(ax, 'Fração de carga a 4500 m (%)');  ylabel(ax, 'Consumo do ciclo (g/kWh)');  xlim(ax, [48 103]);
        legend(ax, h, {'Motor em carga parcial','Ponto de projeto','Carga exigida em cruzeiro','Valores publicados'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Fração de carga em cruzeiro: " + f0(100*R.L.carga) + " %. Aumento de consumo: " + vg(100*R.L.aumento,1) + " %.|A TIT reduz-se para " + f0(R.L.TIT) + " K e o OPR para " + vg(R.L.OPR,1) + ". Os valores publicados ficam entre " + f0(g(1)) + " e " + f0(g(2)) + " %.";
    case 27
        H = R.O;  nm = ["Massa" "Energia" "TRL" "CO₂"];  bom = H.dif > 0;
        for j = 1:4
            v = H.viragem(j);  if isnan(v), v = 1; end
            a = [0 v];  if bom(j) && ~isnan(H.viragem(j)), a = [v 1]; end
            h(1) = patch(ax, 100*a([1 2 2 1]), 5-j+[-.3 -.3 .3 .3], cor.saf_c, 'FaceAlpha', 1, 'EdgeColor', bo);
            h(2) = plot(ax, 100*H.usados(j), 5-j, 'd', 'MarkerSize', 12, 'MarkerFaceColor', tinta, 'MarkerEdgeColor', bo);
            if ~isnan(H.viragem(j)), text(ax, 100*H.viragem(j), 5-j+.42, strrep(sprintf('%.0f %%', 100*H.viragem(j)), '.', ','), 'HorizontalAlignment', 'center', 'FontSize', 11, 'Color', cor.lim); end
        end
        yticks(ax, 1:4);  yticklabels(ax, fliplr(cellstr(nm)));  ylim(ax, [.4 5.1]);  xlim(ax, [0 100]);  xlabel(ax, 'Peso do critério (%), com os outros na mesma proporção');
        legend(ax, h, {'SAF com maior pontuação','Peso adotado (rank-sum)'}, 'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Limiares: peso do TRL inferior a " + f0(100*H.viragem(3)) + " % ou peso do CO₂ superior a " + f0(100*H.viragem(4)) + " %.|A SAF tem a maior pontuação em " + sum(H.melhor == "SAF") + " dos 5 conjuntos de pesos (folha 7, secção 9).";
    case 28
        H = R.O;  h = bar(ax, 100*[H.usados' H.influencia'], .8, 'EdgeColor', bo);  h(1).FaceColor = cor.claro;  h(2).FaceColor = cor.escuro;
        for j = 1:2, text(ax, h(j).XEndPoints, h(j).YEndPoints + 1.5, compose('%.0f %%', h(j).YData), 'HorizontalAlignment', 'center', 'FontSize', 11, 'Color', tinta); end
        xticks(ax, 1:4);  xticklabels(ax, {'Massa','Energia','TRL','CO₂'});  ylabel(ax, '%');  ylim(ax, [0 1.15*max(100*[H.usados H.influencia])]);
        legend(ax, h, {'Peso atribuído','Influência na diferença entre SAF e LH₂'}, 'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "Critérios determinantes: TRL (" + f0(100*H.influencia(3)) + " %) e o CO₂ (" + f0(100*H.influencia(4)) + " %).|A massa tem um peso de " + f0(100*H.usados(1)) + " % e uma influência de " + f0(100*H.influencia(1)) + " %. A SAF tem a maior pontuação se o peso do TRL for pelo menos " + vg(H.razao_min,1) + " vezes o do CO₂.";
    case 29
        I5 = R.I;  b = bar(ax, 1:2, I5.parcelas', 0.45, 'stacked', 'EdgeColor', bo);
        cc = [cor.real; cor.inst; cor.motor; cor.tanque; cor.alim; cor.perm];
        for i = 1:6, b(i).FaceColor = cc(i,:); end
        yl = yline(ax, M.m_proj, '--', 'Color', cor.lim, 'LineWidth', 2);  ys = yline(ax, M.m_disp, '--', 'Color', tinta, 'LineWidth', 1.5);
        categorias(["SAF" "LH₂"]);  xlim(ax, [0.4 3.9]);  ylabel(ax, 'Massa (kg)');  ylim(ax, [0 1.2*max([M.m_disp I5.total])]);  faixas(M.m_proj, -1, 0.1*M.m_proj);
        rotulo(1:2, I5.total, string(round(I5.total)));
        legend(ax, [fliplr(b) yl ys], {'Permutador','Alimentação','Tanque de LH₂','Combustível','Hélices, nacelas e instalação','Turbinas','Limite com margem','Limite sem margem (MTOM)'}, 'Location', 'east', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
        L = "SAF " + f0(I5.total(1)) + " kg, LH₂ " + f0(I5.total(2)) + " kg. Limite: " + f0(M.m_proj) + " kg com margem, " + f0(M.m_disp) + " kg sem margem.|O LH₂ requer menos " + f0(I5.parcelas(3,1)-I5.parcelas(3,2)) + " kg de combustível, mas acrescenta " + f0(I5.extra(2)) + " kg de tanque, alimentação e permutador.";
    case 30
        rb = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'robustez.json')));  y = rb.a_mais_pct;  k = numel(y);
        barh(ax, 1:k, y, 0.7, 'FaceColor', cor.motor, 'EdgeColor', bo);  ax.YDir = 'reverse';  yticks(ax, 1:k);  yticklabels(ax, rb.hipotese);  ylim(ax, [0.3 k+0.7]);
        text(ax, y + 0.02, 1:k, strrep(compose('%.1f', y), '.', ','), 'VerticalAlignment', 'middle', 'FontSize', 10, 'Color', tinta);
        xlim(ax, [0 1.15*max(y)]);  xlabel(ax, 'Consumo do ponto do projeto acima do mínimo (%)');
        L = "O ponto do projeto consome no máximo mais " + vg(max(y),1) + " % do que o mínimo.|O caudal de ar é inferior em " + f0(-max(rb.motor_pct)) + " a " + f0(-min(rb.motor_pct)) + " %, logo o motor é mais pequeno.";
end
hold(ax, 'off');
virgulas(ax);
sinal = @(t) regexprep(t, '(?<![\w,.])-(?=\d)', '−');  L = sinal(string(L));       % o mesmo sinal de menos em toda a interface
for h = findobj(ax, 'Type', 'text')', h.String = sinal(h.String); end
p = split(string(L), "|");  p(end+1) = "";
info.num = I(n).num;  info.titulo = string(I(n).titulo);  info.resultado = p(1);  info.leitura = p(2);

    function colunas(nm, y, eixo, f)
        if nargin < 4, f = '%.0f'; end
        bar(ax, 1:numel(y), y, 0.6, 'FaceColor', cor.motor, 'EdgeColor', bo);
        rotulo(1:numel(y), y, strrep(compose(string(f), y), '.', ','));  categorias(nm);  ylabel(ax, eixo);  ylim(ax, [0 1.12*max(y)]);
    end
    function categorias(nm), xticks(ax, 1:numel(nm));  xticklabels(ax, nm);  xlim(ax, [0.4 numel(nm)+0.6]); end
    function rotulo(x, y, t)
        text(ax, x, max(y, 0), t, 'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', 'FontSize', 10, 'Color', tinta);
    end
    function h = linha(x, y, c, q)                      % q: símbolo
        h = plot(ax, x, y, ['-' q], 'Color', c, 'LineWidth', 1.5, 'MarkerFaceColor', c, 'MarkerEdgeColor', bo, 'MarkerSize', 7);
    end
    function tornado(X, nm, eixo, maisEmelhor)
        [~, k] = sort(max(X,[],2) - min(X,[],2));  k = k';           % a de maior efeito fica no topo
        h1 = barh(ax, 1:numel(k), X(k,1), 0.7, 'FaceColor', cor.escuro, 'EdgeColor', bo);
        h2 = barh(ax, 1:numel(k), X(k,2), 0.7, 'FaceColor', cor.claro, 'EdgeColor', bo);
        g = 0.015*max(abs(X(:)));
        for q = 1:2
            x = X(k,q);  dir = sign(x);  dir(dir == 0) = 1;
            for w = 1:numel(k)
                al = 'left';  if dir(w) < 0, al = 'right'; end
                if abs(x(w)) >= 0.5, text(ax, x(w)+dir(w)*g, w, sprintf('%+.0f', x(w)), 'HorizontalAlignment', al, 'FontSize', 10, 'Color', tinta); end
            end
        end
        yticks(ax, 1:numel(k));  yticklabels(ax, strrep(nm(k), '_', '\_'));  xlabel(ax, eixo);
        xlim(ax, 1.2*max(abs(X(:)))*[-1 1]);  xline(ax, 0, 'Color', tinta);
        lc = 'southeast';  if ~maisEmelhor, lc = 'southwest'; end
        legend(ax, [h1 h2], {'Valor desfavorável','Valor favorável'}, 'Location', lc, 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
    end
    function faixas(lim, sentido, margem)
        % Fundo verde, amarelo e vermelho: sentido +1 se o valor tem de ficar acima do limite, -1 se abaixo
        y = ylim(ax);  x = xlim(ax);  q = sort([y(1) lim lim+sentido*margem y(2)]);  q = min(max(q, y(1)), y(2));
        ord = [3 2 1];  if sentido < 0, ord = [1 2 3]; end
        for z_ = 1:3
            if q(z_+1) > q(z_)
                f = patch(ax, x([1 2 2 1]), q(z_+[0 0 1 1]), cor.estado(ord(z_),:), 'EdgeColor', 'none', 'FaceAlpha', .45, 'HandleVisibility', 'off');  uistack(f, 'bottom');
            end
        end
        xlim(ax, x);  ylim(ax, y);
    end
    function t = f_pct(x), t = string(round(100*x)) + " %"; end
end

function t = maior(X, nm), [~, i] = max(max(X,[],2) - min(X,[],2)); t = nm(i); end
function virgulas(ax)
% Vírgula decimal e sinal de menos também nos eixos
for q = 'XY'
    t = string(ax.([q 'TickLabel']));
    if any(contains(t, lettersPattern)), continue, end
    if any(contains(t, '-'))                                % marcas definidas pelos limites, para não dependerem do tamanho da janela
        l = ax.([q 'Lim']);  s = diff(l)/10;  p = 10^floor(log10(s));  s = p*min([1 2 5 10] + 100*([1 2 5 10]*p < 0.999*s));  v = ceil(l(1)/s - 1e-9)*s:s:l(2);  v(abs(v) < s/1e6) = 0;
        ax.([q 'Tick']) = v;  ax.([q 'TickLabel']) = strrep(strrep(compose('%g', round(v, 6)), '.', ','), '-', '−');
    elseif any(contains(t, '.'))
        ax.([q 'Tick']) = ax.([q 'Tick']);  ax.([q 'TickLabel']) = strrep(t, '.', ',');
    end
end
end
