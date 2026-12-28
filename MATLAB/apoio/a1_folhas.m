function Q = a1_folhas(mapa, i)
%A1_FOLHAS  Quadros das folhas do Excel, com os números calculados pelo MATLAB.
%   L = a1_folhas()        -> lista dos quadros (folha e título)
%   Q = a1_folhas(mapa, i) -> quadro i: Q.cab (cabeçalho), Q.txt (texto das células), Q.chave
%   Os textos e a disposição vêm de dados/folhas_excel.json; os valores vêm de a1_mapa.
persistent D textos
if isempty(D)
    J = jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'folhas_excel.json')));
    D = J.quadros;  textos = containers.Map({J.textos.k}, {J.textos.x});
end
if nargin == 0
    Q = table(string({D.folha}'), string({D.titulo}'), 'VariableNames', {'folha','titulo'});
    return
end
q = D(i);  L = q.linhas;
if iscell(L), L = vertcat(L{:}); L = reshape(L, [], numel(q.linhas))'; end
n = size(L,1);  c = size(L,2);
txt = strings(n,c);  chave = strings(n,c);
for a = 1:n
    for b = 1:c
        p = split(string(L{a,b}), '|');  x = join(p(3:end), '|');
        switch p(1)
            case "C", chave(a,b) = x;  y = mapa(char(x));
                if ischar(y), txt(a,b) = y; else, txt(a,b) = formato(y, p(2)); end
            case "E", chave(a,b) = extractBefore(x, '§');
                % só o primeiro § separa a célula da expressão
                txt(a,b) = nota(extractAfter(x, strlength(chave(a,b)) + 1), mapa, textos);
            otherwise, txt(a,b) = x;
        end
    end
end
Q.folha = string(q.folha);  Q.titulo = string(q.titulo);
Q.cab = txt(1,:);  Q.txt = txt(2:end,:);  Q.chave = chave(2:end,:);
end
