function varargout = A1_GUI()
%A1_GUI  Interface do projeto A1: muda parâmetros e vê logo o cumprimento, os gráficos e a decisão.
%   Escrever  A1_GUI  na janela de comandos.
%
%   Em cima     : sete verificações. Um clique abre a etapa respetiva.
%   À esquerda  : os parâmetros que mais mudam a figura aberta. A lista completa escolhe-se no menu por cima.
%   Abas 1 a 7  : as etapas do projeto (PC1 a PC7), pela ordem de trabalho. Uma figura ou um quadro de cada vez.
%   Explorar    : muda um parâmetro e mostra o efeito em todos os resultados do projeto, etapa a etapa.
%
%   Botão "i": explica a etapa, a figura ou o quadro. Botão "Guardar": guarda só a figura que está à vista.
%   Verde cumpre · amarelo cumpre com folga curta · vermelho não cumpre · azul alterado face à base.
%   A GUI não faz contas: chama a1_ligado, que no ponto de projeto dá o mesmo que a1_modelo e que o Excel.
%   Fora dele, uma alteração propaga-se por todas as ligações documentadas.
pasta = fileparts(mfilename('fullpath'));
addpath(pasta, fullfile(pasta,'modelo'), fullfile(pasta,'apoio'));

%% Estado
[base, P] = a1_dados();                         % caso base e descrição dos parâmetros
fprintf('A iniciar a interface do projeto A1...\n');
Rb  = a1_ligado(base);   sB = a1_saidas(Rb);    Vb = a1_verifica(Rb);
d   = base;              R = Rb;                V = Vb;
info = a1_info();        descr = a1_parametros();  et = a1_etapas();
cor = a1_cores();        chave = "";               leitura = "";
grupos = "Todos os da PC" + (1:7) + ": " + lower(string({et.aba}));
figs = cell(1,7);                               % figuras de cada etapa, pela ordem do número
for k = 1:7
    j = find(string({info.grupo}) == "PC" + k);  [~, q] = sort(str2double(extractAfter(string({info(j).num}), ".")));  figs{k} = j(q);
end
quadros = ["req" "mat" "cen" "met" "mar"];      % quadros da decisão: na etapa 7 têm os números 0 a -4
nomeQ = ["Requisitos por arquitetura" "Matriz de decisão" "Cenários de pesos" "Métodos de agregação" "Folgas face aos limiares"];
figs{7} = [0:-1:-4 figs{7}];
eA = 1;  sel = cellfun(@(x) x(1), figs);  nG = 1;       % etapa aberta, escolha em cada etapa e última figura vista
letras = ['m' 'a' 't' 'c' 'l' 'u' 'w'];
livre = P.maximo > P.minimo;  gama = a1_gamas();         % só se varia o que tem gama com fonte
iP = find(livre, 1);  idx = [];                         % parâmetro escolhido e lista à vista
iX = find(strcmp(P.campo, 'c.TIT'));  px = [];  linhas = [];  curva = struct('i', 0, 'x', [], 'Y', {{}}, 'nome', "", 'sel', 0);     % aba Explorar

%% Janela
s = get(0, 'ScreenSize');  larg = min(1360, s(3)-60);  alt = min(780, s(4)-110);
fig = uifigure('Name', 'Projeto A1 - aeronave commuter de 19 lugares', 'Color', cor.fundo, 'Position', [30 50 larg alt], 'Visible', 'off');
mn = uimenu(fig, 'Text', 'Ficheiro');
uimenu(mn, 'Text', 'Guardar caso…',            'MenuSelectedFcn', @(~,~) guardar());
uimenu(mn, 'Text', 'Abrir caso…',              'MenuSelectedFcn', @(~,~) abrir());
uimenu(mn, 'Text', 'Exportar quadros para Excel…',    'MenuSelectedFcn', @(~,~) exportar(), 'Separator', 'on');
uimenu(mn, 'Text', 'Exportar exploração para Excel…', 'MenuSelectedFcn', @(~,~) exportarExploracao());

esq = 350;  if larg < 1340, esq = 288; end              % num ecrã pequeno, para caberem as oito abas
ma = uimenu(fig, 'Text', 'Referências');  uimenu(ma, 'Text', 'Ver a lista completa…', 'MenuSelectedFcn', @(~,~) verReferencias());

g = uigridlayout(fig, [5 2], 'ColumnWidth', {esq, '1x'}, 'RowHeight', {55, 0, 27, '1x', 18}, 'Padding', [10 6 10 8], 'ColumnSpacing', 12, 'RowSpacing', 6, 'BackgroundColor', cor.fundo);

%% Parâmetros
ge = uigridlayout(g, [6 1], 'RowHeight', {22, 26, 150, 190, 34, '1x'}, 'Padding', 0, 'RowSpacing', 6, 'BackgroundColor', cor.fundo);
ge.Layout.Row = [1 4];  ge.Layout.Column = 1;
gc = uigridlayout(ge, [1 2], 'ColumnWidth', {'1x', 112}, 'Padding', 0, 'BackgroundColor', cor.fundo);
uilabel(gc, 'Text', 'Parâmetros', 'FontWeight', 'bold', 'FontSize', 14);
bR = uibutton(gc, 'Text', 'Repor base', 'FontSize', 11, 'ButtonPushedFcn', @(~,~) repor());
dg = uidropdown(ge, 'Items', ["Parâmetros com maior efeito nesta figura" grupos], 'ItemsData', 0:7, 'Value', 0, 'ValueChangedFcn', @(~,~) desenharParametros());
tp = uitable(ge, 'ColumnName', {'Parâmetro','Valor','Unid.'}, 'RowName', {}, 'ColumnEditable', [false true false], 'ColumnWidth', {'1x', 58, 58}, ...
             'CellEditCallback', @(~,e) editar(e), 'CellSelectionCallback', @(~,e) escolherParametro(e));
hp = uihtml(ge);
cs = uislider(ge, 'MajorTicks', [], 'MinorTicks', [], 'ValueChangedFcn', @(s,~) mudar(P.campo{iP}, redondo(s.Value, iP)), 'Tooltip', 'Variar o valor na gama documentada');

%% Verificações
tk = uitable(g, 'ColumnName', cellstr(V.topo.cab), 'RowName', {}, 'ColumnWidth', repmat({'1x'}, 1, 7), 'FontSize', 12, 'SelectionHighlight', 'off', ...
             'Tooltip', 'Selecionar uma coluna para abrir a etapa correspondente', 'CellSelectionCallback', @(~,e) irEtapa(e));
tk.Layout.Row = 1;  tk.Layout.Column = 2;

% Avisos: só aparecem quando há alguma incoerência
av = uilabel(g, 'Text', '', 'BackgroundColor', cor.estado(2,:), 'FontSize', 12, 'WordWrap', 'on');
av.Layout.Row = 2;  av.Layout.Column = 2;

%% Abas: as sete etapas pela ordem de trabalho e, no fim, a exploração
% O grupo de abas só tem os títulos. As páginas estão por baixo e não são reconstruídas ao mudar de aba (era isso que demorava)
tg = uitabgroup(g, 'SelectionChangedFcn', @(~,~) trocar());  tg.Layout.Row = 3;  tg.Layout.Column = 2;
nomes = [(1:7) + ". " + string({et.aba}) "Explorar"];
for k = 1:8, ab(k) = uitab(tg, 'Title', nomes(k), 'BackgroundColor', 'w'); end %#ok<AGROW>

