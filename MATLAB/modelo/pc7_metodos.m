function N = pc7_metodos(W)
%PC7_METODOS  A escolha depende da forma de pontuar? (folha PC7, secção 11)
%   Mesmos valores e mesmos pesos, cinco formas de os juntar. Vetores na ordem [SAF, LH₂, híbrida].
w = W.pesos(1,:)';
X = [W.m_desc; W.E_in; W.TRL; W.FE];                            % massa, energia, TRL, CO₂ por MJ
s = [-1; -1; 1; -1];                                            % só no TRL é que mais é melhor
N.nomes = ["Razão face ao melhor valor (adotado)" "Produto ponderado" "TOPSIS" "Mínimo-máximo, finalistas" "Mínimo-máximo, com a híbrida"];
N.pont = nan(5,3);
N.pont(1,:) = W.pont(1,:);
N.pont(2,:) = prod(W.nota.^w, 1);

% TOPSIS: distância à melhor e à pior solução possível
v = w.*X./sqrt(sum(X.^2, 2)).*s;
dm = sqrt(sum((v - max(v,[],2)).^2, 1));  dp = sqrt(sum((v - min(v,[],2)).^2, 1));
N.pont(3,:) = dp./(dp + dm);

% Mínimo-máximo: o melhor vale 1 e o pior 0, por pequena que seja a diferença
mm = @(Y) w'*((s.*Y - min(s.*Y,[],2))./(max(Y,[],2) - min(Y,[],2)));
N.pont(4,1:2) = mm(X(:,1:2));
N.pont(5,:)   = mm(X);

[~, i] = max(N.pont, [], 2);  N.melhor = W.nomes(i)';
end
