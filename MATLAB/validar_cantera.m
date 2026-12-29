function T = validar_cantera(dissociacao)
%VALIDAR_CANTERA  Repete o ciclo no Cantera e compara com o cálculo próprio (cp variável).
%   validar_cantera(false) desliga a dissociação: mostra de onde vem a diferença que sobra.
%   Precisa do Cantera para Python:  py -m pip install cantera
%   É independente do cálculo do projeto: outros coeficientes (GRI-Mech 3.0), equilíbrio químico com
%   dissociação, e compressão e expansão feitas em 200 passos pequenos em vez de fórmulas de entropia.
if nargin < 1, dissociacao = true; end
pasta = fileparts(mfilename('fullpath'));
addpath(pasta, fullfile(pasta,'modelo'), fullfile(pasta,'apoio'));
try
    ct = py.importlib.import_module('cantera');
catch
    error('validar_cantera:falta', 'O Cantera não está instalado no Python do MATLAB. No terminal: py -m pip install cantera');
end
d = a1_dados();  R = a1_modelo(d);  X = R.X;  t = d.t;
gas = ct.Solution('gri30.yaml');  gas.basis = 'mass';
zB  = @(T3) t.zeta;

cr = entradas_ciclo(d, R.M, "cruzeiro");  to = entradas_ciclo(d, R.M, "descolagem");
pw = to;  pw.OPR = d.c.OPR_ref;  pw.TIT = d.c.TIT_ref;
hc = cr;  hc.PCI = d.a.PCI_H2;  ht = to;  ht.PCI = d.a.PCI_H2;
casos = {'SAF, cruzeiro'            cr "SAF" zB       X.cr
         'SAF, descolagem'          to "SAF" zB       X.to
         'SAF, dados do CT7-5'      pw "SAF" zB       X.pw
         'H2, cruzeiro'             hc "H2"  zB       X.H2cr
         'H2, descolagem'           ht "H2"  zB       X.H2to};
fprintf('\nCantera %s\n%-22s %10s %10s %9s | %8s %8s | %9s %9s\n', string(py.getattr(ct,'__version__')), ...
        'Caso', 'c projeto', 'c Cantera', 'dif. (%)', 'T3', 'T3 Cant.', 'cp a TIT', 'cp Cant.');
for i = 1:size(casos,1)
    s = no_cantera(gas, casos{i,2}, casos{i,3}, casos{i,4}, dissociacao);  n = casos{i,5};
    fprintf('%-22s %10.2f %10.2f %9.2f | %8.1f %8.1f | %9.1f %9.1f\n', casos{i,1}, n.c, s.c, 100*(n.c/s.c-1), n.T3, s.T3, n.cp4, s.cp4);
    L(i,:) = {casos{i,1}, n.c, s.c, n.c/s.c-1, n.w, s.w, n.T3, s.T3, n.T5, s.T5, n.cp4, s.cp4, n.g4, s.g4, s.cp_med, s.g_med}; %#ok<AGROW>
end
T = cell2table(L, 'VariableNames', {'caso','c','c_cantera','dif','w','w_cantera','T3','T3_cantera','T5','T5_cantera','cp4','cp4_cantera','g4','g4_cantera','cp_med_cantera','g_med_cantera'});
fprintf('\nMaior diferença no consumo: %.2f %%\n', 100*max(abs(T.dif)));
end

function s = no_cantera(gas, e, comb, zeta, dissociacao)
ar0 = 'N2:0.78084,O2:0.20946,AR:0.00934,CO2:0.0004';
V0 = e.M*sqrt(e.ga*e.R*e.T0);

