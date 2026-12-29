function leg = a1_grafico_cenario(ax, C, k)
%A1_GRAFICO_CENARIO  Desenha o cenário k de C (a1_cenarios) nos eixos ax.
%   leg = a1_grafico_cenario(...) devolve a legenda em HTML, para a interface; sem saída, a legenda fica desenhada na figura.
%   lista: todos os cenários da etapa numa escala, com o escolhido em destaque. pares: caso base e cenário por arquitetura.
if nargout > 0, leg = ""; end
g = C(k).graf;  cor = a1_cores();  f = @(x) replace(compose("%." + g.casas + "f", x), [".", "-"], [",", "−"]);
cla(ax, 'reset');  hold(ax, 'on');  box(ax, 'on');  ax.FontName = 'Arial';  ax.FontSize = 11;  ax.XColor = cor.tinta;  ax.YColor = cor.tinta;  ax.Color = 'w';
ax.GridColor = [.45 .45 .45];  ax.GridAlpha = .35;  ax.GridLineStyle = ':';
if g.tipo == "lista"
    m = numel(g.x);  w = [min([g.x; g.lim]) max([g.x; g.lim])];  w = w + [-.10-.08*any(g.x < g.x(1)) .14]*diff(w);  ref = startsWith(g.nomeLim, "PT6A");  cl = cor.lim;  if ref, cl = cor.real; end      % cinzento: motor real, não é um limite  xlim(ax, w);  ylim(ax, [.4 m+.6]);  ax.YDir = 'reverse';  ax.XGrid = 'on';
    patch(ax, w([1 2 2 1]), k + [-.5 -.5 .5 .5], cor.mudou, 'EdgeColor', 'none');
    xline(ax, g.lim, '--', 'Color', cl, 'LineWidth', 2);
    plot(ax, g.x(1)*[1 1], [.4 m+.6], ':', 'Color', cor.tinta);
    for i = 1:m
        c = cor.motor_c;  s = 8;  mk = 'o';  p = 'normal';  bg = 'w';
        if i == k, c = cor.motor;  s = 13;  p = 'bold';  bg = cor.mudou; end
        if i == 1, c = cor.tinta;  s = 11;  mk = 'd'; end
        if i > 1, plot(ax, [g.x(1) g.x(i)], [i i], '-', 'Color', c, 'LineWidth', 1.5); end
        plot(ax, g.x(i), i, mk, 'MarkerSize', s, 'MarkerFaceColor', c, 'MarkerEdgeColor', cor.bordo);
        % o número fica à esquerda quando taparia a linha do limite
        dir = 1 - 2*(g.x(i) < g.x(1) || (g.x(i) < g.lim && g.x(i) + .11*diff(w) > g.lim));  al = 'left';  if dir < 0, al = 'right'; end
        text(ax, g.x(i) + dir*.022*diff(w), i, f(g.x(i)), 'HorizontalAlignment', al, 'FontSize', 11, 'FontWeight', p, 'Color', cor.tinta, 'BackgroundColor', bg, 'Margin', 1);
    end
    yticks(ax, 1:m);  yticklabels(ax, g.nomes);  xlim(ax, w);  ylim(ax, [.4 m+.6]);  ax.YDir = 'reverse';  xlabel(ax, g.eixo);
    title(ax, "Tracejado: " + lower(extractBefore(g.nomeLim,2)) + extractAfter(g.nomeLim,1) + ". Losango: caso base.", 'FontWeight', 'normal', 'FontSize', 10);
    if ref, title(ax, "Tracejado: " + g.nomeLim + ". Losango: caso base.", 'FontWeight', 'normal', 'FontSize', 10); end
