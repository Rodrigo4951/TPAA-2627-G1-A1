function S = pc4_tendencias(d, M, C, B)
%PC4_TENDENCIAS  Repete o ciclo mudando um dado de cada vez (folha PC4_sens).
%   S.ciclo é uma tabela: uma linha por caso.
c = d.c;  t = d.t;  m = d.m;

%% Eficiência do compressor ligada ao tamanho: descolagem, duas passagens
OPRs = [15 20 25 30 35];
z_min = B.Bii.zeta(B.base);               % ar mínimo do varrimento da PC3, com a TIT base
npc  = c.npc_ini*ones(1,5);  S.tam = [];
for passagem = 1:2
    for j = 1:5
        e = entradas_ciclo(d, M, "descolagem");  e.OPR = OPRs(j);  e.npc = npc(j);
        e.zeta = z_min(j);  s = ciclo_turbohelice(e);
        rho3 = s.p3/(m.R*s.T3);
        [h, novo] = eficiencia_tamanho(M.P_inst/(s.w*1000)/2, rho3, c);
        S.tam(end+1,:) = [OPRs(j) npc(j) s.T3 s.zeta s.f s.zar s.T5 s.w rho3 h novo]; %#ok<AGROW>
        npc(j) = novo;
    end
end

%% Casos em cruzeiro: nome, campos alterados
andar = @(SOT, a) (0.056*0.5*(SOT + C.to.T3) - a)/100;          % Grieb (2004), andar completo, limite inferior
casos = {
 'Base'                        {}
 'TIT −100 K'                  {'TIT',c.TIT-100}
 'TIT +100 K'                  {'TIT',c.TIT+100}
 'OPR 25'                      {'OPR',25}
 'OPR 45'                      {'OPR',45}
 'ηpc 0,82'                    {'npc',0.82}
 'ηpc 0,92'                    {'npc',0.92}
 'ηpt 0,87'                    {'npt',0.87}
 'ηpt 0,94'                    {'npt',0.94}
 'Δp 2 %'                      {'dp',2}
 'Δp 6 %'                      {'dp',6}
 'PCI 41'                      {'PCI',41}
 'PCI 44'                      {'PCI',44}
 'ηpr 0,78'                    {'np',0.78}
 'ηpr 0,90'                    {'np',0.90}
 'ηn 0,96'                     {'nn',0.96}
 'ηn 0,995'                    {'nn',0.995}
 'ηm −1 %'                     {'nm',0.99*c.nm}
 'ηcomb −1 %'                  {'nb',0.99*c.nb}
 'Sem arrefecimento'           {'zeta',0}
 'Andar completo, gás frio'    {'zar',andar(t.SOT,55.3)}
 'Andar completo, gás quente'  {'zar',andar(c.TIT,55.3)}
 'Ar 3 %'                      {'zeta',0.03}
 'Ar 6 %'                      {'zeta',0.06}
 'OPR 15'                      {'OPR',15}
 'OPR 15 e ηpc 0,90'           {'OPR',15,'npc',0.90}
 'ηpc 0,90 e ηpt 0,92'         {'npc',0.90,'npt',0.92}
 'OPR 20'                      {'OPR',20}
 'ηpt −1 ponto'                {'npt',c.npt-0.01}
 'Só furos, sem TBC'           {'zeta',B.Bi.zeta(B.base20)}
 'OPR 30'                      {'OPR',30}
 'OPR 35'                      {'OPR',35}
 'OPR 15, ηpc do tamanho'      {'OPR',15,'npc',npc(1),'zeta',z_min(1)}
 'OPR 20, ηpc do tamanho'      {'OPR',20,'npc',npc(2),'zeta',z_min(2)}
 'OPR 25, ηpc do tamanho'      {'OPR',25,'npc',npc(3),'zeta',z_min(3)}
 'OPR 30, ηpc do tamanho'      {'OPR',30,'npc',npc(4),'zeta',z_min(4)}
 'OPR 35, ηpc do tamanho'      {'OPR',35,'npc',npc(5),'zeta',z_min(5)}
 'Ciclo ideal, parado, frio'   {'ideal',true}
 'TIT mínima do Anexo'         {'TIT',c.TIT+100,'OPR',20,'zeta',B.Bii.zeta(B.anexo)}
 'Análise fria'                {'fria',true}};
