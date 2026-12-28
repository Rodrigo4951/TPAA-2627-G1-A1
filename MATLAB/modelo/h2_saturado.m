function [rho, hfg, tab] = h2_saturado(p)
%H2_SATURADO  Densidade do líquido (kg/m³) e calor de vaporização (kJ/kg) do para-H₂ saturado (PC2, secção 13).
%   Interpolação linear nos valores do NIST Chemistry WebBook; p em bar, absoluta.
%        p (bar)  T (K)    ρ líq.   h líq.   h vapor   ρ no Cantera (H₂ normal)
tab = [1.01325   20.2713  70.8281   0.0      446.065   70.80
       1.5       21.671   69.157   14.670    452.87    69.13
       2.0       22.802   67.693   27.563    456.96    67.67
       2.35      23.4785  66.7607  35.7697   458.726   66.73
       3.0       24.566   65.162   49.824    460.39    65.13];
rho = interp1(tab(:,1), tab(:,3), p, 'linear', 'extrap');
hfg = interp1(tab(:,1), tab(:,5) - tab(:,4), p, 'linear', 'extrap');
end
