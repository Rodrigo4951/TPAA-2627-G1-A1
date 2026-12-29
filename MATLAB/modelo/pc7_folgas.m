function P = pc7_folgas(d, R)
%PC7_FOLGAS  Folga de massa com e sem a margem de projeto (folha PC7, secção 12).
%   Com margem: limite usado em todo o projeto (MTOM − massa fixa − carga útil − 3 % do MTOM; Anexo A1, secção 8).
%   Sem margem: até ao MTOM. Diferença entre os dois limites: a margem de projeto.
U = R.U;  K = R.K;  A = R.A;
eq = A.total(1) - A.comb(1);                                    % kg, turbinas e instalação da SAF
pesado = K.m_lim(3) - eq*K.f_m(3) - A.comb(1)*K.f_c(3)*K.kappa(3);     % adverso com o motor mais pesado da classe
P.nomes = ["SAF: central" "SAF: adverso" "SAF: adverso, motor mais pesado" "LH₂: central" "LH₂: adverso" "LH₂: adverso, 2040" "Híbrida: central" "Híbrida: adverso" "Elétrica: central"]';
P.com   = [U.folga(1,2); U.folga(1,3); pesado; U.folga(2,2); U.folga(2,3); R.G.lh2(2,3); U.folga(3,2); U.folga(3,3); R.M.m_proj - A.total(4)];      % kg
P.margem = R.M.m_margem;                                        % kg
P.sem   = P.com + P.margem;                                     % kg
P.rel   = P.sem/d.m.MTOM;                                       % fração do MTOM
P.real  = R.I.real(6:7,2);                                      % Beechcraft 1900D: kg e fração do MTOM
% Secção 13: valores de referência da prática, em kg: margem do Anexo, 15 % da massa vazia (Raymer [16]), 19 % da massa vazia ([81], tabela 1) e Beechcraft 1900D
P.pratica = [R.M.m_margem; 0.15*(d.m.aeronave + eq); 0.19*(d.m.aeronave + eq); P.real(1)];
P.outros = [R.T.Tm_adv(3) d.t.T_lim d.t.T_cmsx; R.V.exigida(4) R.M.P_inst/1000 NaN; U.volume(1,3) d.m.V_lim NaN];    % valor, limite de projeto, limite físico
end
