function s = ciclo_cp_variavel(e, comb, zeta)
%CICLO_CP_VARIAVEL  O mesmo ciclo de ciclo_turbohelice, com a composição real dos gases e cp variável.
%   e    entradas (as mesmas de entradas_ciclo)
%   comb "SAF" ou "H2": muda a composição dos gases; e.PCI tem de ser o do combustível
%   zeta função ζ(T3) que dá o ar de arrefecimento
%   Em vez de cp·ΔT usam-se entalpias h(T); em vez de T^(γ/(γ−1)) usam-se entropias s(T).
ar = gas_ideal("SAF", 0);
Tinv = @(fun, y, T) fzero(@(x) fun(x) - y, T);                  % temperatura que dá o valor y

% 0 -> 2  admissão, com a eficiência ηd aplicada à energia cinética recuperada
s.V0 = e.M*sqrt(e.ga*e.R*e.T0);
s.T2 = Tinv(ar.h, ar.h(e.T0) + s.V0^2/2, e.T0);
T2s  = Tinv(ar.h, ar.h(e.T0) + e.nd*s.V0^2/2, e.T0);
s.p2 = e.p0*exp((ar.s(T2s) - ar.s(e.T0))/ar.R);

% 2 -> 3  compressor politrópico: Δs° = R·ln(OPR)/η
s.T3 = Tinv(ar.s, ar.s(s.T2) + ar.R*log(e.OPR)/e.npc, s.T2*e.OPR^0.32);
s.wc = (ar.h(s.T3) - ar.h(s.T2))/1000;                          % kJ/kg

% 3 -> 4  combustor: a composição depende de f, por isso itera-se
s.p4 = (1 - e.dp/100)*e.OPR*s.p2;  s.f = 0.02;
for i = 1:20
    gas = gas_ideal(comb, s.f);  h4 = gas.h(e.TIT);
    novo = (h4 - ar.h(s.T3))/(e.nb*e.PCI*1e6 - h4);
    if abs(novo - s.f) < 1e-12, break, end
    s.f = novo;
end
s.cp4 = gas.cp(e.TIT);  s.g4 = s.cp4/(s.cp4 - gas.R);           % para comparar com a Tabela A-17

fc = s.f;  s.zeta = zeta(s.T3);                                 % o ar que arrefece a pá não recebe combustível
s.b = s.zeta*(1+fc)/(1 + s.zeta*(1+fc));  s.f = (1 - s.b)*fc;  s.gas = 1 + s.f - s.b;

% 4 -> 9  turbina (politrópica) e tubeira até p0, com a mesma velocidade de escape ótima
s4   = gas.s(e.TIT);
T9i  = Tinv(gas.s, s4 - gas.R*log(s.p4/e.p0), 0.55*e.TIT);      % expansão ideal até à pressão ambiente
T9p  = Tinv(gas.s, s4 - e.npt*gas.R*log(s.p4/e.p0), 0.55*e.TIT);
s.nt = (h4 - gas.h(T9p))/(h4 - gas.h(T9i));                     % eficiência isentrópica da turbina
s.V9 = s.V0*e.nn/(e.np*e.ncx*e.nm*s.nt);
s.T5 = fzero(@(T5) expansao(T5), [500 e.TIT-1]);
s.cp_med = (h4 - gas.h(s.T5))/(e.TIT - s.T5);                   % cp médio na turbina
s.g_med  = s.cp_med/(s.cp_med - gas.R);

s.wt  = s.gas*(h4 - gas.h(s.T5))/1000;
s.w   = (e.nm*s.wt - s.wc)*e.ncx;
s.Fj  = s.gas*s.V9 - s.V0;
s.weq = s.w + s.Fj*s.V0/e.np/1000;
s.c   = s.f/s.weq*3.6e6;                              % g/kWh
s.eta = s.w/(s.f*e.PCI*1000);

    function y = expansao(T5)
        % p5 pela turbina tem de ser igual a p5 pela tubeira: devolve a diferença em ln(p)
        ln_turb = (s4 - gas.s(T5))/(e.npt*gas.R);               % ln(p4/p5)
        T9s     = Tinv(gas.h, gas.h(T5) - s.V9^2/(2*e.nn), T5); % fim da expansão ideal na tubeira
        ln_tub  = (gas.s(T5) - gas.s(T9s))/gas.R;               % ln(p5/p0)
        y = ln_turb + ln_tub - log(s.p4/e.p0);
    end
end
