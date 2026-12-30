function varargout = A1_GUI()
%A1_GUI  Interface do projeto A1: muda parâmetros e vê logo o cumprimento, os gráficos e a decisão.
%   Escrever  A1_GUI  na janela de comandos.
%
%   Em cima     : sete verificações, no caso central e no cenário adverso. Um clique abre a etapa respetiva.
%   À esquerda  : os parâmetros que mais mudam a figura aberta. A lista completa escolhe-se no menu por cima.
%   Abas 1 a 7  : as etapas do projeto (PC1 a PC7), pela ordem de trabalho. Uma figura ou um quadro de cada vez.
%   Cenários    : nas abas 3, 4, 6 e 7, um botão por cenário analisado: o que muda, o resultado face à base e a conclusão.
%   Sensibilidade: muda um parâmetro e mostra o efeito em todos os resultados do projeto, etapa a etapa.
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
quadros = ["req" "mat" "cen" "met" "mar" "mtz" "ris" "lim" "cal"];   % quadros: na etapa 7 têm os números 0 a -7; a calibração, na etapa 4, é o -8
nomeQ = ["Requisitos por arquitetura" "Matriz de decisão" "Cenários de pesos" "Verificação com mínimo-máximo" "Folgas face aos limiares" "Matriz de riscos" "Registo de riscos" "Registo de limitações" "Calibração do ciclo com motores reais"];  reg = {[] []};      % registos: textos das folhas 7.1 e 7.2, valores do caso em ensaio
figs{7} = [0:-1:-7 figs{7}];  figs{4} = [figs{4} -8];
LQ = a1_quadros();  mp = [];                             % casos e métodos do Excel, em quadro: números -9 para baixo
for k = 1:height(LQ), quadros(9+k) = "qd" + k;  nomeQ(9+k) = LQ.nome(k);  j = LQ.etapa(k);  n = numel(figs{j});  if j == 7, n = sum(figs{j} < 1); end, figs{j} = [figs{j}(1:n) -8-k figs{j}(n+1:end)]; end      % na etapa 7 os quadros vêm antes das figuras
eA = 1;  sel = cellfun(@(x) x(1), figs);  nG = 1;       % etapa aberta, escolha em cada etapa e última figura vista
cen = ones(1,7);  Cn = cell(1,7);                       % cenário escolhido em cada etapa (1: caso base) e cenários já lidos
letras = ['m' 'a' 't' 'c' 'l' 'u' 'w'];
livre = P.maximo > P.minimo;  gama = a1_gamas();         % só se varia o que tem gama com fonte
casas = arrayfun(@casasDe, (1:height(P))');  passos = arrayfun(@passosDe, (1:height(P))');      % casas decimais à vista e do cursor
iP = find(livre, 1);  idx = [];                         % parâmetro escolhido e lista à vista
iX = find(strcmp(P.campo, 'c.TIT'));  px = [];  linhas = [];  curva = struct('i', 0, 'x', [], 'Y', {{}}, 'nome', "", 'sel', 0);     % aba Explorar

%% Janela
s = get(0, 'ScreenSize');  larg = min(1360, s(3)-60);  alt = min(780, s(4)-110);
fig = uifigure('Name', 'Projeto A1 - aeronave commuter de 19 lugares', 'Color', cor.fundo, 'Position', [30 50 larg alt], 'Visible', 'off');
mn = uimenu(fig, 'Text', 'Ficheiro');
uimenu(mn, 'Text', 'Guardar caso…',            'MenuSelectedFcn', @(~,~) guardar());
uimenu(mn, 'Text', 'Abrir caso…',              'MenuSelectedFcn', @(~,~) abrir());
uimenu(mn, 'Text', 'Exportar quadros para Excel…',    'MenuSelectedFcn', @(~,~) exportar(), 'Separator', 'on');
uimenu(mn, 'Text', 'Exportar sensibilidade para Excel…', 'MenuSelectedFcn', @(~,~) exportarExploracao());

esq = 350;  if larg < 1340, esq = 288; end              % num ecrã pequeno, para caberem as oito abas
ma = uimenu(fig, 'Text', 'Referências');  uimenu(ma, 'Text', 'Ver a lista completa…', 'MenuSelectedFcn', @(~,~) verReferencias());

g = uigridlayout(fig, [5 2], 'ColumnWidth', {esq, '1x'}, 'RowHeight', {75, 0, 27, '1x', 18}, 'Padding', [10 6 10 8], 'ColumnSpacing', 12, 'RowSpacing', 6, 'BackgroundColor', cor.fundo);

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
cs = uislider(ge, 'MajorTicks', [], 'MinorTicks', [], 'ValueChangedFcn', @(s,~) moverCursor(s.Value), 'Tooltip', 'Variar o valor na gama documentada');

%% Verificações
tk = quadro_html(g, @(e) irEtapa(e));  tk.Tooltip = 'Caso central e cenário adverso. Os limites de massa são definidos com a margem de projeto (3 % do MTOM). Selecionar uma coluna para abrir a etapa correspondente';
tk.Layout.Row = 1;  tk.Layout.Column = 2;

% Avisos: só aparecem quando há alguma incoerência
av = uilabel(g, 'Text', '', 'BackgroundColor', cor.estado(2,:), 'FontSize', 12, 'WordWrap', 'on');
av.Layout.Row = 2;  av.Layout.Column = 2;

%% Abas: as sete etapas pela ordem de trabalho e, no fim, a exploração
% O grupo de abas só tem os títulos. As páginas estão por baixo e não são reconstruídas ao mudar de aba (era isso que demorava)
tg = uitabgroup(g, 'SelectionChangedFcn', @(~,~) trocar());  tg.Layout.Row = 3;  tg.Layout.Column = 2;
nomes = [(1:7) + ". " + string({et.aba}) "Sensibilidade"];
for k = 1:8, ab(k) = uitab(tg, 'Title', nomes(k), 'BackgroundColor', 'w'); end %#ok<AGROW>

% Página das etapas: uma figura ou um quadro de cada vez, e os resultados ao lado
pE = uigridlayout(g, [7 2], 'ColumnWidth', {'1x', 330}, 'RowHeight', {24, 36, 28, '1x', 38, 0, 0}, 'Padding', [12 10 12 8], 'RowSpacing', 8, 'ColumnSpacing', 16, 'BackgroundColor', 'w');
pE.Layout.Row = 4;  pE.Layout.Column = 2;
go = uigridlayout(pE, [1 2], 'ColumnWidth', {'1x', 22}, 'Padding', 0, 'ColumnSpacing', 4, 'BackgroundColor', 'w');  go.Layout.Column = [1 2];
to = uilabel(go, 'Text', '', 'FontSize', 15, 'FontWeight', 'bold');
botaoInfo(go, @() etapaAberta());
% Cenários: um botão por cenário analisado no projeto. O primeiro é o caso base
gs = uigridlayout(pE, [1 9], 'ColumnWidth', [{56} repmat({'1x'}, 1, 8)], 'Padding', 0, 'ColumnSpacing', 5, 'BackgroundColor', 'w');  gs.Layout.Row = 2;  gs.Layout.Column = [1 2];
uilabel(gs, 'Text', 'Cenário', 'FontWeight', 'bold', 'FontSize', 13);
for k = 1:8, bc(k) = uibutton(gs, 'Text', '', 'FontSize', 11, 'WordWrap', 'on', 'ButtonPushedFcn', @(~,~) escolherCenario(k)); end %#ok<AGROW>
gf = uigridlayout(pE, [1 7], 'ColumnWidth', {26, '8x', 26, 60, '1x', 22, 72}, 'Padding', 0, 'ColumnSpacing', 5, 'BackgroundColor', 'w');  gf.Layout.Row = 3;  gf.Layout.Column = 1;
uibutton(gf, 'Text', '‹', 'FontSize', 16, 'Tooltip', 'Anterior', 'ButtonPushedFcn', @(~,~) passo(-1));
lg = uidropdown(gf, 'FontSize', 13, 'ValueChangedFcn', @(~,~) escolherGrafico());
uibutton(gf, 'Text', '›', 'FontSize', 16, 'Tooltip', 'Seguinte', 'ButtonPushedFcn', @(~,~) passo(1));
nf = uilabel(gf, 'Text', '', 'FontColor', [.4 .4 .4]);  uilabel(gf, 'Text', '');
botaoInfo(gf, @() atual());
bG = uibutton(gf, 'Text', 'Guardar', 'FontSize', 11, 'Tooltip', 'Guardar esta figura (PNG ou PDF)', 'ButtonPushedFcn', @(~,~) guardarGrafico());
pf = uigridlayout(pE, [1 1], 'Padding', 0, 'BackgroundColor', 'w');  pf.Layout.Row = 4;  pf.Layout.Column = 1;     % esconder a caixa esconde também as curvas
ax = uiaxes(pf);
tl = uilabel(pE, 'Text', '', 'WordWrap', 'on', 'FontSize', 14, 'FontWeight', 'bold', 'VerticalAlignment', 'top');  tl.Layout.Row = 5;  tl.Layout.Column = 1;
nt = uilabel(pE, 'Text', '', 'FontSize', 11, 'FontColor', [.35 .35 .35], 'VerticalAlignment', 'top', 'WordWrap', 'on');  nt.Layout.Row = 7;  nt.Layout.Column = 1;      % aviso de resultado fixo
gr = uigridlayout(pE, [1 1], 'RowHeight', {'1x'}, 'Padding', 0, 'RowSpacing', 8, 'BackgroundColor', 'w');  gr.Layout.Row = [3 5];  gr.Layout.Column = 2;
te = quadro_html(gr);