% Página das etapas: uma figura ou um quadro de cada vez, e os resultados ao lado
pE = uigridlayout(g, [4 2], 'ColumnWidth', {'1x', 290}, 'RowHeight', {24, 28, '1x', 38}, 'Padding', [12 10 12 8], 'RowSpacing', 8, 'ColumnSpacing', 16, 'BackgroundColor', 'w');
pE.Layout.Row = 4;  pE.Layout.Column = 2;
go = uigridlayout(pE, [1 2], 'ColumnWidth', {'1x', 22}, 'Padding', 0, 'ColumnSpacing', 4, 'BackgroundColor', 'w');  go.Layout.Column = [1 2];
to = uilabel(go, 'Text', '', 'FontSize', 15, 'FontWeight', 'bold');
botaoInfo(go, @() "etapa" + eA);
gf = uigridlayout(pE, [1 7], 'ColumnWidth', {26, 385, 26, 60, '1x', 22, 72}, 'Padding', 0, 'ColumnSpacing', 5, 'BackgroundColor', 'w');
uibutton(gf, 'Text', '‹', 'FontSize', 16, 'Tooltip', 'Anterior', 'ButtonPushedFcn', @(~,~) passo(-1));
lg = uidropdown(gf, 'FontSize', 13, 'ValueChangedFcn', @(~,~) escolherGrafico());
uibutton(gf, 'Text', '›', 'FontSize', 16, 'Tooltip', 'Seguinte', 'ButtonPushedFcn', @(~,~) passo(1));
nf = uilabel(gf, 'Text', '', 'FontColor', [.4 .4 .4]);  uilabel(gf, 'Text', '');
botaoInfo(gf, @() atual());
bG = uibutton(gf, 'Text', 'Guardar', 'FontSize', 11, 'Tooltip', 'Guardar esta figura (PNG ou PDF)', 'ButtonPushedFcn', @(~,~) guardarGrafico());
pf = uigridlayout(pE, [1 1], 'Padding', 0, 'BackgroundColor', 'w');  pf.Layout.Row = 3;  pf.Layout.Column = 1;     % esconder a caixa esconde também as curvas
ax = uiaxes(pf);
tl = uilabel(pE, 'Text', '', 'WordWrap', 'on', 'FontSize', 14, 'FontWeight', 'bold', 'VerticalAlignment', 'top');  tl.Layout.Row = 4;  tl.Layout.Column = 1;
gr = uigridlayout(pE, [3 1], 'RowHeight', {28, 150, '1x'}, 'Padding', 0, 'RowSpacing', 8, 'BackgroundColor', 'w');  gr.Layout.Row = [2 4];  gr.Layout.Column = 2;
uilabel(gr, 'Text', 'Resultados da etapa', 'FontWeight', 'bold', 'FontSize', 13);
te = uitable(gr, 'ColumnName', {'Resultado','Valor','Limite'}, 'RowName', {}, 'ColumnWidth', {'1x', 78, 58}, 'SelectionHighlight', 'off');

% Criados só na primeira vez que são precisos, para a janela abrir depressa
tD = [];                                                % quadros da decisão
pX = [];  gx = [];  x1 = [];  x2 = [];  x3 = [];  x4 = [];  x5 = [];  x6 = [];  x7 = [];  x8 = [];  x9 = [];  fx = [];  tx = [];  lx = [];  qx = [];  axx = [];  d2 = [];  nx = [];  sx = [];  ta = [];  bL = [];  hx = [];   % explorar
gi = [];  hi = [];                                      % explicações

%% Legenda das cores
gl = uigridlayout(g, [1 9], 'ColumnWidth', {14, 70, 14, 160, 14, 86, 14, 175, 22}, 'Padding', 0, 'ColumnSpacing', 5, 'BackgroundColor', cor.fundo);  gl.Layout.Row = 5;  gl.Layout.Column = 2;
cl = [cor.estado; cor.mudou];  tx = ["✓ Cumpre" "! Cumpre, folga reduzida" "✗ Não cumpre" "Alterado face ao caso base"];
for k = 1:4, uilabel(gl, 'Text', '', 'BackgroundColor', cl(k,:));  uilabel(gl, 'Text', tx(k), 'FontSize', 11); end
botaoInfo(gl, @() "cores");

abrirEtapa();  atualizar();
fig.Visible = 'on';
% Funções de acesso, usadas nos testes automáticos
fig.UserData = struct('mudar', @mudar, 'repor', @repor, 'separador', @separador, 'grafico', @irGrafico, 'decisao', @irDecisao, 'verificacao', @irEtapa, 'info', @mostrarInfo, 'fechar', @fecharInfo, ...
                      'grupo', @grupo, 'parametro', @verParametro, 'editar', @editar, 'estado', @estado, 'passo', @passo, 'guardarGrafico', @guardarGrafico, 'mostrarBase', @() a1_saidas(Rb), ...
                      'guardar', @guardar, 'abrir', @abrir, 'exportar', @exportar, 'escreverExploracao', @escreverExploracao, 'escreverFolhas', @escreverFolhas, 'explorar', @explorarTeste, 'curva', @(j) escolherCurva(j), 'referencias', @verReferencias);
if nargout > 0, varargout{1} = fig; end

%% ---------------------------------------------------------------- Peças da interface
    function botaoInfo(pai, f)
        uibutton(pai, 'Text', 'i', 'FontName', 'Georgia', 'FontAngle', 'italic', 'FontWeight', 'bold', 'FontSize', 11, ...
                 'FontColor', cor.motor, 'BackgroundColor', 'w', 'Tooltip', 'Explicação', 'ButtonPushedFcn', @(~,~) alternarInfo(f()));
    end
    function t = cabecalho(pai, f)                      % título com o botão "i" à direita
        c = uigridlayout(pai, [1 2], 'ColumnWidth', {'1x', 20}, 'Padding', 0, 'ColumnSpacing', 4, 'BackgroundColor', 'w');
        t = uilabel(c, 'Text', '', 'FontWeight', 'bold', 'FontSize', 13);  botaoInfo(c, f);
    end

%% ---------------------------------------------------------------- Parâmetros
    function desenharParametros()
        if dg.Value > 0, idx = find(startsWith(string(P.campo), letras(dg.Value) + "."));
        else                                            % só os que mais mudam a figura ou o quadro aberto
            c = "w.massa w.energia w.trl w.co2 w.TRL_lh2";  if sel(eA) > 0, c = string(info(sel(eA)).campos); end
            idx = arrayfun(@(x) find(strcmp(P.campo, x)), split(c));
        end
        if ~ismember(iP, idx), iP = idx(1); end
        if dg.Value > 0, ge.RowHeight = {22, 26, '1x', 190, 34, 0}; else, ge.RowHeight = {22, 26, 24*numel(idx) + 30, 190, 34, '1x'}; end
        marcar();
    end
    function x = ler(q, i), c = split(P.campo{i}, '.');  x = q.(c{1}).(c{2}); end
    function x = dentro(x, i), x = min(max(x, P.minimo(i)), P.maximo(i)); end
    function x = redondo(x, i)                          % 200 passos entre o mínimo e o máximo
        s = (P.maximo(i) - P.minimo(i))/200;  n = floor(log10(s));  x = round(x, -n);
    end
    function marcar()
        x = arrayfun(@(i) ler(d,i), idx);  y = arrayfun(@(i) ler(base,i), idx);
        tp.Data = [P.nome(idx), cellstr(arrayfun(@(z) num(z,[]), x)), strrep(P.unidade(idx), '-', '')];  removeStyle(tp);
        addStyle(tp, uistyle('HorizontalAlignment', 'right'), 'column', 2);
        m = find(x ~= y);  if ~isempty(m), addStyle(tp, uistyle('BackgroundColor', cor.mudou, 'FontWeight', 'bold'), 'row', m); end
        m = find(~livre(idx));  if ~isempty(m), addStyle(tp, uistyle('FontColor', [.5 .5 .5], 'FontAngle', 'italic'), 'row', m); end
        m = find(x < P.minimo(idx) | x > P.maximo(idx));  if ~isempty(m), addStyle(tp, uistyle('BackgroundColor', cor.estado(3,:)), 'cell', [m 2*ones(numel(m),1)]); end
        n = sum(arrayfun(@(i) ler(d,i) ~= ler(base,i), 1:height(P)));
        bR.Enable = n > 0;  bR.Text = "Repor base";  if n > 0, bR.Text = "Repor base (" + n + ")"; end
        ficha();
    end
    function ficha()
        hp.HTMLSource = fichaHTML(iP);
        cs.Limits = limites(iP);  cs.Value = noCursor(ler(d,iP), iP);  cs.Visible = livre(iP);
    end
    function l = limites(i), l = [0 1];  if livre(i), l = [P.minimo(i) P.maximo(i)]; end, end      % o cursor não aceita uma gama nula
    function x = noCursor(x, i), if livre(i), x = dentro(x, i); else, x = 0.5; end, end
    function t = fichaHTML(i)
        u = "";  if P.unidade{i} ~= "-", u = " " + P.unidade{i}; end
        f = string(P.fonte{i});  F = a1_refs(f);
        if height(F) > 0                                % clicar na fonte mostra a referência completa
            c = "";  for j_ = 1:height(F), c = c + "<p><b>[" + F.n(j_) + "]</b> " + F.autores{j_} + " (" + F.ano{j_} + "). <i>" + F.titulo{j_} + "</i>. " + F.publicacao{j_} + ".</p>"; end
            f = "<details><summary>" + f + "</summary>" + c + "</details>";
        end
        onde = "";  if ~isempty(P.celula{i}), q_ = split(string(P.celula{i}), "!");  onde = linha("Excel", "Folha " + a1_nomes(q_(1)) + ", " + q_(2)); end
        fixo = "";  if ~livre(i), fixo = "<p><b>Parâmetro fixo.</b> " + gama(P.campo{i}).origem + "</p>"; end
        L_ = a1_lacunas(P.campo{i});  usa = "";  c_ = split(P.campo{i}, '.');  if isfield(R, 'lig') && ismember(P.campo{i}, {'t.zeta','c.npc','a.c_cr','a.f_H2','a.ig'}) && abs(R.d.(c_{1}).(c_{2}) - ler(d,i)) > 1e-9
            usa = linha("Valor efetivo", num(R.d.(c_{1}).(c_{2}), 4) + u + ", por acoplamento com os parâmetros alterados"); end
        de = "";  if livre(i), de = linha("Gama", num(P.minimo(i),[]) + " a " + num(P.maximo(i),[]) + u) + linha("Fonte da gama", gama(P.campo{i}).origem); end
        falta = "";  if height(L_) > 0 && livre(i), falta = linha("Sem relação documentada", "Efeito em: " + lower(join(string(L_.resultado), "; ")) + "."); end
        t = pagina("<h4>" + P.nome{i} + "</h4>" + fixo + "<p>" + descr(P.campo{i}) + "</p><table>" + usa + linha("Caso base", num(ler(base,i),[]) + u) + ...
            de + linha("Fonte do valor", f) + falta + onde + "</table>");
    end
    function escolherParametro(e)
        if isempty(e.Indices), return, end
        iP = idx(e.Indices(1,1));  ficha();
    end
    function editar(e)
        iP = idx(e.Indices(1));  x = str2double(strrep(strrep(char(e.NewData), ',', '.'), '−', '-'));
        if isnan(x), marcar();  uialert(fig, 'Introduzir um valor numérico, por exemplo 0,87.', 'Valor inválido', 'Icon', 'warning'); return, end
        mudar(P.campo{iP}, x);
    end
    function ok = mudar(campo, x)
        ok = false;  i = find(strcmp(P.campo, campo));
        if ~livre(i), marcar();  uialert(fig, gama(campo).origem, 'Parâmetro fixo', 'Icon', 'info'); return, end
        if x < P.minimo(i) - 1e-12 || x > P.maximo(i) + 1e-12
            marcar();  uialert(fig, "Gama documentada: " + num(P.minimo(i),[]) + " a " + num(P.maximo(i),[]) + ". Fonte: " + gama(campo).origem + ".", 'Valor fora da gama', 'Icon', 'warning'); return
        end
        antes = d;  c = split(campo, '.');  d.(c{1}).(c{2}) = x;
        try
            novo = a1_ligado(d);
            assert(todosReais(novo), 'o modelo não tem solução física para esta combinação de valores.');
            R = novo;  curva.i = 0;  atualizar();  ok = true;
        catch erro
            d = antes;  marcar();
            uialert(fig, "Valor rejeitado: " + erro.message, 'Sem solução', 'Icon', 'warning');
        end
    end
    function repor(), d = base;  R = Rb;  curva.i = 0;  atualizar(); end

