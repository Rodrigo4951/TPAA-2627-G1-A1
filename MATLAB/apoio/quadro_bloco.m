function b = quadro_bloco(cab, txt, op)
%QUADRO_BLOCO  Prepara um quadro para quadro_html: cabeçalho, texto, cores, larguras e alinhamento.
%   op.est: 0 sem cor, 1 cumpre, 2 folga reduzida, 3 não cumpre, 4 alterado, 5 e 6 relevância, 7 não documentado (matriz do tamanho de txt)
%   op.larg: larguras das colunas ("" reparte o que sobra) · op.esq: colunas à esquerda (1 por omissão; as outras ao centro)
%   op.nc, op.nl: colunas e linhas a negrito · op.grupo: linhas de separação · op.clique · op.tit · op.cls: "p" compacto, "u" uma só linha
arguments
    cab, txt, op.est = [], op.larg = [], op.esq = 1, op.nc = [], op.nl = [], op.grupo = [], op.clique = false, op.tit = "", op.cls = ""
end
txt = string(txt);  [n, m] = size(txt);  if n == 0, txt = strings(0, numel(cab));  m = numel(cab); end
txt = regexprep(txt, '(?<![\w)\]])-(?=\d)', '−');  txt(txt == "-") = "–";  txt(ismissing(txt)) = "";      % sinal de menos e traço
persistent paleta
if isempty(paleta), c = a1_cores();  q = round(255*[c.estado; c.mudou; c.relev; .90 .86 .95]);  paleta = ["" compose("#%02x%02x%02x", q)']; end
if isempty(op.est), op.est = zeros(n, m); end
if isempty(op.larg), op.larg = strings(1, m); end
linhas = @(x) reshape(arrayfun(@(i) {cellstr(x(i,:))}, 1:n), 1, []);
sim = @(q, k) num2cell(double(ismember(1:k, q)));
b = struct('tit', char(op.tit), 'cls', char(op.cls), 'clique', double(op.clique));
b.cab = cellstr(string(cab(:)'));  b.lin = linhas(txt);  b.cor = linhas(reshape(paleta(op.est + 1), n, m));  b.larg = cellstr(string(op.larg(:)'));
b.esq = sim(op.esq, m);  b.nc = sim(op.nc, m);  b.nl = sim(op.nl, n);  b.grupo = sim(op.grupo, n);
end