% Admissão isentrópica e compressor em passos pequenos: dh = dh_ideal/η
estado(gas, e.T0, e.p0, ar0);  h0 = double(gas.h);
gas.SP = py.tuple({gas.s, e.p0});
gas.HP = py.tuple({h0 + V0^2/2, e.p0});  T2 = double(gas.T);
estado(gas, e.T0, e.p0, ar0);  s0 = double(gas.s);
gas.HP = py.tuple({h0 + e.nd*V0^2/2, e.p0});  T2s = double(gas.T);              % só ηd da energia cinética dá pressão
p2 = fzero(@(p) entropia(gas, T2s, p*1e5) - s0, e.p0/1e5*[0.9 1.5])*1e5;
estado(gas, T2, p2, ar0);  h2 = double(gas.h);
[s.T3, h3] = passos(gas, e.OPR*p2, 1/e.npc);
estado(gas, 298.15, 101325, ar0);  h298a = double(gas.h);

% Combustor: o combustível entra a 25 °C; os produtos ficam em equilíbrio químico a TIT
p4 = (1-e.dp/100)*e.OPR*p2;  f = 0.02;
for i = 1:12
    g = gas_ideal(comb, f);                                     % só a estequiometria (átomos)
    Y = sprintf('N2:%.12g,O2:%.12g,AR:%.12g,CO2:%.12g,H2O:%.12g', g.x);
    estado(gas, 298.15, 101325, Y);  h298g = double(gas.h);
    estado(gas, e.TIT, p4, Y);  if dissociacao, gas.equilibrate('TP'); end
    h4 = double(gas.h);
    f1 = ((h4 - h298g) - (h3 - h298a))/(e.nb*e.PCI*1e6 - (h4 - h298g));
    if abs(f1-f) < 1e-10, break, end
    f = f1;
end
s.f = f;  s.cp4 = double(gas.cp);  s.g4 = s.cp4/double(gas.cv);
queimado = gas.state;                                           % T, densidade e composição a TIT
z = zeta(s.T3);  zar = z*(1+f)/(1+z*(1+f));  f = (1-zar)*f;  g = 1 + f - zar;    % o ar de arrefecimento não recebe combustível

% Turbina em passos pequenos até p5; tubeira isentrópica até p0
gas.SP = py.tuple({gas.s, e.p0});  h9 = double(gas.h);          % eficiência isentrópica da turbina, até à pressão ambiente
gas.state = queimado;  [~, h9p] = passos(gas, e.p0, e.npt);  nt = (h4 - h9p)/(h4 - h9);
V9 = V0*e.nn/(e.np*e.ncx*e.nm*nt);
if V9 == 0, p5 = e.p0; else, p5 = fzero(@(p) tubeira(p*1e5), e.p0/1e5*[1.0001 1.6])*1e5; end
gas.state = queimado;  [s.T5, h5] = passos(gas, p5, e.npt);
s.cp_med = (h4-h5)/(e.TIT-s.T5);  s.g_med = s.cp_med/(s.cp_med - 8314.462618/double(gas.mean_molecular_weight));

wt = g*(h4-h5)/1000;  s.w = (e.nm*wt - (h3-h2)/1000)*e.ncx;
Fj = g*V9 - V0;
s.c = f/(s.w + Fj*V0/e.np/1000)*3.6e6;

    function y = tubeira(p)
        gas.state = queimado;  [~, h] = passos(gas, p, e.npt);
        gas.SP = py.tuple({gas.s, e.p0});
        y = e.nn*(h - double(gas.h)) - V9^2/2;
    end
end

function [T, h] = passos(gas, pf, k)
% Leva o gás até pf em 200 passos isentrópicos, corrigindo a entalpia de cada um por k (1/η ou η)
p = double(gas.P)*(pf/double(gas.P)).^((1:200)/200);  h = double(gas.h);
for q = p
    gas.SP = py.tuple({gas.s, q});
    h = h + k*(double(gas.h) - h);
    gas.HP = py.tuple({h, q});
end
T = double(gas.T);
end
function estado(gas, T, p, X), gas.TPX = py.tuple({T, p, X}); end
function y = entropia(gas, T, p), gas.TP = py.tuple({T, p});  y = double(gas.s); end
