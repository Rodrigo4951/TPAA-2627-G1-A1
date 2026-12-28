function [T, p, rho] = atmosfera(h, m)
%ATMOSFERA  Atmosfera padrão na troposfera (Anexo A1, secção 4).
%   h altitude (m) -> T (K), p (Pa), rho (kg/m³)
T   = 288.15 - 0.0065*h;
p   = 101325*(T/288.15).^(m.g/(m.R*0.0065));
rho = p./(m.R*T);
end