else
    c = [cor.saf; cor.lh2; cor.hib];  m = size(g.x,1);  ax.YGrid = 'on';
    y = g.x(:);  a = max(abs(y));  yl = [min(0, min(y) - .14*a) max(0, max(y)) + .14*a];
    for i = 1:m
        for j = 1:2
            b = bar(ax, i + (j-1.5)*.38, g.x(i,j), .34, 'FaceColor', c(i,:), 'EdgeColor', cor.bordo);  if j == 1, b.FaceColor = .65 + .35*c(i,:); end
            p = 'normal';  if j == 2, p = 'bold'; end
            v = 'bottom';  if g.x(i,j) < 0, v = 'top'; end
            text(ax, i + (j-1.5)*.38, g.x(i,j), f(g.x(i,j)), 'HorizontalAlignment', 'center', 'VerticalAlignment', v, 'FontSize', 11, 'FontWeight', p, 'Color', cor.tinta);
        end
    end
    yline(ax, 0, 'Color', cor.tinta);  if g.eixo ~= "Pontuação", yline(ax, 0, '--', 'Color', cor.lim, 'LineWidth', 2); end
    xticks(ax, 1:m);  xticklabels(ax, g.nomes);  xlim(ax, [.4 m+.6]);  ylim(ax, yl);  ylabel(ax, g.eixo);
    t = "Tom " + ["claro: " "escuro: "] + g.series;  cc = .65 + .35*c(1:m,:);
    if nargout > 0, leg = legendaHTML(cc, c(1:m,:), t); else, legendaTons(ax, cc, c(1:m,:), t, cor); end
end
hold(ax, 'off');  virgula(ax);
end

function legendaTons(ax, claro, escuro, t, cor)
% Figura guardada: legenda numa linha por cima do gráfico, com cada retângulo dividido nas cores das barras
title(ax, {' ',' '}, 'FontSize', 10);  m = size(claro, 1);  w = .024;  e = .012;                              % larguras em fração do gráfico
for q = 1:2, h(q) = text(ax, 0, 1.055, t(q), 'Units', 'normalized', 'FontSize', 11, 'VerticalAlignment', 'middle', 'Color', cor.tinta); end
drawnow;  l = [h(1).Extent(3) h(2).Extent(3)];  s = .05;  x = max(0, (1 - sum(l) - 2*(m*w + e) - s)/2);  tons = {claro, escuro};
X = @(v) ax.XLim(1) + v*diff(ax.XLim);  Y = ax.YLim(1) + [1.035 1.075]*diff(ax.YLim);
for q = 1:2
    for i = 1:m, patch(ax, X(x + w*(i - [1 0 0 1])), Y([1 1 2 2]), tons{q}(i,:), 'EdgeColor', 'none', 'Clipping', 'off'); end
    patch(ax, X(x + m*w*[0 1 1 0]), Y([1 1 2 2]), 'w', 'FaceColor', 'none', 'EdgeColor', cor.bordo, 'Clipping', 'off');
    h(q).Position(1) = x + m*w + e;  x = x + m*w + e + l(q) + s;
end
end

function t = legendaHTML(claro, escuro, t)
% Interface: a mesma legenda num componente próprio, que se ajusta ao tamanho da janela
cx = @(c) join("<i style='background:rgb(" + join(string(round(255*c)), ",", 2) + ")'></i>", "");
t = "<html><head><style>html,body{margin:0;background:#fff;overflow:hidden}body{display:flex;flex-wrap:wrap;justify-content:center;gap:4px 20px;font:12px Arial,sans-serif;color:#1a1a1a;padding-top:4px}" + ...
    "div{display:flex;align-items:center;white-space:nowrap}span{display:flex;border:1px solid #404040;margin-right:6px}i{display:block;width:15px;height:13px}</style></head><body>" + ...
    "<div><span>" + cx(claro) + "</span>" + t(1) + "</div><div><span>" + cx(escuro) + "</span>" + t(2) + "</div></body></html>";
end

function virgula(ax)
for q = 'XY'
    t = string(ax.([q 'TickLabel']));
    if any(contains(t, ["." "-"])) && ~any(contains(t, lettersPattern)), ax.([q 'Tick']) = ax.([q 'Tick']);  ax.([q 'TickLabel']) = strrep(strrep(t, '.', ','), '-', '−'); end
end
end
