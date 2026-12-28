function J = pc7_multi(d, R)
%PC7_MULTI  A decisão aguenta tudo a variar ao mesmo tempo? (folha PC6, secção 18)
%   128 combinações de massa (fatorial da PC6) × 4 casos do CO₂e × 2 níveis de TRL do LH₂.
%   Compara só as finalistas. A massa à descolagem é o MTOM menos a folga.
w = d.w;  F = R.U.fat;  MTOM = d.m.MTOM;  E = R.I.E_in;
mS = MTOM - F.saf;  mL = MTOM - F.lh2;
massa = w.massa*min(mS, mL).*(1./mS - 1./mL);                   % diferença de pontos na massa
FE  = [w.fe_saf w.fe_lh2; w.fe_saf_p w.fe_lh2_p; w.fe_saf w.fe_lh2_p; w.fe_saf_p w.fe_lh2];
TRL = w.TRL_lh2 + [0 1];
for j = 1:8
    q = mod(j-1,4) + 1;  T = TRL(1 + (j > 4));  c = FE(q,:);
    J.fixa(j) = w.energia*min(E)*(1/E(1) - 1/E(2)) + w.trl*(w.TRL_saf - T)/max(w.TRL_saf, T) + w.co2*min(c)*(1/c(1) - 1/c(2));
end
J.dif   = massa + J.fixa;                                       % pontos SAF − LH₂, 128 × 8
adm     = F.lh2 >= 0 & F.V <= d.m.V_lim;                        % o LH₂ só ganha se for admissível
J.ganha = sum(F.saf >= 0 & (J.dif > 0 | ~adm));                 % a SAF só ganha se também cumprir
J.menor = min(J.dif);
J.FE = FE;  J.TRL = TRL;
end
