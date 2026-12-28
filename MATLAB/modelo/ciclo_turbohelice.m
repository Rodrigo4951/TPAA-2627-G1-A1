function s = ciclo_turbohelice(e)
%CICLO_TURBOHELICE  Ciclo de um turbo-hélice por 1 kg de ar (folha PC4, passos 0 a 9).
%   Entradas (estrutura e): T0 p0 M | OPR TIT | npc npt dp nb nm ncx nn np | PCI (MJ/kg)
%                           ga R (ar) | cpg gg Tref (gases) | zeta (ar/gás) ou zar (ar/ar)
%   Análise quente: gases com cpg e gg. Análise fria: cpg = cp do ar, gg = ga, Tref = 0.
cpa = e.ga*e.R/(e.ga-1);   kg = (e.gg-1)/e.gg;

% 0 -> 2  admissão sem perdas
s.V0 = e.M*sqrt(e.ga*e.R*e.T0);
s.T2 = e.T0*(1 + (e.ga-1)/2*e.M^2);
s.p2 = e.p0*(s.T2/e.T0)^(e.ga/(e.ga-1));
if isfield(e,'pid'), s.p2 = s.p2*e.pid; end                     % perda na admissão: só nas hipóteses alternativas

% 2 -> 3  compressor
s.T3 = s.T2*e.OPR^((e.ga-1)/(e.ga*e.npc));
s.p3 = e.OPR*s.p2;
s.wc = cpa*(s.T3 - s.T2)/1000;                                  % kJ/kg de ar

% 3 -> 4  combustor: energia contada a partir de Tref, a temperatura a que se mede o PCI
s.p4 = (1 - e.dp/100)*s.p3;
s.f  = (e.cpg*(e.TIT - e.Tref) - cpa*(s.T3 - e.Tref))/(e.nb*e.PCI*1e6 - e.cpg*(e.TIT - e.Tref));

% Ar de arrefecimento: da fração do gás (PC3) para a fração do ar do compressor
if isfield(e,'zar') && ~isempty(e.zar)
    s.zar  = e.zar;   s.zeta = s.zar/((1-s.zar)*(1+s.f));
else
    s.zeta = e.zeta;  s.zar  = s.zeta*(1+s.f)/(1 + s.zeta*(1+s.f));
end

% 4 -> 9  turbina e tubeira ligadas pela velocidade de escape ótima (El-Sayed, 6.4.3)
s.V9  = s.V0*e.nn/(e.np*e.ncx*e.nm*e.npt);
s.T5a = e.TIT*(e.p0/s.p4)^(e.npt*kg);                           % 1.ª estimativa, sem jato
it    = @(T5) e.TIT*((e.p0/s.p4)^kg/(1 - s.V9^2/(2*e.cpg*e.nn*T5)))^e.npt;
s.T5b = it(s.T5a);                                              % 1.ª iteração
s.T5  = it(s.T5b);                                              % 2.ª iteração: já não muda
s.p5  = s.p4*(s.T5/e.TIT)^(1/(kg*e.npt));
s.T9  = s.T5 - s.V9^2/(2*e.cpg);

% Trabalho e desempenho (o ar de arrefecimento não produz trabalho)
s.wt  = (1-s.zar)*(1+s.f)*e.cpg*(e.TIT - s.T5)/1000;            % kJ/kg de ar
s.w   = (e.nm*s.wt - s.wc)*e.ncx;                               % no veio da hélice
s.Fj  = (1 + (1-s.zar)*s.f)*s.V9 - s.V0;                        % N·s/kg
s.weq = s.w + s.Fj*s.V0/e.np/1000;                              % veio + jato
s.c   = (1-s.zar)*s.f/s.weq*3.6e6;                              % g/kWh
s.eta = (s.w + s.Fj*s.V0/1000)/((1-s.zar)*s.f*e.PCI*1000);      % eficiência térmica

% Controlo: o balanço global de energia tem de fechar a zero
s.fecho = (cpa*(s.T2-e.Tref) + (1-s.zar)*s.f*e.nb*e.PCI*1e6 ...
           - (1-s.zar)*(1+s.f)*e.cpg*(s.T5-e.Tref) - s.zar*cpa*(s.T3-e.Tref))/1000 - (s.wt - s.wc);
s.cpa = cpa;
end