% Sensibilidade normalizada (PC6, secção 20): cada dado ±1 % e ±0,5 %
par = {'TIT','TIT',c.TIT; 'OPR','OPR',c.OPR; 'ηpc','npc',c.npc; 'ηpt','npt',c.npt; 'Δp','dp',c.dp; 'PCI','PCI',c.PCI; 'ζ','zeta',t.zeta};
passo = [0.01 -0.01 0.005 -0.005];  txt = {'+1 %' '−1 %' '+0,5 %' '−0,5 %'};
for i = 1:size(par,1)
    for j = 1:4, casos(end+1,:) = {[par{i,1} ' ' txt{j}], {par{i,2}, par{i,3}*(1+passo(j))}}; end %#ok<AGROW>
end
% Hipóteses alternativas (PC4, linha 211): admissão com perdas (eficiência e razão de pressão) e caixa redutora
x = (m.gama-1)/2*m.mach^2;
casos = [casos; {'Admissão 0,95' {'pid',((1+0.95*x)/(1+x))^(m.gama/(m.gama-1))}; 'Admissão πd 0,97' {'pid',0.97}; 'Caixa redutora 0,95' {'ncx',0.95}}];
n = size(casos,1);  X = NaN(n,23);  cpa = C.cr.cpa;
for i = 1:n
    X(i,:) = um_caso(casos{i,2});
end
S.nome = string(casos(:,1));
S.col  = ["TIT" "OPR" "npc" "npt" "dp" "PCI" "np" "T3" "f" "zeta" "zar" "p4" "V9" "T5a" "T5b" "T5" ...
          "wt" "wc" "w" "Fj" "weq" "c" "comb"];
S.X    = X;
% Combustível: proporcional ao consumo e a 1/η_p (a potência no veio é D·V/η_p)
S.X(:,23) = C.comb*(X(:,22)/X(1,22)).*(X(1,7)./X(:,7));
S.X(S.nome == "Ciclo ideal, parado, frio", 23) = NaN;

%% Análise fria e quente na descolagem: nosso motor, dados do CT7-5 e, no fim, dos TPE331 sem arrefecimento
cl = d.c.classe;
fq = [c.OPR c.TIT 0; c.OPR c.TIT 1; c.OPR_ref c.TIT_ref 0; c.OPR_ref c.TIT_ref 1; [cl{:,3}]' [cl{:,4}]' ones(size(cl,1),1)];
for i = 1:size(fq,1)
    e = entradas_ciclo(d, M, "descolagem");  e.OPR = fq(i,1);  e.TIT = fq(i,2);
    if i <= 4, e.zeta = t.zeta; end                       % o CT7-5 também tem pás arrefecidas; os TPE331 não
    if ~fq(i,3), e.cpg = cpa;  e.gg = m.gama;  e.Tref = 0; end
    s = ciclo_turbohelice(e);
    S.fq(i,:) = [e.OPR e.npc s.T3 e.npt e.TIT e.cpg e.gg s.zar s.f s.T5 s.wt s.w s.c];
end
S.eta_ideal  = [3600/(X(S.nome=="Ciclo ideal, parado, frio",22)*c.PCI), 1 - 1/c.OPR^((m.gama-1)/m.gama)];
S.d_ref  = S.fq(4,13)/c.c_real - 1;                             % modelo com os dados do CT7-5
S.classe = [S.fq(5:end,13) S.fq(5:end,13)./[cl{:,5}]' - 1];     % modelo com os dados dos TPE331

    function x = um_caso(alt)
        e = entradas_ciclo(d, M, "cruzeiro");  e.zeta = t.zeta;
        for q = 1:2:numel(alt)
            v = alt{q+1};
            switch alt{q}
                case 'fria',  e.cpg = cpa;  e.gg = m.gama;  e.Tref = 0;
                case 'ideal'
                    e = entradas_ciclo(d, M, "descolagem");
                    [e.npc,e.npt,e.nb,e.nm,e.ncx,e.nn,e.np] = deal(1);  e.dp = 0;
                    e.cpg = cpa;  e.gg = m.gama;  e.Tref = 0;  e.zeta = 0;
                otherwise,    e.(alt{q}) = v;
            end
        end
        s = ciclo_turbohelice(e);
        x = [e.TIT e.OPR e.npc e.npt e.dp e.PCI e.np s.T3 s.f s.zeta s.zar s.p4 s.V9 s.T5a s.T5b s.T5 ...
             s.wt s.wc s.w s.Fj s.weq s.c NaN];
    end
end
