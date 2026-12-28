function S = analise_total(mostrar)
%ANALISE_TOTAL  Uma entrada de cada vez chega? Interações no ciclo e na pá (folha PC6, secção 19).
%   Todas as combinações dos extremos: ciclo (incertezas, decisões e tudo junto) e pá.
%   A massa da SAF e do LH₂ está em pc6_incerteza (fatorial da secção 14).
if nargin < 1, mostrar = true; end
pasta = fileparts(mfilename('fullpath'));
addpath(pasta, fullfile(pasta,'modelo'), fullfile(pasta,'apoio'));
d0 = a1_dados();  R0 = a1_modelo(d0);

%% 1. Ciclo em cruzeiro: 7 entradas nos extremos
c = d0.c;  nm = {'npc' 'npt' 'PCI' 'dp' 'TIT' 'OPR' 'zeta'};
L = [0.82 0.92; 0.87 0.94; 41 44; 2 6; c.TIT-100 c.TIT+100; 15 25; 0.03 0.06];
e0 = entradas_ciclo(R0.d, R0.M, "cruzeiro");  e0.zeta = d0.t.zeta;
S.ciclo = fatorial(L, @(x) consumo(e0, nm, x));
S.incertezas = fatorial(L([1:4 7],:), @(x) consumo(e0, nm([1:4 7]), x));
S.decisoes   = fatorial(L(5:6,:), @(x) consumo(e0, nm(5:6), x));
S.ciclo.soma_isolados = 0;
for k = 1:7
    e = e0;  a = zeros(1,2);
    for h = 1:2, e.(nm{k}) = L(k,h);  s = ciclo_turbohelice(e);  a(h) = s.c - R0.C.cr.c; end
    S.ciclo.soma_isolados = S.ciclo.soma_isolados + max(a);
end
S.ciclo.pior_dif = max(S.ciclo.y) - R0.C.cr.c;

%% 2. Pá na descolagem: 8 entradas nos extremos
nm = {'hg' 'hc' 'perfil' 't_tbc' 'zeta' 'd_furo' 'n_furos' 't_w'};
L = [-0.25 0.25; -0.25 0.25; 0 0.10; 1e-4 2e-4; 0.04 0.05; 8e-4 1e-3; 8 12; 5e-4 1e-3];
S.pa = fatorial(L, @(x) metal(R0, nm, x));
S.pa.acima = sum(S.pa.y > d0.t.T_lim);  S.pa.acima_liga = sum(S.pa.y > d0.t.T_cmsx);

if ~mostrar, return, end
fprintf('Ciclo, incertezas: interações %.1f %%, de %.0f a %.0f g/kWh · decisões: %.1f %%\n', 100*(1-S.incertezas.R2), min(S.incertezas.y), max(S.incertezas.y), 100*(1-S.decisoes.R2));
fprintf('Ciclo, tudo: interações %.1f %%, pior caso %.0f g/kWh (+%.0f; soma dos isolados +%.0f)\n', 100*(1-S.ciclo.R2), max(S.ciclo.y), S.ciclo.pior_dif, S.ciclo.soma_isolados);
fprintf('Pá: interações %.1f %%, pior caso %.0f K, acima de T_lim %d de %d, acima da liga %d\n', 100*(1-S.pa.R2), max(S.pa.y), S.pa.acima, numel(S.pa.y), S.pa.acima_liga);
if nargout == 0, clear S, end
end

function F = fatorial(L, fun)
% Todas as combinações dos extremos e regressão linear múltipla: 1 − R² são as interações
k = size(L,1);  F.X = 2*(dec2bin(0:2^k-1) - '0') - 1;  F.y = zeros(2^k, 1);
for i = 1:2^k, F.y(i) = fun(L(sub2ind([k 2], 1:k, 1 + (F.X(i,:) > 0)))); end
A = [ones(2^k,1) F.X];  b = A\F.y;  S = sum((F.y - mean(F.y)).^2);
F.R2 = 1 - sum((F.y - A*b).^2)/S;  F.peso = 2^k*b(2:end).^2/S;
end
function c = consumo(e, nm, x)
for k = 1:numel(nm), e.(nm{k}) = x(k); end
s = ciclo_turbohelice(e);  c = s.c;
end
function Tm = metal(R, nm, x)
q = R.d.t;  a = struct('hg',x(1), 'hc',x(2), 'perfil',x(3));
for k = 4:numel(nm), q.(nm{k}) = x(k); end
b = pa_furos(R.d.c.TIT, R.T.Tc(2), R.T.mg(2), R.T.p4(2), q.zeta, q, a);  Tm = b.Tm;
end