% Criados só na primeira vez que são precisos, para a janela abrir depressa
tD = [];  pK = [];  axk = [];                           % quadros da decisão e da calibração
pC = [];  tc = [];  axc = [];  cm = [];  fc = [];  lc = [];  lh = [];      % cenários
pX = [];  gx = [];  x1 = [];  x2 = [];  x3 = [];  x4 = [];  x5 = [];  x6 = [];  x7 = [];  x8 = [];  x9 = [];  fx = [];  tx = [];  DX = {};  DA = {};  lx = [];  qx = [];  axx = [];  d2 = [];  nx = [];  sx = [];  ta = [];  bL = [];  hx = [];   % explorar
gi = [];  hi = [];                                      % explicações

%% Legenda das cores
gl = uigridlayout(g, [1 10], 'ColumnWidth', {14, 58, 14, 150, 14, 76, 14, 160, 92, 22}, 'Padding', 0, 'ColumnSpacing', 5, 'BackgroundColor', cor.fundo);  gl.Layout.Row = 5;  gl.Layout.Column = 2;
cl = [cor.estado; cor.mudou];  tx = ["✓ Cumpre" "! Cumpre, folga reduzida" "✗ Não cumpre" "Alterado face ao caso base"];
for k = 1:4, uilabel(gl, 'Text', '', 'BackgroundColor', cl(k,:));  uilabel(gl, 'Text', tx(k), 'FontSize', 11); end
uilabel(gl, 'Text', 'Parâmetro fixo', 'FontSize', 11, 'FontColor', [.5 .5 .5], 'FontAngle', 'italic');
botaoInfo(gl, @() "cores");

