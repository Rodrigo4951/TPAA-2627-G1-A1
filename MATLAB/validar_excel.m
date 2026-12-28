function ok = validar_excel(ficheiro)
%VALIDAR_EXCEL  Compara todas as células calculadas do Excel com o MATLAB.
%   validar_excel()  usa o ficheiro "A1 Project Mission.xlsx" da pasta acima.
%   Tolerância: 0,0001 % em cada número; os textos têm de ser iguais.
pasta = fileparts(mfilename('fullpath'));
addpath(pasta, fullfile(pasta,'modelo'), fullfile(pasta,'apoio'));
if nargin < 1, ficheiro = fullfile(pasta, '..', 'A1 Project Mission.xlsx'); end

mapa = a1_mapa(a1_modelo());
ch = string(mapa.keys');  folha = extractBefore(ch, '!');  cel = extractAfter(ch, '!');
total = 0;  dif = 0;
for f = unique(folha)'
    X = readcell(ficheiro, 'Sheet', a1_nomes(f), 'Range', 'A1:Z400');
    k = find(folha == f);  mau = strings(0);
    for i = k'
        r = char(cel(i));  L = str2double(r(r >= '0' & r <= '9'));  c = r(r >= 'A') - 'A' + 1;
        y = X{L, c};  x = mapa(char(ch(i)));
        if isnumeric(x) && isnumeric(y), igual = abs(x-y) <= max(1e-6*abs(y), 1e-9);
        elseif ismissing(y),             igual = false;
        else,                            igual = string(x) == string(y);
        end
        if ~igual, mau(end+1) = sprintf('%s: MATLAB %s, Excel %s', ch(i), string(x), string(y)); end %#ok<AGROW>
    end
    fprintf('%-24s %5d células, %d diferentes\n', a1_nomes(f), numel(k), numel(mau));
    if ~isempty(mau), fprintf('   %s\n', mau(1:min(10,end))); end
    total = total + numel(k);  dif = dif + numel(mau);
end
ok = dif == 0;
fprintf('%-24s %5d células, %d diferentes\n', 'TOTAL', total, dif);
end