%% ---------------------------------------------------------------- Mostrar resultados
    function atualizar()
        marcar();  V = a1_verifica(R);
        x = V.topo.txt(1,:);  b = Vb.topo.txt(1,:);  s = ["" "✓ " "! " "✗ "];  muda = any(x ~= b);
        t = s(V.topo.est + 1) + x;  if muda, t = [t; "base: " + b]; end
        tk.Data = cellstr(t);  removeStyle(tk);  addStyle(tk, uistyle('HorizontalAlignment', 'center'));  addStyle(tk, uistyle('FontWeight', 'bold'), 'row', 1);
        for k_ = find(V.topo.est > 0), addStyle(tk, uistyle('BackgroundColor', cor.estado(V.topo.est(k_),:)), 'cell', [1 k_]); end
        m = find(x ~= b);  if ~isempty(m), addStyle(tk, uistyle('BackgroundColor', cor.mudou), 'cell', [2*ones(numel(m),1) m(:)]); end
        av.Text = join(avisos(R.d, d), "   |   ");
        g.RowHeight(1:2) = {55 + 24*muda, 24*(strlength(av.Text) > 0)};
        mostrar();
    end
    function trocar()                                   % mudou de aba
        fecharInfo();  k_ = find(ab == tg.SelectedTab);
        if k_ < 8
            eA = k_;  if dg.Value > 0, dg.Value = eA; end
            abrirEtapa();
        else, criarExplorar();
        end
        pE.Visible = k_ < 8;  if ~isempty(pX), pX.Visible = k_ == 8;  gx.Visible = k_ == 8; end
        ge.Visible = k_ < 8;  mostrar();
    end
    function abrirEtapa()                               % pergunta e lista de figuras da etapa aberta
        to.Text = et(eA).objetivo;  n_ = figs{eA};  x = strings(1, numel(n_));
        for k_ = 1:numel(n_)
            if n_(k_) < 1, x(k_) = nomeQ(1 - n_(k_)); else, x(k_) = "Fig. " + info(n_(k_)).num + "  " + info(n_(k_)).titulo; end
        end
        lg.Items = x;  lg.ItemsData = n_;  lg.Value = sel(eA);  desenharParametros();
    end
    function mostrar()
        k_ = find(ab == tg.SelectedTab);
        if k_ < 8, mostrarEtapa(); else, prepararExplorar(); end
    end
    function c = atual()                                % chave da explicação do que está à vista
        c = "fig" + sel(eA);  if sel(eA) < 1, c = "dec_" + quadros(1 - sel(eA)); end
    end
    function mostrarEtapa()
        n_ = sel(eA);  nf.Text = find(figs{eA} == n_) + " de " + numel(figs{eA});  quadro = n_ < 1;
        bG.Visible = ~quadro;  gr.Visible = ~quadro;  pf.Visible = ~quadro;
        if ~isempty(tD), tD.Visible = quadro; end
        if quadro, mostrarQuadro(1 - n_);
        else
            pE.RowHeight{3} = '1x';
            mostrarResultados();
            nG = n_;  i = a1_grafico(ax, nG, R);  ax.Toolbar.Visible = 'off';
            leitura = i.resultado + " " + i.leitura;  tl.Text = i.resultado;
        end
        if startsWith(chave, "fig") || startsWith(chave, "dec"), mostrarInfo(atual()); end
    end
    function mostrarResultados()
        q_ = V.etapa(eA);  m = find(q_.txt(:,2) ~= Vb.etapa(eA).txt(:,2));
        c = 2 + any(q_.est);                            % sem limites não se mostra a coluna
        cab_ = {'Resultado','Valor','Limite'};  w = {'1x', 78, 58};
        te.Data = cellstr(q_.txt(:,1:c));  te.ColumnName = cab_(1:c);  te.ColumnWidth = w(1:c);  gr.RowHeight{2} = 24*size(q_.txt,1) + 28;  removeStyle(te);
        addStyle(te, uistyle('HorizontalAlignment', 'center'), 'column', 2:c);  addStyle(te, uistyle('FontWeight', 'bold'), 'column', 2);
        if ~isempty(m), addStyle(te, uistyle('BackgroundColor', cor.mudou), 'cell', [m ones(numel(m),1)]); end
        pintar(te, q_.est(:), 2);
    end
    function pintar(t, est, col)                        % verde, amarelo e vermelho; col: coluna, ou [] se est for a tabela toda
        for s = 1:3
            [a, b] = find(est == s);  if ~isempty(col), b = col*ones(size(a)); end
            if ~isempty(a), addStyle(t, uistyle('BackgroundColor', cor.estado(s,:)), 'cell', [a(:) b(:)]); end
        end
    end
    function mostrarQuadro(k)
        if isempty(tD), tD = uitable(pE, 'RowName', {}, 'FontSize', 13, 'SelectionHighlight', 'off');  tD.Layout.Row = 3;  tD.Layout.Column = [1 2]; end
        w = {{'1x',100,110,110,110,110}, {'1x',100,130,130,130}, {'1x',110,110,110,120,120}, {'1x',110,110,110,120}, {'1x',90,100,100,120,200}};
        q_ = V.(quadros(k));  n = numel(q_.cab);  removeStyle(tD);
        tD.Data = cellstr(q_.txt);  tD.ColumnName = cellstr(q_.cab);  tD.ColumnWidth = w{k};
        addStyle(tD, uistyle('HorizontalAlignment', 'center'), 'column', 2:n-(k == 5));  pintar(tD, q_.est, []);
        if k < 3, addStyle(tD, uistyle('FontWeight', 'bold'), 'row', size(q_.txt,1)); else, addStyle(tD, uistyle('FontWeight', 'bold'), 'column', n-(k == 5)); end
        pE.RowHeight{3} = 25*size(q_.txt,1) + 32;  leitura = q_.frase;  tl.Text = q_.frase;       % a conclusão fica logo por baixo
    end
    function escolherGrafico()
        sel(eA) = lg.Value;  if dg.Value == 0, desenharParametros(); end
        mostrar();
    end
    function passo(k)                                   % setas: figura anterior e seguinte
        n_ = figs{eA};  j_ = mod(find(n_ == sel(eA)) - 1 + k, numel(n_)) + 1;  lg.Value = n_(j_);  escolherGrafico();
    end
    function irEtapa(e)                                 % clique numa verificação de cima
        if isempty(e.Indices), return, end
        tg.SelectedTab = ab(V.topo.etapa(e.Indices(1,2)));  trocar();
    end

