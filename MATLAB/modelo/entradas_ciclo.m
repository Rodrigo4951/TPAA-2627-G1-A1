function e = entradas_ciclo(d, M, condicao)
%ENTRADAS_CICLO  Junta os dados que o ciclo precisa, em "cruzeiro" ou "descolagem".
c = d.c;  m = d.m;
e = struct('OPR',c.OPR,'TIT',c.TIT,'npc',c.npc,'npt',c.npt,'dp',c.dp,'nb',c.nb,'nm',c.nm, ...
           'ncx',c.ncx,'nn',c.nn,'np',m.np,'PCI',c.PCI,'ga',m.gama,'R',m.R, ...
           'cpg',c.cpg,'gg',c.gg,'Tref',c.Tref,'zeta',0,'zar',[]);
if condicao == "cruzeiro"
    e.T0 = M.T;  e.p0 = M.p;  e.M = m.mach;
else
    e.T0 = d.t.T_to;  e.p0 = 101325;  e.M = 0;                  % avião parado, nível do mar
end
end
