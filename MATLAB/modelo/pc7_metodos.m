function N = pc7_metodos(W)
%PC7_METODOS  A escolha depende da forma de pontuar? (folha PC7, secção 11)
%   Mesmos valores e mesmos pesos, com a normalização mínimo-máximo como verificação. Vetores na ordem [SAF, LH₂, híbrida].
w = W.pesos(1,:)';
X = [W.m_desc; W.E_in; W.TRL; W.FE];                            % massa, energia, TRL, CO₂ por MJ
s = [-1; -1; 1; -1];                                            % só no TRL é que mais é melhor
N.nomes = ["Razão face ao melhor valor (adotado)" "Mínimo-máximo, finalistas" "Mínimo-máximo, com a híbrida"];
N.pont = nan(3,3);
N.pont(1,:) = W.pont(1,:);

% Mínimo-máximo: o melhor vale 1 e o pior 0, por pequena que seja a diferença (Hwang e Yoon [97], eqs. 2.5 e 2.6; aula S11, diapositivo 25)
mm = @(Y) w'*((s.*Y - min(s.*Y,[],2))./(max(Y,[],2) - min(Y,[],2)));
N.pont(2,1:2) = mm(X(:,1:2));
N.pont(3,:)   = mm(X);

[~, i] = max(N.pont, [], 2);  N.melhor = W.nomes(i)';
end
