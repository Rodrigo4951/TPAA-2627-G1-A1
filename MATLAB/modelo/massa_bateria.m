function kg = massa_bateria(E_kWh, P_kW, e, C)
%MASSA_BATERIA  Maior entre a massa pedida pela energia e a pedida pela potência.
%   e energia específica (Wh/kg); C descarga máxima (1/h)
kg = max(E_kWh*1000./e, P_kW*1000./(C*e));
end
