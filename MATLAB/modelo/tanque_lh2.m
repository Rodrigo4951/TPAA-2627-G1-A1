function T = tanque_lh2(m_H2, a, isol, rho)
%TANQUE_LH2  Geometria do tanque de LH₂: cilindro com duas meias esferas (PC2, secção 8).
%   T = tanque_lh2(m_H2, d.a) usa o isolamento e a densidade nominais.
if nargin < 3 || isempty(isol), isol = a.isol; end
if nargin < 4, rho = a.rho_H2; end
T.V_liq = m_H2/rho;                                     % m³
T.V_int = T.V_liq/a.ench;                               % m³
T.D     = (T.V_int/(pi*(a.LD/4 + 1/6))).^(1/3);         % m, diâmetro interno
T.Lc    = a.LD*T.D;                                     % m, parte cilíndrica
T.De    = T.D + 2*(a.e_int + isol + a.e_ext)/1000;      % m, diâmetro externo
T.V_ext = pi*T.De.^2/4.*T.Lc + pi*T.De.^3/6;            % m³
end