abrirEtapa();  atualizar();
fig.Visible = 'on';
% Funções de acesso à interface por código
fig.UserData = struct('mudar', @mudar, 'repor', @repor, 'separador', @separador, 'grafico', @irGrafico, 'decisao', @irDecisao, 'cenario', @irCenario, 'quadro', @irQuadro, 'clicar', @clicarQuadro, 'desenho', @exportarDesenho, 'verificacao', @irEtapa, 'info', @mostrarInfo, 'fechar', @fecharInfo, ...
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
            c = "w.massa w.energia w.trl w.co2 w.TRL_lh2";  if sel(eA) == -8, c = "c.TIT c.OPR c.npc c.npt c.nn t.zeta m.P_esp"; elseif sel(eA) < -8, c = camposQuadro(eA); elseif sel(eA) < -4, c = "a.m_ref m.aeronave t.perfil t.zeta c.TIT m.CLmax u.np_adv"; end
            if sel(eA) > 0, c = string(info(sel(eA)).campos); end
            if robusto(), c = camposQuadro(eA); end          % resultado fixo: mostram-se os da etapa
            idx = arrayfun(@(x) find(strcmp(P.campo, x)), split(c));
        end
        t_ = "Parâmetros com maior efeito nesta figura";  if sel(eA) < 1, t_ = "Parâmetros com maior efeito neste quadro"; end
        if robusto(), t_ = "Parâmetros da etapa (sem efeito no resultado fixo)"; end
        dg.Items = [t_ grupos];
        if ~ismember(iP, idx), iP = idx(1); end
        if dg.Value > 0, ge.RowHeight = {22, 26, '1x', 240, 34, 0}; else, ge.RowHeight = {22, 26, 24*numel(idx) + 30, 250, 34, '1x'}; end
        marcar();
    end
    function s = robusto()                              % figura e quadro da robustez: nenhum parâmetro os altera
        s = false;  if sel(eA) > 0, s = info(sel(eA)).estudo == "robustez_escolha"; elseif sel(eA) < -8, s = nomeQ(1 - sel(eA)) == "Robustez da TIT e do OPR"; end
    end
    function c = camposQuadro(e)                        % parâmetros de maior efeito nos quadros de casos
        v_ = ["m.P_esp m.CLmax m.np_v2 m.np_sub m.dCD m.CD0" "a.ig a.e_bat a.m_ref a.c_cr a.p_pil a.n_pil m.aeronave" "c.TIT c.OPR t.zeta t.t_tbc t.k_tbc t.perfil t.T_lim" "c.TIT c.OPR c.npc c.npt c.dp c.PCI t.zeta" "a.m_ref a.c_cr m.aeronave m.CD0 m.np" "u.np_adv u.ig_adv u.d_aer m.CD0 m.np a.c_cr" "w.massa w.energia w.trl w.co2 w.TRL_lh2 w.fe_saf w.fe_lh2"];
        c = v_(e);
    end
    function x = ler(q, i), c = split(P.campo{i}, '.');  x = q.(c{1}).(c{2}); end
    function x = dentro(x, i), x = min(max(x, P.minimo(i)), P.maximo(i)); end
    function moverCursor(x)                             % função com nome: uma função anónima guardaria o parâmetro inicial
        if x < P.minimo(iP) || x > P.maximo(iP), ficha();  return, end      % valor de outro parâmetro, entretanto trocado
        mudar(P.campo{iP}, dentro(redondo(x, iP), iP));
    end
    function c = etapaAberta(), c = "etapa" + eA; end
    function x = redondo(x, i), x = round(x, passos(i)); end      % posição do cursor
    function t = numP(x, i)                             % valor de um parâmetro: as mesmas casas do caso base e da gama; mais só se o valor as tiver
        if abs(x - round(x, casas(i))) < 1e-9, t = num(x, casas(i));
        elseif abs(x - round(x, passos(i))) < 1e-9, t = num(x, passos(i)); else, t = num(x, []); end
    end
    function n = casasDe(i)                             % as que o valor e os extremos da gama têm; os pesos, sempre duas
        v = [P.valor(i) P.minimo(i) P.maximo(i)];  n = 2*ismember(P.campo{i}, {'w.massa','w.energia','w.trl','w.co2'});
        while n < 6 && any(abs(v - round(v, n)) > 1e-9*max(1, abs(v))), n = n + 1; end
        if ~livre(i), n = min(n, 4); end
    end
    function n = passosDe(i)                            % casas do cursor: pelo menos 7 posições na gama, exceto nos inteiros
        n = casas(i);  if ~livre(i) || any(strcmp(P.campo{i}, {'t.n_furos','w.TRL_saf','w.TRL_lh2','w.TRL_hib'})), return, end
        while (P.maximo(i) - P.minimo(i))*10^n < 7 - 1e-6, n = n + 1; end
    end
    function marcar()
        x = arrayfun(@(i) ler(d,i), idx);  y = arrayfun(@(i) ler(base,i), idx);
        tp.Data = [P.nome(idx), cellstr(arrayfun(@numP, x, idx)), strrep(P.unidade(idx), '-', '')];  removeStyle(tp);
        addStyle(tp, uistyle('HorizontalAlignment', 'left'), 'column', 2);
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
        de = "";  if livre(i), de = linha("Gama", numP(P.minimo(i),i) + " a " + numP(P.maximo(i),i) + u) + linha("Fonte da gama", gama(P.campo{i}).origem); end
        falta = "";  if height(L_) > 0 && livre(i), falta = linha("Sem relação documentada", "Efeito em: " + lower(join(string(L_.resultado), "; ")) + "."); end
        t = pagina("<h4>" + P.nome{i} + "</h4>" + fixo + "<p>" + descr(P.campo{i}) + "</p><table>" + usa + linha("Caso base", numP(ler(base,i),i) + u) + ...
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
            marcar();  uialert(fig, "Gama documentada: " + numP(P.minimo(i),i) + " a " + numP(P.maximo(i),i) + ". Fonte: " + gama(campo).origem + ".", 'Valor fora da gama', 'Icon', 'warning'); return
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
    function repor(), d = base;  R = Rb;  curva.i = 0;  cen(:) = 1;  atualizar(); end

%% ---------------------------------------------------------------- Mostrar resultados
    function atualizar()
        marcar();  V = a1_verifica(R);  reg = {[] []};  Cn = cell(1,7);  mp = [];
        t = V.topo.txt;  b = Vb.topo.txt;  e_ = V.topo.est;  s = ["" "✓ " "! " "✗ "];  dif = t ~= b;  muda = any(dif, 'all');
        t = reshape(s(e_ + 1), size(t)) + t;
        b = replace(erase(regexprep(b, '\n.*', ''), "folga "), ["excede " "faltam "], "−");
        if muda, t = [t; "Base" b(1,2:end) + " · " + b(2,2:end)];  e_ = [e_; 4*any(dif, 1)]; end      % central · adverso
        mostrarHTML(tk, {quadro_bloco(V.topo.cab, t, 'est', e_, 'esq', 1, 'nl', 1:2, 'nc', 1, 'larg', ["66px" repmat("", 1, 7)], 'clique', true, 'cls', "u p")}, "", V.topo.nota);
        av.Text = join(avisos(R.d, d), "   |   ");
        g.RowHeight(1:2) = {126 + 24*muda + 14*(fig.Position(3) < 1250), 24*(strlength(av.Text) > 0)};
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
            if n_(k_) < 1, x(k_) = "Quadro  " + nomeQ(1 - n_(k_)); else, x(k_) = "Fig. " + info(n_(k_)).num + "  " + info(n_(k_)).titulo; end
        end
        lg.Items = x;  lg.ItemsData = n_;  lg.Value = sel(eA);  desenharParametros();
        C = lerCenarios();  pE.RowHeight{2} = 36*~isempty(C);  gs.Visible = ~isempty(C);
        for k_ = 1:8, bc(k_).Visible = k_ <= numel(C);  if k_ <= numel(C), bc(k_).Text = C(k_).botao;  bc(k_).Tooltip = C(k_).titulo; end, end
    end
    function mostrar()
        k_ = find(ab == tg.SelectedTab);
        if k_ < 8, mostrarEtapa(); else, prepararExplorar(); end
    end
    function c = atual()                                % chave da explicação do que está à vista
        if cen(eA) > 1, c = "cen_" + eA + "_" + cen(eA);  return, end
        c = "fig" + sel(eA);  if sel(eA) < 1, c = "dec_" + quadros(1 - sel(eA)); end
    end
    function C = lerCenarios()                          % cenários da etapa aberta, com os parâmetros em ensaio
        if isempty(Cn{eA}), Cn{eA} = a1_cenarios(R, eA); end
        C = Cn{eA};
    end
    function escolherCenario(k), cen(eA) = k;  mostrarEtapa(); end
    function mostrarCenario()                           % o que muda, o resultado face à base e a conclusão
        if isempty(pC)
            pC = uigridlayout(pE, [3 2], 'ColumnWidth', {'1x', 430}, 'RowHeight', {24, '1x', 44}, 'Padding', 0, 'RowSpacing', 8, 'ColumnSpacing', 16, 'BackgroundColor', 'w');  pC.Layout.Row = [3 6];  pC.Layout.Column = [1 2];
            q_ = uigridlayout(pC, [1 3], 'ColumnWidth', {'1x', 22, 72}, 'Padding', 0, 'ColumnSpacing', 5, 'BackgroundColor', 'w');  q_.Layout.Column = [1 2];
            tc = uilabel(q_, 'Text', '', 'FontWeight', 'bold', 'FontSize', 14);  botaoInfo(q_, @() atual());
            uibutton(q_, 'Text', 'Guardar', 'FontSize', 11, 'Tooltip', 'Guardar o gráfico do cenário (PNG ou PDF)', 'ButtonPushedFcn', @(~,~) guardarCenario());
            lc = uigridlayout(pC, [2 1], 'RowHeight', {24, '1x'}, 'Padding', 0, 'RowSpacing', 2, 'BackgroundColor', 'w');  lh = uihtml(lc);  axc = uiaxes(lc);
            cm = quadro_html(pC);
            fc = uilabel(pC, 'Text', '', 'WordWrap', 'on', 'FontSize', 14, 'FontWeight', 'bold', 'VerticalAlignment', 'top');  fc.Layout.Column = [1 2];
        end
        C = lerCenarios();  k_ = cen(eA);  q_ = C(k_);  tc.Text = "Cenário: " + q_.titulo;  fc.Text = q_.frase;  leitura = q_.frase;
        e_ = zeros(size(q_.res));  e_(:,3) = q_.est(:);  tit_ = "Resultado";  if eA == 6, tit_ = "Massa à descolagem e, entre parênteses, folga (kg)"; end
        mostrarHTML(cm, {quadro_bloco(["Resultado" "Base" "Cenário" "Limite"], q_.res, 'est', e_, 'larg', ["" "92px" "92px" "60px"], 'nc', 3, 'tit', tit_, 'cls', "p"), ...
                         quadro_bloco(["Dado" "Base" "Cenário"], q_.muda, 'larg', ["" "27%" "27%"], 'nc', 3, 'tit', "O que muda", 'cls', "p")}, ...
                    "", "O cenário não altera os parâmetros nem as verificações do topo, que se referem sempre ao caso em ensaio.");
        t = a1_grafico_cenario(axc, C, k_);  axc.Toolbar.Visible = 'off';
        lc.RowHeight{1} = (24 + 20*(fig.Position(3) < 1300))*(t ~= "");  if t ~= "", lh.HTMLSource = t; end      % legenda: duas linhas numa janela pequena
    end
    function mostrarCalibracao()                        % motores reais, erro antes e depois, e fator em função da potência
        if isempty(pK), pK = uigridlayout(pE, [1 1], 'Padding', 0, 'BackgroundColor', 'w');  pK.Layout.Row = 6;  pK.Layout.Column = [1 2];  axk = uiaxes(pK); end
        K_ = R.Cal;  e = 100*K_.desvio;  f = @(x, c) arrayfun(@(z) num(z, c), x(:));  s_ = zeros(5,9);  j_ = K_.papel(:) == "Teste";  s_(j_,9) = 1 + 2*(abs(e(j_,2)) > 5);
        cal = {quadro_bloco(["Motor" "Função" "Potência equivalente (kW)" "OPR" "TIT (K)" "Real (g/kWh)" "Ciclo (g/kWh)" "Erro sem fator (%)" "Erro com fator (%)"], ...
              [K_.nome(:) K_.papel(:) f(K_.P_mot,0) f(K_.OPR,1) f(K_.TIT,0) f(K_.real,1) f(K_.mod,1) arrayfun(@(z) sinal(z,1), e)], ...
              'est', s_, 'nc', 9, 'larg', ["" "70px" "150px" "58px" "68px" "100px" "100px" "128px" "128px"])};
        pE.RowHeight{4} = 24*6 + 78;  pE.RowHeight{6} = '1x';  a1_grafico_calibracao(axk, R);  axk.Toolbar.Visible = 'off';
        leitura = "Fator de " + num(K_.fator,3) + ", ajustado no CT7-5. Cumprem a tolerância de 5 % " + sum(abs(e(2:5,2)) <= 5) + " dos 4 motores de teste. O TPE331-11, de menor potência, tem um erro de " + sinal(e(3,2),1) + " %. Consumo em cruzeiro, com carga parcial: " + num(K_.projeto(3,1),1) + " → " + num(K_.projeto(3,2),1) + " g/kWh. O balanço de massa não se altera.";
        tl.Text = leitura;  mostrarHTML(tD, cal, leitura);
    end
    function mostrarEtapa()
        C = lerCenarios();  ha = cen(eA) > 1;               % há um cenário à vista
        for k_ = 1:numel(C), bc(k_).BackgroundColor = [.96 .96 .96];  bc(k_).FontWeight = 'normal'; end
        if ~isempty(C), bc(cen(eA)).BackgroundColor = cor.mudou;  bc(cen(eA)).FontWeight = 'bold'; end
        gf.Visible = ~ha;  tl.Visible = ~ha;  if ~isempty(pC), pC.Visible = ha; end
        pE.RowHeight{6} = 0;  pE.RowHeight{7} = 0;  nt.Text = "";  if ~isempty(pK), pK.Visible = sel(eA) == -8 && ~ha; end
        if ha
            gr.Visible = 'off';  pf.Visible = 'off';  if ~isempty(tD), tD.Visible = 'off'; end
            pE.RowHeight{4} = '1x';  pE.RowHeight{5} = 38;  mostrarCenario();  if startsWith(chave, ["fig" "dec" "reg" "cen" "lin"]), mostrarInfo(atual()); end
            return
        end
        n_ = sel(eA);  nf.Text = find(figs{eA} == n_) + " de " + numel(figs{eA});  quadro = n_ < 1;  tl.Visible = ~quadro;  gf.Layout.Column = 1:1+quadro;  pE.RowHeight{5} = 38*~quadro;
        bG.Visible = ~quadro || n_ == -8;  gr.Visible = ~quadro;  pf.Visible = ~quadro;
        if ~isempty(tD), tD.Visible = quadro; end
        if quadro, mostrarQuadro(1 - n_);
        else
            pE.RowHeight{4} = '1x';
            mostrarResultados();
            nG = n_;  i = a1_grafico(ax, nG, R);  ax.Toolbar.Visible = 'off';
            leitura = i.resultado + " " + i.leitura;  tl.Text = i.resultado;
            if info(n_).estudo ~= "", nt.Text = a1_estudos(info(n_).estudo).nota;  p_ = fig.Position(3) < 1300;  pE.RowHeight{5} = 20 + 18*p_;  pE.RowHeight{7} = 18 + 14*p_; end      % janela pequena: duas linhas
        end
        if startsWith(chave, ["fig" "dec" "reg" "cen" "lin"]), mostrarInfo(atual()); end
    end
    function mostrarResultados()
        q_ = V.etapa(eA);  m = find(q_.txt(:,2) ~= Vb.etapa(eA).txt(:,2));
        c = 2 + 2*any(q_.est);                          % sem limites não se mostram as colunas
        cab_ = ["Resultado" "Valor" "Limite" "Folga"];  w = ["" "76px" "62px" "50px"];  nota_ = "";  if isfield(q_, 'nota') && ~isempty(q_.nota), nota_ = q_.nota; end,  n_ = size(q_.txt, 1);  e_ = zeros(n_, c);  e_(m,1) = 4;  e_(:,2) = q_.est(:);
        mostrarHTML(te, {quadro_bloco(cab_(1:c), q_.txt(:,1:c), 'est', e_, 'larg', w(1:c), 'nc', 2, 'tit', "Resultados da etapa", 'cls', "p")}, "", nota_);
    end
    function mostrarHTML(h, blocos, frase, nota)         % põe um ou mais quadros num componente de quadro_html
        if nargin < 3, frase = ""; end
        if nargin < 4, nota = ""; end
        h.Data = struct('b', {blocos}, 'frase', char(frase), 'nota', char(nota));
    end
    function mostrarQuadro(k)
        if isempty(tD), tD = quadro_html(pE, @(e) abrirRegisto(e));  tD.Layout.Row = 4;  tD.Layout.Column = [1 2]; end
        pE.RowHeight{4} = '1x';
        if k > 9, mostrarCasos(k - 9);  return, end
        if k == 9, mostrarCalibracao();  return, end
        if k == 6, mostrarMatriz();  return, end
        if k > 6, mostrarRegisto(k - 6);  return, end
        w = {["" "11%" "12%" "12%" "12%" "12%"], ["" "11%" "14%" "14%" "14%"], ["" "12%" "12%" "12%" "13%" "15%"], ["" "12%" "12%" "12%" "15%"], ["" "10%" "11%" "11%" "15%" "24%"]};
        q_ = V.(quadros(k));  n = numel(q_.cab);  neg = {'nc', n - (k == 5)};  if k < 3, neg = {'nl', size(q_.txt,1)}; end
        esq_ = 1;  if k == 5, esq_ = [1 n]; end
        leitura = q_.frase;  tl.Text = q_.frase;  mostrarHTML(tD, {quadro_bloco(q_.cab, q_.txt, 'est', q_.est, 'larg', w{k}, 'esq', esq_, neg{:})}, q_.frase);
    end
    function m = mapaAtual(), if isempty(mp), mp = a1_mapa(R); end, m = mp; end
    function mostrarCasos(k)                            % casos e métodos das folhas do Excel
        q_ = a1_quadros(R, mapaAtual(), k);  leitura = q_.frase;  tl.Text = q_.frase;
        n_ = "Selecionar uma linha para ver as fórmulas, as fontes e as notas do Excel.";  if q_.estudo ~= "", nt.Text = a1_estudos(q_.estudo).nota;  n_ = nt.Text + " " + n_; end
        mostrarHTML(tD, q_.blocos, q_.frase, n_);
    end
    function q = registo(k)                             % 1 riscos, 2 limitações: o mesmo texto do Excel, com os valores do caso em ensaio
        if isempty(reg{k}), n_ = ["PC7_riscos" "PC7_limites"];  L = a1_folhas();  reg{k} = a1_folhas(mapaAtual(), find(L.folha == n_(k), 1)); end
        q = reg{k};
    end
    function mostrarMatriz()                            % riscos por probabilidade e severidade
        x = R.E.matriz;  e_ = zeros(3,4);  e_(:,2:4) = 5*startsWith(x, "Elevada") + 6*startsWith(x, "Moderada");  q_ = R.E.risco;  m = q_.rel == "Elevada";
        leitura = "Riscos de relevância elevada: " + join(q_.id(m)', ", ") + ". O detalhe está no registo de riscos.";  tl.Text = leitura;
        mostrarHTML(tD, {quadro_bloco(["Probabilidade" "Severidade baixa" "Severidade média" "Severidade alta"], [["Alta";"Média";"Baixa"] regexprep(x, '(R-\d\d) (?=R)', '$1, ')], 'est', e_, 'esq', [], 'nc', 1, 'larg', ["16%" "28%" "28%" "28%"])}, leitura);
    end
    function mostrarRegisto(k)
        q_ = registo(k);  c = {[1 2 6 7 8 9 10], [1 2 3 5 8 9 10]};  w = {["54px" "" "116px" "92px" "110px" "98px" "98px"], ["54px" "58px" "" "118px" "124px" "124px" "98px"]};
        x = regexprep(q_.txt(:,c{k}), '(\d)%', '$1 %');  e_ = zeros(size(x));  e_(:,7) = 5*(x(:,7) == "Elevada") + 6*(x(:,7) == "Moderada");  n_ = ["Riscos" "Limitações"];      % tons de azul: relevância, não cumprimento
        a = find(e_(:,7) == 5);  b = find(e_(:,7) == 6);
        leitura = n_(k) + " de relevância elevada: " + numel(a) + " de " + size(x,1) + ". Moderada: " + numel(b) + ". Selecionar uma linha para ver o detalhe.";  tl.Text = leitura;
        mostrarHTML(tD, {quadro_bloco(q_.cab(c{k}), x, 'est', e_, 'larg', w{k}, 'esq', k + 1, 'nc', 7, 'clique', true)}, leitura);
    end
    function abrirRegisto(e)                            % clique numa linha do registo: detalhe no painel da esquerda
        if isempty(e.Indices), return, end
        if sel(eA) < -8, mostrarInfo("lin_" + (-8 - sel(eA)) + "_" + e.Indices(3) + "_" + e.Indices(1));  return, end
        if eA ~= 7 || sel(7) > -6 || sel(7) < -7, return, end
        mostrarInfo("reg" + (-sel(7) - 5) + "_" + e.Indices(1,1));
    end
    function escolherGrafico()
        sel(eA) = lg.Value;  if dg.Value == 0, desenharParametros(); end
        mostrar();
    end
    function passo(k)                                   % setas: figura anterior e seguinte
        n_ = figs{eA};  j_ = mod(find(n_ == sel(eA)) - 1 + k, numel(n_)) + 1;  lg.Value = n_(j_);  escolherGrafico();
    end
    function irEtapa(e)                                 % clique numa verificação de cima
        if isempty(e.Indices) || isnan(V.topo.etapa(e.Indices(1,2))), return, end
        tg.SelectedTab = ab(V.topo.etapa(e.Indices(1,2)));  trocar();
    end

%% ---------------------------------------------------------------- Explicações (botão "i"): ocupam o lugar dos parâmetros
    function t = blocoEstudo(nome)                      % resultado fixo: a razão, no botão "i"
        t = "";  if nome == "", return, end
        E_ = a1_estudos(nome);  t = bloco("Resultado fixo", E_.nota + " " + E_.razao + " Não se deve a falta de referência. Só é necessário atualizá-lo se o caso base do projeto mudar: correr " + E_.script + ".m e substituir os valores guardados.");
    end
    function t = valoresFixos()                         % os dois tipos de valores fixos, para o botão "i"
        c_ = ["unica" "requisito" "constante" "medido" "calculado"];  n_ = ["Sem gama publicada" "Requisito do Anexo A1" "Constante ou propriedade" "Medido em equipamento real" "Calculado pelo modelo"];
        tp_ = arrayfun(@(i) gama(P.campo{i}).tipo, (1:height(P))');  t = "<h4>1. Parâmetros fixos</h4><p>A cinzento e itálico: não podem ser alterados. A razão consta da ficha de cada um. Selecionar um grupo para ver a lista.</p>";
        for i_ = 1:5, m = ~livre & tp_ == c_(i_);  t = t + "<details><summary>" + n_(i_) + " (" + sum(m) + ")</summary><p>" + join(string(P.nome(m)), "; ") + ".</p></details>"; end
        t = t + "<h4>2. Resultados fixos</h4><p>Dois estudos feitos à parte com o caso base. Os parâmetros podem ser alterados, mas estes resultados não se atualizam. Não se deve a falta de referência.</p><table>";
        for E_ = a1_estudos()', t = t + linha(E_.script, E_.razao); end
        t = t + "</table>";
    end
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
            t = t + bloco("Descrição", q_.mostra) + bloco("Leitura", q_.ler) + bloco("Análise", q_.comp) + bloco("Limitações", q_.nota) + blocoEstudo(q_.estudo);
            return
        end
        if startsWith(c, "cen_")                        % razão, alterações e resultado de um cenário
            x = str2double(split(extractAfter(c, 4), "_"));  C = a1_cenarios(R, x(1));  q_ = C(x(2));  t = bloco("Cenário", q_.titulo + ".") + bloco("Razão da análise", q_.porque) + "<h4>O que muda</h4><table>";
            for i_ = 1:size(q_.muda,1), t = t + linha(q_.muda(i_,1), q_.muda(i_,2) + " → " + q_.muda(i_,3)); end
            t = t + "</table>" + bloco("O que acontece", q_.frase) + bloco("Origem", q_.excel + " do Excel. Sem alterações aos parâmetros, os valores coincidem.") + ...
                bloco("Utilização", "O primeiro botão repõe o caso base e as figuras. Se os parâmetros forem alterados, o cenário é recalculado com os novos valores.");
            return
        end
        if startsWith(c, "etapa")
            E = et(str2double(extractAfter(c, 5)));
            t = bloco("Objetivo", E.objetivo) + bloco("Entradas", maiuscula(E.recebe) + ".") + bloco("Método", E.calculo) + bloco("Saídas", maiuscula(E.passa) + ".") + bloco("Limitações", E.atencao) + bloco("Detalhe que só está no Excel", E.excel);
            q_ = registo(2);  m = find(q_.txt(:,2) == "PC" + extractAfter(c, 5))';  t = t + "<h4>Registo de limitações (folha 7.2)</h4><table>";
            for i_ = m, t = t + linha(q_.txt(i_,1) + "<br>" + q_.txt(i_,10), q_.txt(i_,3) + ". <i>" + q_.txt(i_,11) + ".</i>"); end
            t = t + "</table>";
            if c == "etapa3"
                q_ = R.Ct;  t = t + "<h4>Circuito térmico, do gás para o ar</h4><table>" + linha("<b>Camada</b>", "<b>Parte do total e queda</b>");
                for i_ = 1:5, t = t + linha(q_.nomes(i_), num(100*q_.R(i_,2),1) + " %, " + num(q_.R(i_,3),0) + " K"); end
                t = t + "</table><h4>Revestimento: metal no caso adverso</h4><table>";
                for i_ = 1:5, t = t + linha(q_.alt_nome(i_), num(q_.alt(i_,2),0) + " K, " + lower(q_.alt_cumpre(i_))); end
                t = t + "</table><p>Conjunto: liga CMSX-10, ligação NiCoCrAlY e cerâmica YSZ (folha 3, secção 12).</p>";
            elseif c == "etapa4"
                q_ = R.Cal;  t = t + "<h4>Calibração com motores reais</h4><p>Detalhe no quadro Calibração do ciclo com motores reais e no botão Ciclo calibrado.</p><table>" + linha("Fator", num(q_.fator,3) + ", ajustado no CT7-5") + linha("Motores de teste", join(q_.nome(2:5) + ": " + arrayfun(@(z) num(z,1), 100*q_.desvio(2:5,2)') + " %", "<br>")) + ...
                    linha("Cruzeiro", num(q_.projeto(3,1),1) + " → " + num(q_.projeto(3,2),1) + " g/kWh") + "</table><p>O fator corrige o consumo previsto pelo ciclo. O balanço de massa continua a utilizar o consumo real do PT6A-67D.</p><h4>Hipóteses alternativas: efeito no consumo</h4><table>" + linha("Admissão sem perdas", sinal(100*q_.alt(1,2),1) + " %") + linha("Admissão, razão de pressão 0,97", sinal(100*q_.alt(2,2),1) + " %") + linha("Caixa redutora, 0,95", sinal(100*q_.alt(3,2),1) + " %") + linha("Composição real dos gases", sinal(100*q_.alt(4,2),1) + " %") + "</table>";
            elseif c == "etapa6"
                q_ = R.Sn;  t = t + "<h4>Sensibilidade normalizada S*</h4><p>Variação do resultado, em %, por cada +1 % no dado.</p><table>" + linha("<b>Massa da SAF</b>", "");
                for i_ = 1:6, t = t + linha(q_.massa_nome(i_), num(q_.massa(i_,1),2)); end
                t = t + linha("<b>Consumo do ciclo</b>", "");
                for i_ = 1:7, t = t + linha(q_.ciclo_nome(i_), num(q_.ciclo(i_,1),2)); end
                t = t + "</table>";
            end
            return
        end
        if startsWith(c, "reg")                         % uma linha do registo, com todos os campos
            x = split(extractAfter(c, 3), "_");  q_ = registo(str2double(x(1)));  i_ = str2double(x(2));  j_ = 2 + (x(1) == "2");
            t = "<h4>" + q_.txt(i_,1) + ": " + q_.txt(i_,j_) + "</h4>";  m = setdiff(1:numel(q_.cab), [1 j_]);  t = t + "<table>";
            for j_ = m, t = t + linha(q_.cab(j_), q_.txt(i_,j_)); end
            t = t + "</table>";  return
        end
        if startsWith(c, "dec_qd")                      % quadro de casos: o que mostra e de onde vem
            k_ = str2double(extractAfter(c, 6));  q_ = a1_quadros(R, mapaAtual(), k_);
            t = bloco("Descrição", q_.mostra) + bloco("Leitura", q_.ler) + bloco("Resultado", q_.frase) + bloco("Utilização", "A seleção de uma linha apresenta as fórmulas, as fontes e as notas.") + bloco("Origem", q_.origem + ".") + blocoEstudo(q_.estudo);  return
        end
        if startsWith(c, "lin_")                        % uma linha de um quadro de casos, com todas as colunas do Excel
            x = str2double(split(extractAfter(c, 4), "_"));  q_ = a1_quadros(R, mapaAtual(), x(1));  q_ = q_.det{x(2)};  i_ = min(x(3), size(q_.txt,1));  t = "<h4>" + q_.txt(i_,1) + "</h4><table>";
            for j_ = 2:numel(q_.cab), if q_.txt(i_,j_) ~= "", w_ = q_.cab(j_);  if w_ == "", w_ = "Notas"; end, t = t + linha(w_, q_.txt(i_,j_)); end, end
            t = t + "</table>";  return
        end
        switch c
            case "dec_mtz", t = bloco("Descrição", "Distribuição dos riscos pela probabilidade de ocorrência e pela severidade da consequência.") + ...
                    bloco("Leitura", "A relevância resulta das duas classes: elevada com severidade alta e probabilidade média ou alta, ou severidade média e probabilidade alta. O critério de cada classe está na explicação do registo de riscos.") + ...
                    bloco("Limitações", "Classificação qualitativa: não representa uma probabilidade de falha. Os tons de azul indicam relevância, não cumprimento.");
            case "dec_ris", t = bloco("Descrição", "Riscos da solução recomendada, ordenados por relevância. A seleção de uma linha apresenta a causa, a consequência, a mitigação e a evidência necessária.") + ...
                    bloco("Leitura", "Cada risco compara o valor documentado mais desfavorável com o limiar admitido pelo projeto. Probabilidade alta: a condição já se verifica. Média: o valor ultrapassa o limiar. Baixa: não o atinge, ou só conduz a incumprimento em coincidência com o cenário adverso.") + ...
                    bloco("Severidade", "Alta: incumprimento de um requisito obrigatório. Média: limitação operacional ou penalização de um objetivo. Baixa: sem efeito nos requisitos.") + ...
                    bloco("Limitações", "As classes são qualitativas e não representam probabilidades de falha. Os tons de azul indicam relevância, não cumprimento. Os valores acompanham os parâmetros alterados; os textos são os da folha 7.1 do Excel.");
            case "dec_lim", t = bloco("Descrição", "Limitações do projeto, ordenadas por relevância. A seleção de uma linha apresenta a fundamentação, a consequência na seleção e a forma de a superar.") + ...
                    bloco("Leitura", "Otimista: o modelo favorece o resultado. Conservador: penaliza o resultado. Relevância elevada: o efeito iguala ou excede o limiar admissível, ou não está quantificado num requisito obrigatório. Reduzida: efeito inferior a 10 % do limiar, ou sentido conservador.") + ...
                    bloco("Limitações", "Os tons de azul indicam relevância, não cumprimento. As limitações de cada etapa estão também na explicação da respetiva aba.");
            case "dec_cal", t = bloco("Descrição", "O ciclo prevê um consumo inferior ao dos motores reais. A calibração multiplica-o por um fator, obtido com motores da classe.") + ...
                    bloco("Método", "Fator = consumo real / consumo do ciclo, com o OPR e a TIT de cada motor. O fator é ajustado só com o CT7-5 e é o mesmo para todas as potências. Os restantes quatro motores não entram no ajuste: servem para testar.") + ...
                    bloco("Leitura", "Verde: erro do motor de teste até 5 % (aula 10, diapositivo 3). No motor de ajuste o erro é nulo por construção. O TPE331-11, a 779 kW, excede a tolerância. O motor do projeto fica entre esse motor e o CT7-5: o consumo real pode exceder a estimativa em até " + num(-100*R.Cal.desvio(3,2)/(1 + R.Cal.desvio(3,2)),1) + " %. A potência e o consumo dos motores reais são valores equivalentes, com a potência do jato incluída, como nas fontes [40] e [111]. No ciclo do projeto o jato é nulo na descolagem, pelo que a comparação é coerente. No gráfico, os pontos dentro da faixa cumprem a tolerância.") + ...
                    bloco("Aplicação", "Estima o consumo absoluto do motor do projeto. Não entra no balanço de massa, que utiliza o consumo real do PT6A-67D, nem altera a decisão.") + ...
                    bloco("Limitações", "A TIT do PW120A é estimada pela fonte [111]. O CT7-5 derivado é uma especificação prevista pelo fabricante, não um valor medido (Strack [40]).") + bloco("Origem", "Folha 4 do Excel, linhas 190 a 209.");
            case "dec_req", t = bloco("Descrição", "Verificação das restrições de massa e de volume de cada arquitetura. Cada célula indica o valor absoluto e, entre parênteses, a folga até ao limite. O limite de massa é definido com a margem de projeto.") + ...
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
                    bloco("Limitações", "Diferenças de poucas centésimas não são significativas. A pontuação não substitui os limites de massa e de volume, nem a confirmação no cenário adverso.");
            case "dec_met", t = bloco("Descrição", "Pontuação com os mesmos pesos e outra normalização: a do mínimo-máximo (aula S11, diapositivo 25).") + ...
                    bloco("Leitura", "Verde: mantém-se a arquitetura com maior pontuação. Vermelho: altera-se. A primeira linha é o método adotado no projeto.") + ...
                    bloco("Análise", "Na normalização mínimo-máximo, o melhor valor é 1 e o pior é 0, mesmo para diferenças de 3 %. Com a híbrida incluída, a diferença de massa entre SAF e LH₂ perde relevância e as pontuações são equivalentes. Só com as finalistas, a SAF tem uma vantagem clara.") + ...
                    bloco("Limitações", "A híbrida é dominada pelo LH₂ em massa e energia. A alteração da ordenação por inclusão de uma alternativa dominada é uma limitação conhecida deste método (inversão de ordem).");
            case "dec_mar", t = bloco("Descrição", "Folga entre o valor adotado e o limiar de incumprimento de um requisito ou de alteração da pontuação.") + ...
                    bloco("Leitura", "Folga positiva: limiar não atingido. Amarelo: folga reduzida. A última coluna indica a consequência de ultrapassar o limiar.") + ...
                    bloco("Análise", "Os parâmetros mais críticos são o TRL do LH₂, o peso do CO₂, a temperatura do metal da pá e a potência com um motor inoperativo.") + ...
                    bloco("Limitações", "Cada folga admite que os restantes parâmetros se mantêm constantes. O LH₂ só pode ser recomendado se também cumprir o limite de massa no cenário adverso.");
            case "cores", t = valoresFixos() + bloco("Código de cores", "Verde: cumpre. Vermelho: não cumpre. Amarelo: cumpre com folga inferior a:") + "<table>" + ...
                    linha("Massa", "10 % do limite de propulsão e energia (" + num(mg.massa,0) + " kg)") + linha("Volume", "10 % do limite (" + num(mg.vol,2) + " m³)") + linha("Potência", "5 % da exigida") + ...
                    linha("Metal da pá", "25 K") + linha("Pontuação", "0,05 pontos") + linha("Pesos", "5 pontos percentuais") + linha("TRL", "1 nível") + linha("Eficiência da hélice", "0,05") + "</table>" + ...
                    bloco("Cores nos gráficos", "Cada cor representa sempre a mesma grandeza, na interface e no Excel. O tom claro identifica a segunda condição, por exemplo o caso adverso.") + "<table>" + ...
                    cx(cor.saf, "SAF") + cx(cor.lh2, "LH₂") + cx(cor.hib, "Híbrida") + cx(cor.motor, "Motor do projeto: potência, energia, combustível e consumo") + cx(cor.real, "Motores reais, massa da turbina e critério da massa") + ...
                    cx(cor.tanque, "Sistema de LH₂: tanque, alimentação, permutador") + cx(cor.bat, "Bateria e sistema elétrico") + cx(cor.trl, "TRL") + cx(cor.co2, "CO₂") + cx(cor.cd0, "C_D0") + cx(cor.helice, "Eficiência da hélice") + ...
                    cx(cor.cpv, "Modelo com a composição real dos gases") + linha("Losango preto", "Ponto de projeto") + linha("Tracejado vermelho", "Limite") + "</table>" + ...
                    bloco("Limitações", "Estes valores são uma convenção de leitura da interface. Não constam do guião e não alteram os cálculos nem a decisão.");
            case "explorar", t = bloco("Descrição", "Sensibilidade: quanto reage um resultado quando uma entrada muda (aula S11, diapositivo 3). Propagação da variação de um parâmetro a todos os resultados do projeto, por efeito direto e indireto. Exemplo: TIT → ar mínimo da pá → ciclo → consumo → combustível → tanque → folga → decisão.") + ...
                    bloco("Utilização", "Selecionar a etapa, o parâmetro e o valor, e premir Calcular. As alterações são cumulativas. A seleção de um resultado apresenta a sua variação em toda a gama. A opção Parâmetro secundário repete a curva para três valores de outro parâmetro.") + ...
                    "<h4>Coluna Diferença</h4><table>" + linha("Azul", "Valor alterado face ao caso base") + linha("Vermelho", "Valor em ensaio fora do limite") + linha("Independente", "O resultado não depende do parâmetro") + linha("Sem variação", "Existe dependência, mas o resultado não varia neste valor") + ...
                    linha("Não documentada", "É expectável uma dependência, sem relação quantificada nas fontes") + linha("*", "Variação parcial: uma das dependências não está documentada") + "</table>" + ...
                    bloco("Relações incluídas", "Eficiência do compressor em função da altura das pás; ar mínimo de arrefecimento; consumo real do PT6A-67D corrigido pelo ciclo à carga de cruzeiro; energia consumida pelo LH₂; massa do tanque em função da área e do isolamento. A soma dos pesos da decisão mantém-se igual a 1.") + ...
                    bloco("Limitações", "Cada parâmetro varia apenas na gama documentada. Os parâmetros sem gama aplicável são fixos e têm a indicação (fixo). A lista, por razão, está no botão i da legenda, ao fundo da janela. No caso base, os valores coincidem com os do Excel. Os restantes casos são exploratórios e não alteram a decisão do projeto.");
        end
    end


%% ---------------------------------------------------------------- Lista das referências, numa janela à parte
    function f = verReferencias()
        F = a1_refs();  f = uifigure('Name', 'Referências (numeração da folha Referências do Excel)', 'Color', 'w', 'Position', [80 80 1100 620]);
        gx = uigridlayout(f, [2 1], 'RowHeight', {26, '1x'}, 'BackgroundColor', 'w');
        th = quadro_html(gx);  th.Layout.Row = 2;  X = [string(F.n) string(F.autores) string(F.ano) string(F.titulo) string(F.publicacao) string(F.aplicacao)];  filtrar("");
        cx_ = uieditfield(gx, 'Placeholder', 'Pesquisar por autor, título ou número', 'ValueChangingFcn', @(~,e) filtrar(e.Value));  cx_.Layout.Row = 1;
        function filtrar(s)
            y_ = X(any(contains(X, s, 'IgnoreCase', true), 2), :);  if s == "", y_ = X; end
            mostrarHTML(th, {quadro_bloco(["N.º" "Autores" "Ano" "Título" "Publicação" "Aplicação ao projeto"], y_, 'larg', ["46px" "22%" "60px" "" "24%" "13%"], 'esq', [2 4 5 6], 'cls', "p")});
        end
    end

%% ---------------------------------------------------------------- Explorar: muda-se um parâmetro e vê-se até onde chega o efeito
    function criarExplorar()
        if ~isempty(pX), return, end
        pX = uigridlayout(g, [5 2], 'ColumnWidth', {'1x', 350}, 'RowHeight', {24, 30, 30, '1x', 40}, 'Padding', [12 10 12 8], 'RowSpacing', 8, 'ColumnSpacing', 16, 'BackgroundColor', 'w', 'Visible', 'off');  pX.Layout.Row = 4;  pX.Layout.Column = 2;
        q_ = uigridlayout(pX, [1 2], 'ColumnWidth', {'1x', 22}, 'Padding', 0, 'ColumnSpacing', 4, 'BackgroundColor', 'w');  q_.Layout.Column = [1 2];
        uilabel(q_, 'Text', 'Sensibilidade: efeito de um parâmetro em todo o projeto', 'FontSize', 15, 'FontWeight', 'bold');  botaoInfo(q_, @() "explorar");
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
        tx = quadro_html(pX, @(e) escolherLinha(e));  tx.Layout.Row = 4;  tx.Layout.Column = 1;
        q_ = uigridlayout(pX, [4 1], 'RowHeight', {22, '1x', 26, 52}, 'Padding', 0, 'RowSpacing', 6, 'BackgroundColor', 'w');  q_.Layout.Row = 4;  q_.Layout.Column = 2;
        lx = uilabel(q_, 'Text', '', 'FontWeight', 'bold', 'FontSize', 13);  qx = uigridlayout(q_, [1 1], 'Padding', 0, 'BackgroundColor', 'w', 'Visible', 'off');  axx = uiaxes(qx);
        q2 = uigridlayout(q_, [1 2], 'ColumnWidth', {132, '1x'}, 'Padding', 0, 'BackgroundColor', 'w');  uilabel(q2, 'Text', 'Parâmetro secundário');
        d2 = uidropdown(q2, 'Items', ["nenhum"; string(P.nome(livre))], 'ItemsData', [0; find(livre)], 'Value', 0, 'Tooltip', 'Repete a curva para três valores de um segundo parâmetro', 'ValueChangedFcn', @(~,~) cruzar());
        nx = uilabel(q_, 'Text', '', 'WordWrap', 'on', 'VerticalAlignment', 'top', 'FontColor', [.3 .3 .3]);
        sx = uilabel(pX, 'Text', '', 'WordWrap', 'on', 'FontSize', 14, 'FontWeight', 'bold', 'VerticalAlignment', 'top');  sx.Layout.Row = 5;  sx.Layout.Column = [1 2];
        % No lugar da lista de parâmetros: o que está em ensaio e a descrição do parâmetro
        gx = uigridlayout(g, [4 1], 'RowHeight', {22, 150, 26, '1x'}, 'Padding', 0, 'RowSpacing', 6, 'BackgroundColor', cor.fundo, 'Visible', 'off');  gx.Layout.Row = [1 4];  gx.Layout.Column = 1;
        uilabel(gx, 'Text', 'Alterações em ensaio', 'FontWeight', 'bold', 'FontSize', 14);
        ta = quadro_html(gx);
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
        x3.ValueDisplayFormat = "%." + passos(iX) + "f";  x6.Text = numP(P.minimo(iX), iX);  x8.Text = numP(P.maximo(iX), iX);  if ~livre(iX), x6.Text = "";  x8.Text = ""; end
        x7.MajorTicks = [];  x7.Limits = limites(iX);  if livre(iX), x7.MajorTicks = px;  x7.MajorTickLabels = {}; end
        porValor(ler(d, iX));  x3.Enable = livre(iX);  x7.Visible = livre(iX);  x5.Enable = livre(iX);
        hx.HTMLSource = fichaHTML(iX);  if curva.i ~= iX, curva.i = 0;  d2.Value = 0; end
        mostrarExplorar();
    end
    function p = pontos(i)                              % 13 pontos na gama, com o valor do projeto incluído; inteiros quando é o caso
        p = linspace(P.minimo(i), P.maximo(i), 13);  if ~livre(i), return, end
        if any(strcmp(P.campo{i}, {'t.n_furos','w.TRL_saf','w.TRL_lh2','w.TRL_hib'})), p = ceil(P.minimo(i)):floor(P.maximo(i)); end
        p = unique(min(max(round(p, passos(i)), P.minimo(i)), P.maximo(i)));  [~, k_] = min(abs(p - ler(base, i)));  p(k_) = ler(base, i);
    end
    function x = pontoPerto(x), [~, k_] = min(abs(px - x));  x = px(k_); end
    function porValor(x), x3.Value = x;  x7.Value = noCursor(x, iX); end
    function correr()
        if x3.Value < P.minimo(iX) || x3.Value > P.maximo(iX)
            uialert(fig, "Gama documentada: " + numP(P.minimo(iX),iX) + " a " + numP(P.maximo(iX),iX) + ".", 'Valor inválido', 'Icon', 'warning');  porValor(ler(d, iX));  return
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
            curva.Y = Y;  curva.nome = arrayfun(@(z) numP(z,i2), v_) + " " + strrep(P.unidade{i2}, '-', '');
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
        linhas = lin;  DX = D;  n_ = size(D,1);  e_ = zeros(n_, 5);  cd = [4 7 3];  cl_ = [4 4 3];      % azul: mudou · lilás: sem fonte · vermelho: passa o limite
        for j_ = 1:3, m = est(est(:,2) == j_, 1);  e_(m, cl_(j_)) = cd(j_); end
        mostrarHTML(tx, {quadro_bloco(["Resultado" "Base" "Ensaio" "Diferença" "%"], D, 'est', e_, 'larg', ["" "68px" "68px" "104px" "56px"], 'grupo', cb, 'clique', true, 'cls', "p")});
        % O que está em ensaio
        A = cell(0,3);  for j_ = 1:height(P), x = ler(d,j_);  y = ler(base,j_);  if x ~= y, A(end+1,:) = {P.nome{j_}, char(numP(y,j_)), char(numP(x,j_))}; end, end %#ok<AGROW>
        DA = A;  mostrarHTML(ta, {quadro_bloco(["Parâmetro" "Base" "Ensaio"], A, 'larg', ["" "64px" "64px"], 'cls', "p")});  bL.Enable = ~isempty(A);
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
            if a ~= "Nenhuma" && p_ ~= a, t = t + " A maior pontuação é a de " + p_ + ", que não cumpre no cenário adverso."; end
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
        [f, p] = uiputfile({'*.png';'*.pdf'}, 'Guardar gráfico', char("sensibilidade_" + strrep(P.campo{iX}, '.', '_') + ".png"));  figure(fig);
        if f == 0, return, end
        title(axx, strrep(sB.nome(curva.sel), '_', '\_'));  exportgraphics(axx, fullfile(p,f), 'Resolution', 300, 'BackgroundColor', 'white');  title(axx, '');
    end
    function escolherCurva(j), curva.sel = j;  desenharCurva(); end
    function exportarExploracao()
        if curva.i == 0, uialert(fig, 'É necessário executar primeiro o cálculo na aba Sensibilidade.', 'Exportar sensibilidade', 'Icon', 'info'); return, end
        [f, p] = uiputfile('*.xlsx', 'Exportar sensibilidade', 'exploracao.xlsx');  figure(fig);  if f ~= 0, escreverExploracao(fullfile(p,f)); end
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
        r = struct('situacao', situacao(a1_saidas(R)), 'frase', sx.Text, 'nota', nx.Text, 'linhas', numel(linhas), 'curva', curva, 'tabela', {DX}, 'd', d, 'R', R);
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
        t = "Fig_" + strrep(info(nG).num, ".", "_") + "_" + regexprep(strrep(info(nG).titulo, ":", ""), '\s+', '_') + ".png";  desenho = @(a) a1_grafico(a, nG, R);
        if sel(eA) == -8, t = "Calibracao_do_ciclo.png";  desenho = @(a) a1_grafico_calibracao(a, R); end
        guardarDesenho(t, desenho);
    end
    function guardarCenario()
        C = lerCenarios();  k_ = cen(eA);  guardarDesenho("Cenario_PC" + eA + "_" + regexprep(regexprep(C(k_).botao, '[:,]', ''), '\s+', '_') + ".png", @(a) a1_grafico_cenario(a, C, k_));
    end
    function guardarDesenho(t, desenho)
        [f, p] = uiputfile({'*.png';'*.pdf'}, 'Guardar figura', char(t));  figure(fig);  if f ~= 0, exportarDesenho(fullfile(p,f), desenho); end
    end
    function exportarDesenho(nome, desenho)             % desenhada à parte: fundo branco e tamanho sempre igual
        h = figure('Visible', 'off', 'Color', 'w', 'Position', [50 50 760 480]);  desenho(nexttile(tiledlayout(h, 1, 1, 'Padding', 'compact')));
        exportgraphics(h, nome, 'Resolution', 300, 'Padding', 'figure');  close(h);
    end

%% ---------------------------------------------------------------- Acesso para os testes
    function s = estado()
        s = struct('d', d, 'R', R, 'V', V, 'etapa', eA, 'figura', sel(eA), 'cenario', cen(eA), 'grupo', dg.Value, 'objetivo', to.Text, 'titulo', lg.Items{lg.ValueIndex}, 'leitura', leitura, 'frase', tl.Text, ...
                   'aviso', av.Text, 'linhas', numel(idx), 'info', "", 'ficha', hp.HTMLSource, 'alt', {{}}, 'res', {{}});
        if ~isempty(hi), s.info = hi.HTMLSource; end
        if ~isempty(pX), s.alt = DA;  s.res = DX; end
    end
    function separador(k), tg.SelectedTab = ab(k);  trocar(); end
    function irGrafico(k), eA = str2double(extractAfter(info(k).grupo, 2));  sel(eA) = k;  cen(eA) = 1;  separador(eA); end
    function irDecisao(k), e_ = 7 - 3*(k == -8);  sel(e_) = k;  cen(e_) = 1;  separador(e_); end
    function irQuadro(k), e_ = LQ.etapa(k);  sel(e_) = -8-k;  cen(e_) = 1;  separador(e_); end
    function clicarQuadro(i, b), abrirRegisto(struct('Indices', [i 1 b])); end
    function irCenario(e, k), cen(e) = k;  separador(e); end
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
    if any(contains(t, ["." "-"])), a.([q 'Tick']) = a.([q 'Tick']);  a.([q 'TickLabel']) = strrep(strrep(t, '.', ','), '-', '−'); end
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
