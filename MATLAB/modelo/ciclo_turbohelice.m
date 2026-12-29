function s = ciclo_turbohelice(e)
%CICLO_TURBOHELICE  Ciclo de um turbo-hélice de um só veio, por 1 kg de ar à saída do compressor (folha PC4).
%   Método de El-Sayed, secção 6.4.3.1 (eqs. 5.56 e 6.92 a 6.110), com o ar de arrefecimento da PC3.
%   Entradas (estrutura e): T0 p0 M | OPR TIT | npc npt dp nb nm ncx nd nn np | PCI (MJ/kg) | ga R (ar)
%                           zeta (ar/gás) ou b (ar de arrefecimento/ar do compressor)
%   Os cp saem da Tabela A-17 com as temperaturas do próprio ciclo, por iteração; γ = cp/(cp − R).
%   Análise fria (só para comparação): e.cp impõe o mesmo cp em todo o motor.
%   Símbolos do livro e nomes no código:
%     ηd nd | ηpc npc | ηc nc | ηb nb | ηpt npt | ηt nt | ηn nn | ηmt nm | ηgb ncx (ηg no livro) | ηpr np
%     T_a T0 | P_a p0 | M_a M | U V0 | T02 P02 T2 p2 | T03 P03 T3 p3 | T04 TIT | P04 p4 | T05 T5 | Ue V9
%     πc OPR | ΔP dp | Q_R PCI | C_pc cpc | C_pcc cpcc | C_pt cph | γh gh | Δhc wc | (1+f−b)·Δht wt
%     ηgb·W_shaft w | T_n/ṁa Fj | ESHP/ṁa weq | ESFC c.  Um só veio: ηmc = 1 (o atrito está em ηmt).
R = e.R;  gama = @(cp) cp/(cp - R);
if isfield(e,'cp'), cp = @(Ta, Tb) e.cp;  cp4 = e.cp;
else, cp = @(Ta, Tb) (entalpia_ar(Tb) - entalpia_ar(Ta))/(Tb - Ta);  cp4 = entalpia_ar(e.TIT)/e.TIT; end
s.V0 = e.M*sqrt(e.ga*R*e.T0);

% 0 -> 3  admissão e compressor: cp médio entre T02 e T03, em quatro passagens
g = e.ga;  s.T3 = 800;
for i = 1:4
    s.itc(i,1:2) = [s.T3, e.T0*(1 + (g-1)/2*e.M^2)];  s.T2 = s.itc(i,2);
    s.cpc = cp(s.T2, s.T3);  g = gama(s.cpc);
    s.T3  = e.T0*(1 + (g-1)/2*e.M^2)*e.OPR^((g-1)/(g*e.npc));   % igual à eq. 6.95, com η_c isentrópica
    s.itc(i,3:5) = [s.cpc g s.T3];                              % passagens, para o quadro da folha
end
s.gc = g;
s.T2 = e.T0*(1 + (g-1)/2*e.M^2);                                % eq. 6.93
s.p2 = e.p0*(1 + e.nd*(g-1)/2*e.M^2)^(g/(g-1));                 % eq. 6.92
if isfield(e,'pid'), s.p2 = e.p0*(s.T2/e.T0)^(g/(g-1))*e.pid; end   % só nas hipóteses alternativas
s.nc = (e.OPR^((g-1)/g) - 1)/(e.OPR^((g-1)/(g*e.npc)) - 1);     % eficiência isentrópica: El-Sayed, secção 13.8; Dixon e Hall [71], eq. 1.53
s.p3 = e.OPR*s.p2;                                              % eq. 6.94
s.wc = s.cpc*(s.T3 - s.T2)/1000;                                % kJ/kg de ar

% 3 -> 4  combustor: eq. 6.96 com o fator (1 − b) da eq. 5.56, porque o ar que arrefece a pá não passa pela câmara
s.p4   = (1 - e.dp/100)*s.p3;
s.cpcc = cp4;                                                   % h(TIT)/TIT
fc     = (s.cpcc*e.TIT - s.cpc*s.T3)/(e.nb*e.PCI*1e6 - s.cpcc*e.TIT);   % combustível / ar que passa pela câmara

% Ar de arrefecimento: da fração do gás, ζ (PC3), para a fração do ar do compressor, b. Resolvido em conjunto com f, sem iteração
if isfield(e,'b') && ~isempty(e.b)
    s.b    = e.b;     s.zeta = s.b/((1 - s.b)*(1 + fc));
else
    s.zeta = e.zeta;  s.b    = s.zeta*(1 + fc)/(1 + s.zeta*(1 + fc));
end
s.f   = (1 - s.b)*fc;                                           % combustível / ar do compressor
s.gas = 1 + s.f - s.b;                                          % gás na turbina / ar do compressor

% 4 -> 9  turbina e tubeira: repartição ótima da expansão (α), com cp médio entre TIT e T5, em três passagens
s.T5 = 800;
for i = 1:3
    s.itt(i,1) = s.T5;
    s.cph = cp(s.T5, e.TIT);  s.gh = gama(s.cph);  x = (e.p0/s.p4)^((s.gh-1)/s.gh);
    s.dh  = s.cph*e.TIT*(1 - x)/1000;                           % kJ/kg de gás, queda ideal até p0 (eq. 6.97)
    s.nt  = (1 - x^e.npt)/(1 - x);                              % eficiência isentrópica da turbina: Dixon e Hall [71], eq. 1.55
    k     = e.np*e.ncx*e.nm*s.nt;
    s.alfa = 1 - s.V0^2/(2000*s.dh)*e.nn/k^2;                   % eq. 6.101
    s.dht = s.nt*s.alfa*s.dh;                                   % kJ/kg de gás
    s.T5  = e.TIT - 1000*s.dht/s.cph;
    s.itt(i,2:7) = [s.cph s.gh s.dh s.nt s.alfa s.T5];
end
s.T5a = s.itt(1,7);  s.T5b = s.itt(2,7);                                  % estimativas anteriores, para mostrar a convergência
s.V9 = s.V0*e.nn/k;                                             % eq. 6.102

% Trabalho e desempenho (o ar de arrefecimento não produz trabalho)
s.wt  = s.gas*s.dht;                                  % kJ/kg de ar
s.w   = (e.nm*s.wt - s.wc)*e.ncx;                               % no veio da hélice, depois da transmissão
s.Fj  = s.gas*s.V9 - s.V0;                            % N·s/kg
s.weq = s.w + s.Fj*s.V0/e.np/1000;                              % veio + jato (eq. 6.110)
s.c   = s.f/s.weq*3.6e6;                                        % g/kWh
s.eta = s.w/(s.f*e.PCI*1000);                                   % eficiência térmica, com a potência no veio (eq. 2.17)

% Controlo: a velocidade de escape que sai da energia deixada à tubeira tem de ser a ótima
s.fecho = sqrt(2000*(1 - s.alfa)*e.nn*s.dh) - s.V9;             % m/s
end
