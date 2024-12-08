function [NBModel, yPredictions, accuracy, precision, recall, f1Score] = naiveBayesClassifier(Xtrain, Ytrain, Xtest, Ytest)
    % Naive Bayes Classifier utilizando a função integrada do MATLAB.
    %
    % Parâmetros:
    %   - Xtrain: Conjunto de treino (features)
    %   - Ytrain: Conjunto de treino (rótulos)
    %   - Xtest: Conjunto de teste (features)
    %   - Ytest: Conjunto de teste (rótulos)
    %
    % Retornos:
    %   - NBModel: Modelo treinado
    %   - yPredictions: Previsões para o conjunto de teste
    %   - accuracy: Acurácia do modelo
    %   - precision: Precisão
    %   - recall: Recall
    %   - f1Score: F1-Score

    % Treinamento do modelo
    NBModel = fitcnb(Xtrain, Ytrain);

    % Fazer previsões
    yPredictions = predict(NBModel, Xtest);

    % Avaliação
    accuracy = sum(yPredictions == Ytest) / length(Ytest);

    % Calcular métricas adicionais
    TP = sum((yPredictions == 1) & (Ytest == 1)); % Verdadeiros Positivos
    FP = sum((yPredictions == 1) & (Ytest == 0)); % Falsos Positivos
    FN = sum((yPredictions == 0) & (Ytest == 1)); % Falsos Negativos

    if TP + FP == 0
        precision = 0;  % Evitar divisão por zero
    else
        precision = TP / (TP + FP);
    end

    if TP + FN == 0
        recall = 0;  % Evitar divisão por zero
    else
        recall = TP / (TP + FN);
    end

    if precision + recall == 0
        f1Score = 0;  % Evitar divisão por zero
    else
        f1Score = 2 * (precision * recall) / (precision + recall);
    end
end