%% ---------------------------------------------------------------- Explicações (botão "i"): ocupam o lugar dos parâmetros
    function alternarInfo(c)
        if chave == c, fecharInfo(); else, mostrarInfo(c); end
    end
    function fecharInfo()
        if chave == "", return, end
        chave = "";  gi.Visible = 'off';  if tg.SelectedTab == ab(8), gx.Visible = 'on'; else, ge.Visible = 'on'; end
    end
    function mostrarInfo(c)
        if isempty(gi)
            gi = uigridlayout(g, [2 2], 'RowHeight', {22, '1x'}, 'ColumnWidth', {'1x', 60}, 'Padding', 0, 'RowSpacing', 6, 'ColumnSpacing', 4, 'BackgroundColor', cor.fundo, 'Visible', 'off');
            gi.Layout.Row = [1 4];  gi.Layout.Column = 1;
            uilabel(gi, 'Text', 'Explicação', 'FontWeight', 'bold', 'FontSize', 14);  uibutton(gi, 'Text', 'Fechar', 'FontSize', 11, 'ButtonPushedFcn', @(~,~) fecharInfo());
            hi = uihtml(gi);  hi.Layout.Column = [1 2];
        end
        c = string(c);  chave = c;  hi.HTMLSource = pagina(texto(c));  ge.Visible = 'off';  if ~isempty(gx), gx.Visible = 'off'; end, gi.Visible = 'on';
    end
    function t = texto(c)
        mg = V.margens;
        if startsWith(c, "fig")
            q_ = info(str2double(extractAfter(c, 3)));
            t = "";  if c == "fig" + nG, t = bloco("Resultado", leitura); end
            t = t + bloco("Descrição", q_.mostra) + bloco("Leitura", q_.ler) + bloco("Análise", q_.comp) + bloco("Limitações", q_.nota) ;
            return
        end
        if startsWith(c, "etapa")
            E = et(str2double(extractAfter(c, 5)));
            t = bloco("Objetivo", E.objetivo) + bloco("Entradas", maiuscula(E.recebe) + ".") + bloco("Método", E.calculo) + bloco("Saídas", maiuscula(E.passa) + ".") + bloco("Limitações", E.atencao);  return
        end
        switch c
            case "dec_req", t = bloco("Descrição", "Verificação das restrições de massa e de volume de cada arquitetura.") + ...
                    bloco("Leitura", "Verde cumpre, amarelo cumpre com menos de 10 % de folga, vermelho não cumpre. A última linha resume os quatro primeiros requisitos.") + ...
                    bloco("Análise", "A elétrica é excluída pela massa da bateria. O LH₂ e a híbrida cumprem no cenário central, mas não no adverso. A SAF cumpre em ambos.") + ...
                    bloco("Limitações", "A linha relativa à tecnologia atual é informativa e não entra na conclusão. Só é recomendada uma arquitetura que cumpra nos cenários central e adverso.");
            case "dec_mat", t = bloco("Descrição", "Pontuação de cada arquitetura por critério e pontuação global.") + ...
                    bloco("Leitura", "A pontuação é 1 na melhor alternativa. Verde: melhor valor do critério. Amarelo: diferença até 0,10. Vermelho: diferença superior a 0,10. Pontuação global: soma dos produtos peso × pontuação.") + ...
                    bloco("Análise", "A massa e a energia diferenciam pouco as alternativas. O TRL favorece a SAF e o CO₂ favorece o LH₂.") + ...
                    bloco("Limitações", "Nesta tabela, o vermelho indica pontuação inferior e não incumprimento. Os pesos resultam da ordem de importância definida pelo grupo, pelo método rank-sum. O CO₂ é expresso em gCO₂e por MJ, para não duplicar o critério da energia.");
            case "dec_cen", t = bloco("Descrição", "Pontuação em oito cenários de pesos: base, peso dominante × 0,8 e × 1,2, três prioridades e dois cenários adicionais.") + ...
                    bloco("Leitura", "Diferença: pontuação de " + V.cen.escolha + " menos a melhor das restantes. Verde: superior a 0,05. Amarelo: até 0,05. Vermelho: outra arquitetura tem maior pontuação.") + ...
                    bloco("Análise", "A ordenação só se altera com prioridade à sustentabilidade, com um peso de 60 % para o CO₂.") + ...
                    bloco("Limitações", "Diferenças de poucas centésimas não são significativas. A pontuação não substitui as restrições de massa e volume.");
            case "dec_met", t = bloco("Descrição", "Pontuação com os mesmos pesos e cinco métodos de agregação dos critérios.") + ...
                    bloco("Leitura", "Verde: mantém-se a arquitetura com maior pontuação. Vermelho: altera-se. A primeira linha é o método adotado no projeto.") + ...
                    bloco("Análise", "Na normalização mínimo-máximo, o melhor valor é 1 e o pior é 0, mesmo para diferenças de 3 %. Com a híbrida incluída, a diferença de massa entre SAF e LH₂ perde relevância e as pontuações são equivalentes. Só com as finalistas, a SAF tem uma vantagem clara.") + ...
                    bloco("Limitações", "A híbrida é dominada pelo LH₂ em massa e energia. A alteração da ordenação por inclusão de uma alternativa dominada é uma limitação conhecida deste método (inversão de ordem).");
            case "dec_mar", t = bloco("Descrição", "Folga entre o valor adotado e o limiar de incumprimento de um requisito ou de alteração da pontuação.") + ...
                    bloco("Leitura", "Folga positiva: limiar não atingido. Amarelo: folga reduzida. A última coluna indica a consequência de ultrapassar o limiar.") + ...
                    bloco("Análise", "Os parâmetros mais críticos são o TRL do LH₂, o peso do CO₂, a temperatura do metal da pá e a potência com um motor inoperativo.") + ...
                    bloco("Limitações", "Cada folga admite que os restantes parâmetros se mantêm constantes. O LH₂ só pode ser recomendado se também cumprir o limite de massa no cenário adverso.");
            case "cores", t = bloco("Código de cores", "Verde: cumpre. Vermelho: não cumpre. Amarelo: cumpre com folga inferior a:") + "<table>" + ...
                    linha("Massa", "10 % da massa disponível (" + num(mg.massa,0) + " kg)") + linha("Volume", "10 % do limite (" + num(mg.vol,1) + " m³)") + linha("Potência", "5 % da exigida") + ...
                    linha("Metal da pá", "25 K") + linha("Pontuação", "0,05 pontos") + linha("Pesos", "5 pontos percentuais") + linha("TRL", "1 nível") + linha("Eficiência da hélice", "0,05") + "</table>" + ...
                    bloco("Cores nos gráficos", "Cada cor representa sempre a mesma grandeza, na interface e no Excel. O tom claro identifica a segunda condição, por exemplo o caso adverso.") + "<table>" + ...
                    cx(cor.saf, "SAF") + cx(cor.lh2, "LH₂") + cx(cor.hib, "Híbrida") + cx(cor.motor, "Motor do projeto: potência, energia, combustível e consumo") + cx(cor.real, "Motores reais, massa da turbina e critério da massa") + ...
                    cx(cor.tanque, "Sistema de LH₂: tanque, alimentação, permutador") + cx(cor.bat, "Bateria e sistema elétrico") + cx(cor.trl, "TRL") + cx(cor.co2, "CO₂") + cx(cor.cd0, "C_D0") + cx(cor.helice, "Eficiência da hélice") + ...
                    cx(cor.cantera, "Modelos de validação: cp variável e Cantera") + linha("Losango preto", "Ponto de projeto") + linha("Tracejado vermelho", "Limite") + "</table>" + ...
                    bloco("Limitações", "Estes valores são uma convenção de leitura da interface. Não constam do guião e não alteram os cálculos nem a decisão.");
            case "explorar", t = bloco("Descrição", "Propagação da variação de um parâmetro a todos os resultados do projeto, por efeito direto e indireto. Exemplo: TIT → ar mínimo da pá → ciclo → consumo → combustível → tanque → folga → decisão.") + ...
                    bloco("Utilização", "Selecionar a etapa, o parâmetro e o valor, e premir Calcular. As alterações são cumulativas. A seleção de um resultado apresenta a sua variação em toda a gama. A opção Parâmetro secundário repete a curva para três valores de outro parâmetro.") + ...
                    "<h4>Coluna Diferença</h4><table>" + linha("Azul", "Valor alterado face ao caso base") + linha("Vermelho", "Valor em ensaio fora do limite") + linha("Independente", "O resultado não depende do parâmetro") + linha("Sem variação", "Existe dependência, mas o resultado não varia neste valor") + ...
                    linha("Não documentada", "É expectável uma dependência, sem relação quantificada nas fontes") + linha("*", "Variação parcial: uma das dependências não está documentada") + "</table>" + ...
                    bloco("Relações incluídas", "Eficiência do compressor em função da altura das pás; ar mínimo de arrefecimento; consumo real do PT6A-67D corrigido pelo ciclo à carga de cruzeiro; energia consumida pelo LH₂; massa do tanque em função da área e do isolamento. A soma dos pesos da decisão mantém-se igual a 1.") + ...
                    bloco("Limitações", "Cada parâmetro varia apenas na gama documentada. Os requisitos, as constantes e os parâmetros sem gama publicada são fixos. No caso base, os valores coincidem com os do Excel. Os restantes casos são exploratórios e não alteram a decisão do projeto.");
        end
    end


