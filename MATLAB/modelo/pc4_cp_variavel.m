function X = pc4_cp_variavel(d, M, C, S)
%PC4_CP_VARIAVEL  O mesmo ciclo com a composição real dos gases. E com H₂ em vez de SAF?
%   Não entra na massa (que usa o consumo real do PT6A-67D): serve para avaliar o uso da tabela do ar.
t = d.t;  c = d.c;
zB  = @(T3) t.zeta;                                             % ar de arrefecimento: decisão de projeto
cr  = entradas_ciclo(d, M, "cruzeiro");  to = entradas_ciclo(d, M, "descolagem");

X.cr = ciclo_cp_variavel(cr, "SAF", zB);
X.to = ciclo_cp_variavel(to, "SAF", zB);

% As três análises: linhas fria, Tabela A-17, gases reais · colunas c cruzeiro, c descolagem, w descolagem
X.nomes  = ["Fria" "Tabela A-17" "Gases reais"];
X.tabela = [S.X(S.nome=="Análise fria",22) S.fq(1,13) S.fq(1,12)
            C.cr.c C.to.c C.to.w
            X.cr.c X.to.c X.to.w];
X.erro_quente = X.tabela(2,:)./X.tabela(3,:) - 1;               % erro de usar as propriedades do ar

% Modelo com os dados do CT7-5
pw = to;  pw.OPR = c.OPR_ref;  pw.TIT = c.TIT_ref;
X.pw = ciclo_cp_variavel(pw, "SAF", zB);
X.d_pw   = X.pw.c/c.c_real - 1;
X.d_real = X.to.c/c.c_real - 1;

% Queimar H₂: mesma TIT, OPR e eficiências. Compara-se a energia gasta por kWh no veio
cr.PCI = d.a.PCI_H2;  to.PCI = d.a.PCI_H2;
X.H2cr = ciclo_cp_variavel(cr, "H2", zB);
X.H2to = ciclo_cp_variavel(to, "H2", zB);
X.dE_H2 = [X.H2cr.c X.H2to.c]*d.a.PCI_H2./([X.cr.c X.to.c]*c.PCI) - 1;   % cruzeiro, descolagem
X.dw_H2 = X.H2to.w/X.to.w - 1;
%  O valor usado no projeto é d.a.f_H2: o de cruzeiro, arredondado. Está nos dados porque
%  corresponde ao caso nominal; se mudar muito o ciclo, comparar com 1 + X.dE_H2(1)
end

