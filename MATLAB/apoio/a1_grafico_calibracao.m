function a1_grafico_calibracao(ax, R)
%A1_GRAFICO_CALIBRACAO  Fator de calibração do ciclo em função da potência (PC4, linhas 190 a 209).
%   Cada ponto é um motor real: consumo real / consumo do ciclo. A linha é o fator adotado; a faixa, a tolerância de 5 %.
K = R.Cal;  cor = a1_cores();  aj = K.papel == "Ajuste";
cla(ax, 'reset');  hold(ax, 'on');  box(ax, 'on');  grid(ax, 'on');  ax.FontName = 'Arial';  ax.FontSize = 11;  ax.XColor = cor.tinta;  ax.YColor = cor.tinta;
ax.GridColor = [.45 .45 .45];  ax.GridAlpha = .35;  ax.GridLineStyle = ':';
p = [min(K.P_mot) K.P_mot(1) max(K.P_mot)+60];  f = K.fator*ones(1,3);
h(1) = patch(ax, [p fliplr(p)], [f/.95 fliplr(f/1.05)], cor.motor_cc, 'EdgeColor', 'none', 'FaceAlpha', .6);
h(2) = plot(ax, p, f, '-', 'Color', cor.motor, 'LineWidth', 2);
k = K.real./K.mod;
h(3) = plot(ax, K.P_mot(aj), k(aj), 'o', 'LineStyle', 'none', 'MarkerSize', 10, 'MarkerFaceColor', cor.real, 'MarkerEdgeColor', cor.bordo);
h(4) = plot(ax, K.P_mot(~aj), k(~aj), 's', 'LineStyle', 'none', 'MarkerSize', 10, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', cor.tinta, 'LineWidth', 1.5);
h(5) = plot(ax, K.P, K.fator, 'd', 'LineStyle', 'none', 'MarkerSize', 13, 'MarkerFaceColor', cor.tinta, 'MarkerEdgeColor', cor.bordo);
al = ["bottom" "top" "bottom" "top" "bottom"];  ha = ["center" "center" "left" "center" "right"];  dy = [.012 -.012 .008 -.012 .012];  dx = [0 45 15 0 0];
for i = 1:5, text(ax, K.P_mot(i) + dx(i), k(i) + dy(i), K.nome(i), 'HorizontalAlignment', ha(i), 'VerticalAlignment', al(i), 'FontSize', 10, 'Color', cor.tinta); end
text(ax, K.P, K.fator - .010, "Projeto: " + strrep(sprintf('%.3f', K.fator), '.', ','), 'FontSize', 11, 'FontWeight', 'bold', 'HorizontalAlignment', 'center', 'VerticalAlignment', 'top', 'Color', cor.tinta);
xlim(ax, [p(1)-40 p(3)]);  ylim(ax, [1.10 1.38]);  xlabel(ax, 'Potência equivalente na descolagem (kW)');  ylabel(ax, 'Consumo real / consumo do ciclo');
if max(k) > 1.36 || min(k) < 1.12, ylim(ax, 'auto'); end
legend(ax, h, {'Tolerância de 5 %','Fator adotado','Motor de ajuste','Motores de teste','Motor do projeto'}, 'Location', 'northeast', 'Box', 'on', 'Color', 'w', 'EdgeColor', [.7 .7 .7]);
hold(ax, 'off');  for q = 'XY', ax.([q 'Tick']) = ax.([q 'Tick']);  ax.([q 'TickLabel']) = strrep(string(ax.([q 'TickLabel'])), '.', ','); end
end
