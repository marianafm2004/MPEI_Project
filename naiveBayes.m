function yPredictions = naiveBayes(Xtrain, Ytrain, Xtest)
    % Xtrain: Dados de treino com as variáveis (categoria, preço, apelido, género, estado, profissão)
    % Ytrain: Rótulos de treino (0 ou 1, onde 1 é fraude e 0 é não fraude)
    % Xtest: Dados de teste com as mesmas variáveis

    % Calcular a probabilidade de cada classe (fraude ou não fraude)
    probFraude = sum(Ytrain == 1) / length(Ytrain);  % Probabilidade de ser fraude
    probNaoFraude = sum(Ytrain == 0) / length(Ytrain); % Probabilidade de não ser fraude
    
    % Número de exemplos de teste
    [nTest, nFeatures] = size(Xtest);
    yPredictions = zeros(nTest, 1);  % Inicializa o vetor de previsões
    
    % Para cada transação nova (em Xtest), fazemos a previsão
    for i = 1:nTest
        % Começamos com a probabilidade de ser fraude ou não fraude
        probFinalFraude = log(probFraude);  
        probFinalNaoFraude = log(probNaoFraude);
        
        % Para cada característica (como categoria, preço, apelido, etc.), verificamos se é fraude ou não
        for j = 1:nFeatures
            fprintf("A correr linha %d coluna %d\n", i, j);
            valor = Xtest(i, j);  % Valor da característica (por exemplo, a categoria ou o preço)
            
            % Atualiza a probabilidade para fraude e não fraude com base no valor da característica
            probFinalFraude = probFinalFraude + log( probValorCategoria(valor, Xtrain(Ytrain == 1, j)) );
            probFinalNaoFraude = probFinalNaoFraude + log( probValorCategoria(valor, Xtrain(Ytrain == 0, j)) );
        end
        
        % Se a probabilidade de fraude for maior, a previsão é fraude (1)
        if probFinalFraude > probFinalNaoFraude
            yPredictions(i) = 1;  % Fraude
        else
            yPredictions(i) = 0;  % Não fraude
        end
    end
end

% Função auxiliar para calcular a probabilidade de uma característica para cada classe
function prob = probValorCategoria(valor, categoriaData)
    % Aqui, vamos contar quantas vezes o valor aparece na classe
    prob = sum(categoriaData == valor) / length(categoriaData);  % Probabilidade de o valor aparecer
end
