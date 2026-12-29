function B = pc3_varrimento(d, M)
%PC3_VARRIMENTO  Que TIT, OPR e arrefecimento gastam menos? (folhas PC3_varrimento e PC3, secção 6)
%   Para cada TIT e OPR procura o ar mínimo que mantém o metal em T_lim no caso adverso
%   e só depois compara consumos. A eficiência do compressor segue o tamanho das pás.
%   Soluções: A sem arrefecimento · B.i furos retos · B.ii furos retos e TBC.
persistent chave guardado                                       % evita repetir: só depende de d.t, d.c e de parte da missão
k = {d.t, d.c, d.m.gama, d.m.R, d.m.np, d.m.mach, M.T, M.p, M.P_inst};
if isequal(k, chave), B = guardado; return, end
t = d.t;  c = d.c;
adv = struct('hg',t.erro_h, 'hc',t.erro_h, 'perfil',t.perfil);
B.TIT = c.TIT + (-100:50:200);   B.OPR = [15 20 25 30 35];
[O, T] = meshgrid(B.OPR, B.TIT);   O = O'; T = T';   T = T(:);  O = O(:);   % por linhas da tabela
sem = t;  sem.t_tbc = 0;
B.Bii = procura(T, O, t);
B.Bi  = procura(T, O, sem);

%% A: sem ar, o metal fica à temperatura do gás; a TIT desce até caber em T_lim
n = numel(B.OPR);  z = zeros(n,1);  O = B.OPR';  npc = 0.83*ones(n,1);  tb = [];
for passagem = 1:4
    Tc = arrayfun(@(i) T3_descolagem(O(i), npc(i)), (1:n)');
    T  = (t.T_lim/t.f_rel + t.perfil*Tc)/(1 + t.perfil);
    [x, novo] = descolagem(T, O, npc, z);
    b  = pa_furos(T, x(:,1), x(:,6), x(:,7), z, t);
    tb = [tb; T O npc z x b.escala b.altura novo]; %#ok<AGROW>
    npc = novo;
end
B.A = consumo(T, O, npc, z);  B.A.passagens = tb;  B.A.altura = b.altura;
B.A.ar = x(:,6)./(1+x(:,2)-x(:,3));

%% Melhor ponto de cada solução, dentro da grelha
B.nomes = ["A: sem arrefecimento" "B.i: furos retos" "B.ii: furos retos e TBC"];
B.melhor = [topo(B.A); topo(B.Bi); topo(B.Bii)];                % [TIT OPR ar consumo altura caudal]
B.base = 11:15;  B.base20 = 12;                                 % linhas com a TIT do projeto; e com OPR 20
B.anexo = 22;                                                   % TIT + 100 K e OPR 20: a TIT mínima do Anexo
chave = k;  guardado = B;

    function s = procura(T, O, tt)
        npc = 0.83*ones(size(T));  z = 0.04*ones(size(T));  tb = [];
        for p = 1:4
            [x, novo] = descolagem(T, O, npc, z);
            b  = pa_furos(T, x(:,1), x(:,6), x(:,7), z, tt, adv);
            tb = [tb; T O npc z x b.escala b.altura b.h_g b.h_c b.T_rel b.z_novo novo]; %#ok<AGROW>
            npc = novo;  x4 = z;  z = b.z_novo;
        end
        s = consumo(T, O, npc, z);  s.passagens = tb;  s.altura = b.altura;
        u = z <= 0.10;                                          % zona útil: até 10 % de ar
        s.conv = max(abs(x4(u)./z(u) - 1));                     % última correção do ar
        s.ar = x(:,6)./(1+x(:,2)-x(:,3));                % kg/s por motor
    end
    function [x, novo] = descolagem(T, O, npc, z)
        x = zeros(numel(T),7);  novo = npc;
        for i = 1:numel(T)
            e = entradas_ciclo(d, M, "descolagem");  e.TIT = T(i);  e.OPR = O(i);  e.npc = npc(i);  e.zeta = z(i);
            s = ciclo_turbohelice(e);  s.w = max(50, s.w);                 % cantos sem motor possível
            ar = M.P_inst/(s.w*1000)/2;
            x(i,:) = [s.T3 s.f s.b s.T5 s.w ar*s.gas s.p4];
            [~, novo(i)] = eficiencia_tamanho(ar, s.p3/(d.m.R*s.T3), c);
        end
    end
    function s = consumo(T, O, npc, z)
        s.TIT = T;  s.OPR = O;  s.npc = npc;  s.zeta = z;  s.c = zeros(size(T));  s.x = zeros(numel(T),13);
        for i = 1:numel(T)
            e = entradas_ciclo(d, M, "cruzeiro");  e.TIT = T(i);  e.OPR = O(i);  e.npc = npc(i);  e.zeta = z(i);
            q = ciclo_turbohelice(e);  q.weq = q.weq - q.w + max(50, q.w);  q.w = max(50, q.w);
            q.c = q.f/q.weq*3.6e6;  s.c(i) = q.c;
            s.x(i,:) = [q.T3 q.f q.b q.p4 q.V9 q.T5a q.T5b q.T5 q.wt q.wc q.w q.weq q.c];
        end
    end
    function y = T3_descolagem(OPR, npc)                        % não depende da TIT
        e = entradas_ciclo(d, M, "descolagem");  e.OPR = OPR;  e.npc = npc;  y = ciclo_turbohelice(e).T3;
    end
    function l = topo(s)
        [~, i] = min(s.c);  l = [s.TIT(i) s.OPR(i) s.zeta(i) s.c(i) s.altura(i) s.ar(i)];
    end
end
