function F = a1_refs(texto)
%A1_REFS  Referências numeradas, iguais às da folha Referências do Excel.
%   F = a1_refs()       -> tabela com todas (n, autores, ano, titulo, publicacao, ligacao)
%   F = a1_refs(texto)  -> só as que o texto cita, por exemplo "Cai et al. [3], tabela VIII"
persistent T
if isempty(T), T = struct2table(jsondecode(fileread(fullfile(fileparts(mfilename('fullpath')), '..', 'dados', 'referencias.json')))); end
F = T;
if nargin > 0, k = regexp(char(texto), '\[(\d+)\]', 'tokens');  F = T(ismember(T.n, str2double(string(k))), :); end
end
