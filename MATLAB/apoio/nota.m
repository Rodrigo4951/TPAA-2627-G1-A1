function t = nota(expr, mapa, textos)
%NOTA  Calcula o texto de uma nota do Excel que tem números dentro da frase.
%   As expressões foram traduzidas das fórmulas do Excel; v("PC1!B9") lê uma célula do mapa.
t = string(eval(expr));  %#ok<EVLCS>

    function x = v(ref)
        ref = char(ref);
        if contains(ref, ':')                                    % gama numa só linha ou coluna
            [f, r] = strtok(ref, '!');  g = split(string(r(2:end)), ':');
            c = extract(g, lettersPattern);  l = double(extract(g, digitsPattern));  x = {};
            for a = l(1):l(2)
                for b = char(c(1)):char(c(2)), x{end+1} = mapa(sprintf('%s!%s%d', f, b, a)); end %#ok<AGROW>
            end
            if all(cellfun(@isnumeric, x)), x = [x{:}]; else, x = string(x); end
        elseif isKey(mapa, ref),   x = mapa(ref);
        elseif isKey(textos, ref), x = textos(ref);
        else, x = NaN;
        end
    end
end

function t = junta(varargin)                                     % operador & do Excel
t = "";
for i = 1:nargin
    x = varargin{i};
    if isnumeric(x), x = strrep(sprintf('%.10g', x), '.', ','); end
    t = t + x;
end
end
function t = fixo(x, n, semMilhares)                             % FIXED
if nargin < 2, n = 2; end
if nargin < 3, semMilhares = false; end
if ~isscalar(x), t = ""; return, end                            % texto em vez de número: o ramo do SE que não se usa
x = round(x, n);  f = ['0.' repmat('0',1,max(n,0))];  if ~semMilhares, f = ['#,##' f]; end
t = string(formato(x, f));
end
function y = arred(x, n), y = round(x, n); end
function t = pct(x, ~), t = string(formato(x, '0%')); end
function y = se(c, a, b), if c, y = a; else, y = b; end, end
function y = minimo(varargin), y = min([varargin{:}]); end
function y = maximo(varargin), y = max([varargin{:}]); end
function y = soma(varargin), y = sum([varargin{:}]); end
function y = e_(varargin), y = all([varargin{:}]); end
function t = meio(s, i, n), s = char(s); t = string(s(i:min(end, i+n-1))); end
function n = conta(x, crit)                                      % COUNTIF
crit = string(crit);  op = regexp(crit, '^(>=|<=|<>|>|<|=)', 'match', 'once');
if ismissing(op) || op == "", n = sum(x == crit); return, end
y = double(strrep(extractAfter(crit, strlength(op)), ',', '.'));
switch op
    case ">=", n = sum(x >= y);   case "<=", n = sum(x <= y);
    case ">",  n = sum(x > y);    case "<",  n = sum(x < y);
    case "=",  n = sum(x == y);   otherwise, n = sum(x ~= y);
end
end
function y = pi_(), y = pi; end
