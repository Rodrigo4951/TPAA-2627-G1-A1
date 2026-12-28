function t = formato(x, f)
%FORMATO  Escreve um número com o formato da célula do Excel e vírgula decimal.
if abs(x) < 1e-12, x = 0; end
f = char(f);  p1 = extractBefore([f ';'], ';');                 % parte dos positivos
pct = any(p1 == '%');  if pct, x = 100*x; end
if any(strcmp(f, {'General','@',''}))
    t = sprintf('%.10g', x);
else
    dec = 0;  k = strfind(p1, '.');
    if ~isempty(k), dec = sum(p1(k(1)+1:end) == '0'); end
    t = sprintf('%.*f', dec, round(x, dec));                    % arredonda como o Excel
    if all(ismember(t, '-0.')), t = strrep(t, '-', ''); end     % sem "-0"
    if contains(p1, '#,##'), t = milhares(t); end
    if contains(p1, '+') && x >= 0, t = ['+' t]; end            % o zero usa o formato dos positivos
    if x == 0 && count(string(f), ';') == 2, t = '0'; end
end
t = strrep(t, '.', ',');
if pct, t = [t '%']; end
end

function t = milhares(t)
p = strfind(t, '.');  if isempty(p), p = numel(t) + 1; end
for k = p(1)-4:-3:1
    if t(k) ~= '-', t = [t(1:k) ' ' t(k+1:end)]; end
end
end