%% ---------------------------------------------------------------- Lista das referências, numa janela à parte
    function f = verReferencias()
        F = a1_refs();  f = uifigure('Name', 'Referências (numeração da folha Referências do Excel)', 'Color', 'w', 'Position', [80 80 1100 620]);
        gx = uigridlayout(f, [2 1], 'RowHeight', {26, '1x'}, 'BackgroundColor', 'w');
        tx = uitable(gx, 'ColumnName', {'N.º','Autores','Ano','Título','Publicação','Aplicação ao projeto'}, 'RowName', {}, 'ColumnWidth', {42,230,60,'1x',250,150});  tx.Layout.Row = 2;
        X = [cellstr(string(F.n)) F.autores F.ano F.titulo F.publicacao F.aplicacao];  tx.Data = X;
        cx_ = uieditfield(gx, 'Placeholder', 'Pesquisar por autor, título ou número', 'ValueChangingFcn', @(~,e) filtrar(e.Value));  cx_.Layout.Row = 1;
        function filtrar(s), tx.Data = X(any(contains(X, s, 'IgnoreCase', true), 2), :); end
    end

%% ---------------------------------------------------------------- Explorar: muda-se um parâmetro e vê-se até onde chega o efeito
    function criarExplorar()
        if ~isempty(pX), return, end
        pX = uigridlayout(g, [5 2], 'ColumnWidth', {'1x', 350}, 'RowHeight', {24, 30, 30, '1x', 40}, 'Padding', [12 10 12 8], 'RowSpacing', 8, 'ColumnSpacing', 16, 'BackgroundColor', 'w', 'Visible', 'off');  pX.Layout.Row = 4;  pX.Layout.Column = 2;
        q_ = uigridlayout(pX, [1 2], 'ColumnWidth', {'1x', 22}, 'Padding', 0, 'ColumnSpacing', 4, 'BackgroundColor', 'w');  q_.Layout.Column = [1 2];
        uilabel(q_, 'Text', 'Propagação da variação de um parâmetro no projeto', 'FontSize', 15, 'FontWeight', 'bold');  botaoInfo(q_, @() "explorar");
        % Escolher: etapa, parâmetro e valor
        q_ = uigridlayout(pX, [1 7], 'ColumnWidth', {200, '1x', 40, 90, 70, 100, 72}, 'Padding', 0, 'ColumnSpacing', 6, 'BackgroundColor', 'w');  q_.Layout.Row = 2;  q_.Layout.Column = [1 2];
        x1 = uidropdown(q_, 'Items', (1:7) + ". " + string({et.aba}), 'ItemsData', 1:7, 'FontSize', 13, 'Tooltip', 'Etapa do parâmetro', 'ValueChangedFcn', @(~,~) escolherGrupo());
        x2 = uidropdown(q_, 'FontSize', 13, 'Tooltip', 'Parâmetro a variar', 'ValueChangedFcn', @(s,~) escolherExplorar(s.Value));
        uilabel(q_, 'Text', 'Valor', 'HorizontalAlignment', 'right');
        x3 = uieditfield(q_, 'numeric', 'ValueDisplayFormat', '%.6g', 'FontSize', 13, 'ValueChangedFcn', @(s,~) porValor(s.Value));  x4 = uilabel(q_, 'Text', '');
        x5 = uibutton(q_, 'Text', 'Calcular', 'FontWeight', 'bold', 'FontSize', 13, 'ButtonPushedFcn', @(~,~) correr());
        x9 = uibutton(q_, 'Text', 'Guardar', 'FontSize', 11, 'Tooltip', 'Guardar o gráfico à vista (PNG ou PDF)', 'Enable', 'off', 'ButtonPushedFcn', @(~,~) guardarCurva());
        % A gama, dividida em pontos
        q_ = uigridlayout(pX, [1 4], 'ColumnWidth', {70, '1x', 70, 250}, 'Padding', 0, 'ColumnSpacing', 10, 'BackgroundColor', 'w');  q_.Layout.Row = 3;  q_.Layout.Column = [1 2];
        x6 = uilabel(q_, 'Text', '', 'HorizontalAlignment', 'right');  x7 = uislider(q_, 'MajorTickLabels', {}, 'MinorTicks', [], 'Tooltip', 'Cada divisão é um ponto da gama', 'ValueChangedFcn', @(s,~) porValor(pontoPerto(s.Value)));
        x8 = uilabel(q_, 'Text', '');
        fx = uidropdown(q_, 'Items', {'Mostrar: resultados alterados','Mostrar: todos os resultados'}, 'ItemsData', [0 1], 'Value', 0, 'ValueChangedFcn', @(~,~) mostrarExplorar());
        % Resultados à esquerda; à direita, a curva do resultado escolhido
        tx = uitable(pX, 'ColumnName', {'Resultado','Base','Ensaio','Diferença','%'}, 'RowName', {}, 'ColumnWidth', {'1x', 66, 66, 96, 48}, 'CellSelectionCallback', @(~,e) escolherLinha(e));  tx.Layout.Row = 4;  tx.Layout.Column = 1;
        q_ = uigridlayout(pX, [4 1], 'RowHeight', {22, '1x', 26, 52}, 'Padding', 0, 'RowSpacing', 6, 'BackgroundColor', 'w');  q_.Layout.Row = 4;  q_.Layout.Column = 2;
        lx = uilabel(q_, 'Text', '', 'FontWeight', 'bold', 'FontSize', 13);  qx = uigridlayout(q_, [1 1], 'Padding', 0, 'BackgroundColor', 'w', 'Visible', 'off');  axx = uiaxes(qx);
        q2 = uigridlayout(q_, [1 2], 'ColumnWidth', {132, '1x'}, 'Padding', 0, 'BackgroundColor', 'w');  uilabel(q2, 'Text', 'Parâmetro secundário');
        d2 = uidropdown(q2, 'Items', ["nenhum"; string(P.nome(livre))], 'ItemsData', [0; find(livre)], 'Value', 0, 'Tooltip', 'Repete a curva para três valores de um segundo parâmetro', 'ValueChangedFcn', @(~,~) cruzar());
        nx = uilabel(q_, 'Text', '', 'WordWrap', 'on', 'VerticalAlignment', 'top', 'FontColor', [.3 .3 .3]);
        sx = uilabel(pX, 'Text', '', 'WordWrap', 'on', 'FontSize', 14, 'FontWeight', 'bold', 'VerticalAlignment', 'top');  sx.Layout.Row = 5;  sx.Layout.Column = [1 2];
        % No lugar da lista de parâmetros: o que está em ensaio e a descrição do parâmetro
        gx = uigridlayout(g, [4 1], 'RowHeight', {22, 150, 26, '1x'}, 'Padding', 0, 'RowSpacing', 6, 'BackgroundColor', cor.fundo, 'Visible', 'off');  gx.Layout.Row = [1 4];  gx.Layout.Column = 1;
        uilabel(gx, 'Text', 'Alterações em ensaio', 'FontWeight', 'bold', 'FontSize', 14);
        ta = uitable(gx, 'ColumnName', {'Parâmetro','Base','Ensaio'}, 'RowName', {}, 'ColumnWidth', {'1x', 62, 62}, 'SelectionHighlight', 'off');
        bL = uibutton(gx, 'Text', 'Repor o caso base', 'FontSize', 11, 'ButtonPushedFcn', @(~,~) repor());  hx = uihtml(gx);
    end
    function escolherGrupo()
        k_ = find(startsWith(string(P.campo), letras(x1.Value) + "."));  k_ = [k_(livre(k_)); k_(~livre(k_))];  iX = k_(1);  prepararExplorar();
    end
    function escolherExplorar(i), iX = i;  prepararExplorar(); end
    function prepararExplorar()                         % pôr à vista o parâmetro escolhido, ainda sem calcular
        c_ = char(P.campo{iX});  x1.Value = find(letras == c_(1));  k_ = find(startsWith(string(P.campo), c_(1) + "."));  k_ = [k_(livre(k_)); k_(~livre(k_))];
        n_ = string(P.nome(k_));  n_(~livre(k_)) = n_(~livre(k_)) + "  (fixo)";  x2.Items = n_;  x2.ItemsData = k_;  x2.Value = iX;
        u_ = P.unidade{iX};  if u_ == "-", u_ = ''; end, x4.Text = u_;  px = pontos(iX);
        x6.Text = num(P.minimo(iX), []);  x8.Text = num(P.maximo(iX), []);  if ~livre(iX), x6.Text = "";  x8.Text = ""; end
        x7.MajorTicks = [];  x7.Limits = limites(iX);  if livre(iX), x7.MajorTicks = px;  x7.MajorTickLabels = {}; end
        porValor(ler(d, iX));  x3.Enable = livre(iX);  x7.Visible = livre(iX);  x5.Enable = livre(iX);
        hx.HTMLSource = fichaHTML(iX);  if curva.i ~= iX, curva.i = 0;  d2.Value = 0; end
        mostrarExplorar();
    end
    function p = pontos(i)                              % 13 pontos na gama, com o valor do projeto incluído; inteiros quando é o caso
        p = linspace(P.minimo(i), P.maximo(i), 13);  if ~livre(i), return, end
        if any(strcmp(P.campo{i}, {'t.n_furos','w.TRL_saf','w.TRL_lh2','w.TRL_hib'})), p = ceil(P.minimo(i)):floor(P.maximo(i)); end
        [~, k_] = min(abs(p - ler(base, i)));  p(k_) = ler(base, i);
    end
    function x = pontoPerto(x), [~, k_] = min(abs(px - x));  x = px(k_); end
    function porValor(x), x3.Value = x;  x7.Value = noCursor(x, iX); end
    function correr()
        if x3.Value < P.minimo(iX) || x3.Value > P.maximo(iX)
            uialert(fig, "Gama documentada: " + num(P.minimo(iX),[]) + " a " + num(P.maximo(iX),[]) + ".", 'Valor inválido', 'Icon', 'warning');  porValor(ler(d, iX));  return
        end
        fig.Pointer = 'watch';  x5.Text = 'A calcular…';  drawnow;  limpo = onCleanup(@() pronto());
        d2.Value = 0;  curva = struct('i', 0, 'x', [], 'Y', {{}}, 'nome', "", 'sel', curva.sel);
        if ~mudar(P.campo{iX}, x3.Value), return, end
        curva.x = unique([px x3.Value]);  curva.Y = {percorrer(d, curva.x)};  curva.i = iX;
        mostrarExplorar();
    end
    function pronto(), fig.Pointer = 'arrow';  x5.Text = 'Calcular'; end
    function Y = percorrer(q, x)                        % todos os resultados em cada ponto da gama
        Y = nan(height(sB), numel(x));  c_ = split(P.campo{iX}, '.');
        for k_ = 1:numel(x)
            q.(c_{1}).(c_{2}) = x(k_);
            try, r = a1_ligado(q);  if todosReais(r) && r.lig.z_min < 0.2, Y(:,k_) = a1_saidas(r).valor; end, catch, end   % sem solução física: buraco na curva
        end
    end
    function cruzar()                                   % a mesma gama, com três valores de outro parâmetro
        if curva.i == 0 || d2.Value == iX, d2.Value = 0;  if curva.i > 0, desenharCurva(); end, return, end
        i2 = d2.Value;  curva.Y = curva.Y(1);  curva.nome = "";
        if i2 > 0
            fig.Pointer = 'watch';  drawnow;  limpo = onCleanup(@() pronto());  c_ = split(P.campo{i2}, '.');  v_ = unique([P.minimo(i2) ler(d,i2) P.maximo(i2)]);  Y = cell(1, numel(v_));
            for k_ = 1:numel(v_), q = d;  q.(c_{1}).(c_{2}) = v_(k_);  Y{k_} = percorrer(q, curva.x); end
            curva.Y = Y;  curva.nome = arrayfun(@(z) num(z,[]), v_) + " " + strrep(P.unidade{i2}, '-', '');
        end
        desenharCurva();
    end
    function [e, L] = situacao(s)                       % 0 ainda não se calculou, 1 muda, 2 igual neste valor, 3 não depende, 4 sem fonte, 5 muda mas falta uma ligação
        L = a1_lacunas(P.campo{iX});  mexe = abs(s.valor - sB.valor) >= 0.5*10.^-s.casas;  e = ones(height(s), 1);
        if curva.i > 0, y = curva.Y{1};  var = max(y, [], 2) - min(y, [], 2) > 1e-9*max(1, max(abs(y), [], 2)); else, var = mexe; end
        e(~mexe & var) = 2;  e(~mexe & ~var) = 3;  f = ismember(s.nome, string(L.resultado)) & livre(iX);  e(f & e == 3) = 4;  e(f & e < 3) = 5;
        if curva.i == 0, e(~mexe) = 0;  e(mexe) = 1; end
    end
    function mostrarExplorar()
        s = a1_saidas(R);  s = a1_saidas(R);  e = situacao(s);  parado = isequaln(d, base);  ver = fx.Value == 1 | e == 1 | (ismember(e, [4 5]) & curva.i > 0) | (parado & (curva.i == 0 | e == 2));  D = cell(0,5);  lin = zeros(0,1);  cb = [];  est = zeros(0,2);
        for k_ = 1:7
            m = find(s.etapa == k_ & ver);  if isempty(m), continue, end
            D(end+1,:) = {char(k_ + ". " + et(k_).aba) '' '' '' ''};  lin(end+1,1) = 0;  cb(end+1) = size(D,1); %#ok<AGROW>
            for j_ = m'
                un = "";  if s.unidade(j_) ~= "", un = "  (" + s.unidade(j_) + ")"; end
                b = sB.valor(j_);  x = s.valor(j_);  df = "";  pc = "";
                switch e(j_)
                    case {1, 5}, df = sinal(x - b, s.casas(j_));  if abs(b) > 1e-9 && s.limite(j_) ~= 0 && s.unidade(j_) ~= "%", pc = sinal(100*(x/b - 1), 1); end
                        if e(j_) == 5, df = df + " *"; end
                    case 2, df = "sem variação";
                    case 3, df = "independente";
                    case 4, df = "não document.";
                end
                D(end+1,:) = {char("    " + s.nome(j_) + un) char(num(b, s.casas(j_))) char(num(x, s.casas(j_))) char(df) char(pc)};  lin(end+1,1) = j_; %#ok<AGROW>
                if ismember(e(j_), [1 5]), est(end+1,:) = [size(D,1) 1]; elseif e(j_) == 4, est(end+1,:) = [size(D,1) 2]; end %#ok<AGROW>
                fora = (x - s.limite(j_))*s.sentido(j_) < 0 & s.sentido(j_) ~= 0;  if fora, est(end+1,:) = [size(D,1) 3]; end %#ok<AGROW>
            end
        end
        tx.Data = D;  linhas = lin;  removeStyle(tx);  addStyle(tx, uistyle('HorizontalAlignment', 'center'), 'column', 2:5);
        if ~isempty(cb), addStyle(tx, uistyle('BackgroundColor', cor.barra, 'FontWeight', 'bold'), 'row', cb); end
        cc = [cor.mudou; .90 .86 .95; cor.estado(3,:)];  cl_ = [4 4 3];      % azul: mudou · lilás: sem fonte · vermelho: passa o limite
        for j_ = 1:3, m = est(est(:,2) == j_, 1);  if ~isempty(m), addStyle(tx, uistyle('BackgroundColor', cc(j_,:)), 'cell', [m cl_(j_)*ones(numel(m),1)]); end, end
        m = find(ismember(string(D(:,4)), ["independente" "sem variação"]));  if ~isempty(m), addStyle(tx, uistyle('FontColor', [.55 .55 .55]), 'cell', [repmat(m,2,1) repelem([3;4], numel(m))]); end
        % O que está em ensaio
        A = cell(0,3);  for j_ = 1:height(P), x = ler(d,j_);  y = ler(base,j_);  if x ~= y, A(end+1,:) = {P.nome{j_}, char(num(y,[])), char(num(x,[]))}; end, end %#ok<AGROW>
        ta.Data = A;  removeStyle(ta);  addStyle(ta, uistyle('HorizontalAlignment', 'center'), 'column', 2:3);  bL.Enable = ~isempty(A);
        % Uma frase com o essencial
        if ~livre(iX), sx.Text = "Parâmetro fixo. " + gama(P.campo{iX}).origem;
        elseif curva.i == 0
            sx.Text = "Definir o valor e premir Calcular.";  if ~isempty(A), sx.Text = "A tabela apresenta o efeito das alterações em ensaio. " + sx.Text; end
        else
            n_ = sum(ismember(e, [1 5]));  dep = sum(ismember(e, [1 2 5]));
            if dep == 0, t = "Parâmetro informativo, sem influência nos resultados apresentados.";
            elseif isequaln(d, base), t = "Valor do projeto. O parâmetro influencia " + dep + " dos " + height(s) + " resultados.";
            elseif n_ == 1, t = "Alterado 1 de " + height(s) + " resultados.";
            else, t = "Alterados " + n_ + " de " + height(s) + " resultados."; end
            if any(e >= 4), t = t + " Dependências não documentadas: " + sum(e >= 4) + "."; end
            a = R.W.escolha;  p_ = R.W.melhor(1);           % primeiro as restrições, depois a pontuação
            if a == "Nenhuma", t = t + " Nenhuma arquitetura cumpre as restrições nos cenários central e adverso.";
            elseif a == Rb.W.escolha, t = t + " Arquitetura recomendada: " + a + " (sem alteração).";
            else, t = t + " A arquitetura recomendada passa a " + a + "."; end
            if a ~= "Nenhuma" && p_ ~= a, t = t + " A maior pontuação é a de " + p_ + ", que não cumpre as restrições no cenário adverso."; end
            if R.lig.z_min >= 0.2, t = t + " A pá não é arrefecível nestas condições: os valores não correspondem a um motor exequível."; end
            sx.Text = t;
        end
        if curva.i > 0                                  % curva a mostrar: a última escolhida ou a que mais muda
            if curva.sel == 0 || ~ismember(e(curva.sel), [1 2 4 5])
                r = abs(s.valor - sB.valor)./max(abs(sB.valor), 1e-9);  r(~ismember(e, [1 5]) | s.limite == 0) = -1;  [q_, curva.sel] = max(r);
                pr = ["Massa SAF: propulsão e energia" "Massa LH₂: propulsão e energia" "Folga da SAF, adverso" "Diferença de pontuação SAF − LH₂"];     % primeiro as que interessam à decisão
                for j_ = 1:4, m = find(s.nome == pr(j_));  if ismember(e(m), [1 2 5]), curva.sel = m;  q_ = 1;  break, end, end
                if q_ < 0, curva.sel = find(s.nome == pr(1)); end
            end
            desenharCurva();
        else, qx.Visible = 'off';  x9.Enable = 'off';  lx.Text = "";  nx.Text = ""; end
        end
    function escolherLinha(e)
        if isempty(e.Indices), return, end
        j_ = linhas(e.Indices(1,1));  if j_ > 0, curva.sel = j_;  desenharCurva(); end
    end
    function desenharCurva()
        s = a1_saidas(R);  j_ = curva.sel;  if j_ == 0, return, end
        [e, L] = situacao(s);  m = find(strcmp(L.resultado, s.nome(j_)), 1);
        lx.Text = s.nome(j_);  nx.Text = "";
        if curva.i == 0, qx.Visible = 'off';  return, end
        switch e(j_)
            case 1, nx.Text = "Losango: ponto de projeto. Círculo: valor em ensaio.";
            case 2, nx.Text = "Sem variação neste valor; o resultado varia noutros pontos da gama.";
            case 3, nx.Text = "O resultado é independente deste parâmetro em toda a gama.";
            case 4, nx.Text = "Dependência não documentada. " + L.motivo{m};
            case 5, nx.Text = "* Dependência parcialmente documentada. " + L.motivo{m};
        end
        if numel(curva.Y) > 1, nx.Text = "Curvas para três valores de: " + P.nome{d2.Value} + ". " + nx.Text;  nx.Text = strrep(nx.Text, " Losango: ponto de projeto. Círculo: valor em ensaio.", ""); end
        if any(cellfun(@(z) any(isnan(z(j_,:))), curva.Y)), nx.Text = nx.Text + " Os pontos sem solução física não são representados."; end
        qx.Visible = 'on';  x9.Enable = 'on';  cla(axx, 'reset');  a = axx;  hold(a, 'on');  a.Toolbar.Visible = 'off';
        a.FontName = 'Arial';  a.FontSize = 10;  a.Box = 'on';  a.XGrid = 'on';  a.YGrid = 'on';  a.GridLineStyle = ':';  a.GridAlpha = .35;  a.XColor = cor.tinta;  a.YColor = cor.tinta;
        n_ = numel(curva.Y);  cc = [cor.motor_c; cor.motor; cor.tinta];  if n_ == 1, cc = cor.motor; end, h = gobjects(1, n_);  sb = 'os^';  y = [];
        for k_ = 1:n_, y_ = curva.Y{k_}(j_,:);  y = [y y_];  h(k_) = plot(a, curva.x, y_, ['-' sb(k_)], 'Color', cc(k_,:), 'LineWidth', 1.6, 'MarkerSize', 5, 'MarkerFaceColor', cc(k_,:)); end %#ok<AGROW>
        if n_ == 1
            plot(a, ler(base,iX), sB.valor(j_), 'd', 'MarkerSize', 11, 'MarkerFaceColor', cor.tinta, 'MarkerEdgeColor', cor.bordo);
            if ler(d,iX) ~= ler(base,iX), plot(a, ler(d,iX), s.valor(j_), 'o', 'MarkerSize', 11, 'MarkerFaceColor', 'w', 'MarkerEdgeColor', cor.tinta, 'LineWidth', 2); end
            y = [y sB.valor(j_) s.valor(j_)];
        else, legend(a, h, cellstr(curva.nome), 'Location', 'northoutside', 'Orientation', 'horizontal', 'Box', 'off', 'FontSize', 9); end
        lim = s.limite(j_);  w = [min(y) max(y)];  if diff(w) < 1e-6*max(1, abs(w(2))), w = w + [-1 1]*max(0.05*abs(w(1)), 10^-s.casas(j_)); end
        if ~isnan(lim) && lim > w(1) - 1.5*diff(w) && lim < w(2) + 1.5*diff(w), w = [min(w(1), lim) max(w(2), lim)];  yline(a, lim, '--', 'Limite', 'Color', cor.lim, 'LineWidth', 1.4, 'FontSize', 9); end
        ylim(a, w + [-.1 .1]*diff(w));  xlim(a, [P.minimo(iX) P.maximo(iX)] + [-.03 .03]*(P.maximo(iX) - P.minimo(iX)));
        u_ = "";  if P.unidade{iX} ~= "-", u_ = " (" + P.unidade{iX} + ")"; end, xlabel(a, strrep(P.nome{iX}, '_', '\_') + u_);
        if s.unidade(j_) ~= "", ylabel(a, s.unidade(j_)); end
        hold(a, 'off');  drawnow limitrate;  virgula(a);
    end
    function guardarCurva()
        [f, p] = uiputfile({'*.png';'*.pdf'}, 'Guardar gráfico', char("explorar_" + strrep(P.campo{iX}, '.', '_') + ".png"));  figure(fig);
        if f == 0, return, end
        title(axx, strrep(sB.nome(curva.sel), '_', '\_'));  exportgraphics(axx, fullfile(p,f), 'Resolution', 300, 'BackgroundColor', 'white');  title(axx, '');
    end
    function escolherCurva(j), curva.sel = j;  desenharCurva(); end
    function exportarExploracao()
        if curva.i == 0, uialert(fig, 'É necessário executar primeiro o cálculo na aba Explorar.', 'Exportar exploração', 'Icon', 'info'); return, end
        [f, p] = uiputfile('*.xlsx', 'Exportar exploração', 'exploracao.xlsx');  figure(fig);  if f ~= 0, escreverExploracao(fullfile(p,f)); end
    end
    function escreverExploracao(nome)                   % resultados face à base e todos os pontos da gama
        s = a1_saidas(R);  e = situacao(s);  t = ["alterado" "sem variação neste valor" "independente" "não documentada" "alterado, dependência parcialmente documentada"];
        X = table(s.etapa, s.nome, s.unidade, sB.valor, s.valor, s.valor - sB.valor, t(e)', 'VariableNames', {'etapa','resultado','unidade','base','ensaio','diferenca','situacao'});
        if isfile(nome), delete(nome); end
        writetable(X, nome, 'Sheet', 'Resultados');  Y = [{P.nome{iX}} num2cell(curva.x); cellstr(s.nome) num2cell(curva.Y{1})];  Y(cellfun(@(z) isnumeric(z) && isnan(z), Y)) = {''};
        writecell(Y, nome, 'Sheet', 'Pontos da gama');
    end
    function r = explorarTeste(campo, x, i2)            % para os testes automáticos
        separador(8);  iX = find(strcmp(P.campo, campo));  prepararExplorar();  if livre(iX), porValor(x);  correr(); end
        if nargin > 2, d2.Value = find(strcmp(P.campo, i2));  cruzar(); end
        r = struct('situacao', situacao(a1_saidas(R)), 'frase', sx.Text, 'nota', nx.Text, 'linhas', numel(linhas), 'curva', curva, 'tabela', {tx.Data}, 'd', d, 'R', R);
    end

%% ---------------------------------------------------------------- Ficheiros
    function guardar()
        [f, p] = uiputfile('*.mat', 'Guardar caso', 'caso_A1.mat');  figure(fig);
        if f ~= 0, dados = d;  save(fullfile(p,f), 'dados'); end
    end
    function abrir()
        [f, p] = uigetfile('*.mat', 'Abrir caso');  figure(fig);  if f == 0, return, end
        s = load(fullfile(p,f));
        if ~isfield(s, 'dados'), uialert(fig, 'O ficheiro não é um caso deste projeto.', 'Abrir caso'); return, end
        d = s.dados;  R = a1_ligado(d);  curva.i = 0;  atualizar();
    end
    function exportar()
        [f, p] = uiputfile('*.xlsx', 'Exportar folhas', 'A1_caso_MATLAB.xlsx');  figure(fig);  if f == 0, return, end
        h = uiprogressdlg(fig, 'Title', 'A exportar', 'Indeterminate', 'on');
        escreverFolhas(fullfile(p,f));  close(h);
    end
    function escreverFolhas(nome)
        % Um ficheiro novo, com os quadros de cada folha uns por baixo dos outros. Não mexe no Excel do projeto
        mapa = a1_mapa(R);  quadros = a1_folhas();
        if isfile(nome), delete(nome); end
        for f = unique(quadros.folha, 'stable')'
            Z = cell(0,1);
            for k = find(quadros.folha == f)'
                q = a1_folhas(mapa, k);  B = [cellstr(q.titulo) repmat({''}, 1, numel(q.cab)-1); cellstr(q.cab); cellstr(q.txt)];
                n = max(size(Z,2), size(B,2));  Z(:, end+1:n) = {''};  B(:, end+1:n) = {''};
                Z = [Z; B; repmat({''}, 1, n)]; %#ok<AGROW>
            end
            writecell(Z, nome, 'Sheet', a1_nomes(f));
        end
    end
    function guardarGrafico()                           % só a figura à vista; o título fica no nome do ficheiro
        t = "Fig_" + strrep(info(nG).num, ".", "_") + "_" + regexprep(strrep(info(nG).titulo, ":", ""), '\s+', '_') + ".png";
        [f, p] = uiputfile({'*.png';'*.pdf'}, 'Guardar figura', char(t));  figure(fig);
        if f == 0, return, end
        h = figure('Visible', 'off', 'Color', 'w', 'Position', [50 50 760 480]);     % desenhada à parte: fundo branco e tamanho sempre igual
        a1_grafico(nexttile(tiledlayout(h, 1, 1, 'Padding', 'compact')), nG, R);  exportgraphics(h, fullfile(p,f), 'Resolution', 300, 'Padding', 'figure');  close(h);
    end

%% ---------------------------------------------------------------- Acesso para os testes
    function s = estado()
        s = struct('d', d, 'R', R, 'V', V, 'etapa', eA, 'figura', sel(eA), 'grupo', dg.Value, 'objetivo', to.Text, 'titulo', lg.Items{lg.ValueIndex}, 'leitura', leitura, 'frase', tl.Text, ...
                   'aviso', av.Text, 'linhas', numel(idx), 'info', "", 'ficha', hp.HTMLSource, 'alt', {{}}, 'res', {{}});
        if ~isempty(hi), s.info = hi.HTMLSource; end
        if ~isempty(pX), s.alt = ta.Data;  s.res = tx.Data; end
    end
    function separador(k), tg.SelectedTab = ab(k);  trocar(); end
    function irGrafico(k), eA = str2double(extractAfter(info(k).grupo, 2));  sel(eA) = k;  separador(eA); end
    function irDecisao(k), sel(7) = k;  separador(7); end
    function grupo(k), dg.Value = k;  desenharParametros(); end
    function verParametro(campo), iP = find(strcmp(P.campo, campo));  dg.Value = find(letras == campo(1));  desenharParametros(); end
end

function t = pagina(corpo)
% Página simples para os painéis de texto
t = "<html><head><style>html{background:#fff}body{font:12px Arial,sans-serif;margin:0;padding:8px 22px 8px 10px;box-sizing:border-box;color:#1a1a1a;background:#fff;line-height:1.4}h4{font-size:12px;margin:10px 0 2px;border-bottom:1px solid #bbb;padding-bottom:1px}" + ...
    "h4:first-child{margin-top:0}p{margin:3px 0 6px}table{border-collapse:collapse;width:100%;font-size:11.5px}td{border-bottom:1px solid #e2e2e2;padding:3px 6px 3px 0;vertical-align:top}td.c{color:#555;width:36%}td.v{text-align:right;white-space:nowrap;font-weight:bold}</style></head><body>" + corpo + "</body></html>";
end
function t = bloco(titulo, texto), t = "<h4>" + titulo + "</h4><p>" + texto + "</p>"; end
function t = maiuscula(t), t = string(t);  t = upper(extractBefore(t, 2)) + extractAfter(t, 1); end
function t = cx(c, b), t = linha("<div style='width:34px;height:11px;border:1px solid #444;background:rgb(" + join(string(round(255*c)), ",") + ")'></div>", b); end
function t = linha(a, b), t = "<tr><td class=c>" + a + "</td><td>" + b + "</td></tr>"; end
function virgula(a)
for q = 'XY'
    t = string(a.([q 'TickLabel']));
    if any(contains(t, '.')), a.([q 'Tick']) = a.([q 'Tick']);  a.([q 'TickLabel']) = strrep(t, '.', ','); end
end
end

function t = avisos(d, e)
% Combinações que o modelo calcula mas que não fazem sentido
t = strings(0);  d.a.ig = e.a.ig;  d.u = e.u;
if ~isequal(d.w, e.w), t(end+1) = "Os restantes pesos foram ajustados de modo a manter a soma igual a 1"; end
par = {"Eficiência da hélice", d.m.np, d.u.np_adv, d.u.np_fav; "Índice do tanque", d.a.ig, d.u.ig_adv, d.u.ig_fav
       "Bateria", d.a.e_bat, d.u.bat_adv, d.u.bat_fav};
for i = 1:3
    if par{i,2} < par{i,3} || par{i,2} > par{i,4}
        t(end+1) = par{i,1} + ": o valor central (" + num(par{i,2},[]) + ") está fora do intervalo adverso–favorável (" + ...
                   num(par{i,3},[]) + " a " + num(par{i,4},[]) + "). Ajustar na folha PC6 Incerteza"; %#ok<AGROW>
    end
end
if d.m.margem < 3, t(end+1) = "Margem de projeto abaixo dos 3 % recomendados no Anexo"; end
if isempty(t), t = ""; end
end
function t = num(x, casas)
if isempty(casas), t = string(sprintf('%.6g', x)); else, t = string(sprintf('%.*f', casas, x)); end
t = replace(t, [".", "-"], [",", "−"]);
end
function t = sinal(x, casas), t = num(x, casas);  if x > 0, t = "+" + t; end, end
function ok = todosReais(R)
v = [R.A.total(1:3) R.T.Tm R.C.cr.c R.C.to.c R.U.folga(:)' R.W.pont(:)'];
ok = isreal(v) && all(isfinite(v)) && R.C.cr.w > 0 && R.C.to.w > 0 && all(R.T.Tm > 0);
end
