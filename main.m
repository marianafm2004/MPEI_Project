% Carregar os dados
data = readtable("fraudData.csv", 'VariableNamingRule', 'preserve');

% Pré-processamento
categoricalColumns = {'category', 'gender', 'state', 'job', 'merchant', 'street', ...
                      'city', 'zip', 'trans_num', 'first', 'last'};
for col = categoricalColumns
    if ismember(col{1}, data.Properties.VariableNames)
        if iscell(data.(col{1}))
            data.(col{1}) = categorical(data.(col{1})); % Converter células para categórico
        end
        data.(col{1}) = grp2idx(data.(col{1})); % Transformar categórico em numérico
    end
end

continuousColumns = {'amt', 'lat', 'long', 'city_pop', 'merch_lat', 'merch_long'};
for col = continuousColumns
    if ismember(col{1}, data.Properties.VariableNames)
        if isnumeric(data.(col{1}))
            data.(col{1}) = normalize(data.(col{1}));
        end
    end
end

% Extração da hora da transação
if ismember('trans_date_trans_time', data.Properties.VariableNames)
    data.trans_hour = hour(datetime(data.trans_date_trans_time, 'InputFormat', 'yyyy-MM-dd HH:mm:ss'));
    data.trans_date_trans_time = [];
end

% Filtrar colunas válidas
numericColumns = varfun(@isnumeric, data, 'OutputFormat', 'uniform');
categoricalColumns = varfun(@iscategorical, data, 'OutputFormat', 'uniform');
validColumns = numericColumns | categoricalColumns;

X = table2array(data(:, validColumns));
Y = data.is_fraud;

% Divisão treino/teste
cv = cvpartition(height(data), 'HoldOut', 0.3);
Xtrain = X(training(cv), :);
Ytrain = Y(training(cv), :);
Xtest = X(test(cv), :);
Ytest = Y(test(cv), :);

% Remover colunas com variância zero para cada classe
colsToRemove = false(1, size(Xtrain, 2));
for i = 1:size(Xtrain, 2)
    class0Var = var(Xtrain(Ytrain == 0, i));
    class1Var = var(Xtrain(Ytrain == 1, i));
    if class0Var == 0 || class1Var == 0
        colsToRemove(i) = true;
    end
end

Xtrain(:, colsToRemove) = [];
Xtest(:, colsToRemove) = [];

% Treinar o modelo Naïve Bayes com distribuições discretas
try
    NBModel = fitcnb(Xtrain, Ytrain, 'DistributionNames', 'kernel', 'Prior', 'empirical');
catch ME
    error("Erro ao treinar o modelo Naïve Bayes: %s", ME.message);
end

% Fazer previsões
yPredictions = predict(NBModel, Xtest);

% Avaliar Acurácia
accuracy = sum(yPredictions == Ytest) / length(Ytest);

% Calcular Verdadeiros Positivos, Falsos Positivos, Falsos Negativos e Verdadeiros Negativos
TP = sum((yPredictions == 1) & (Ytest == 1)); % Fraude prevista corretamente
FP = sum((yPredictions == 1) & (Ytest == 0)); % Previsão de fraude, mas não era
FN = sum((yPredictions == 0) & (Ytest == 1)); % Era fraude, mas não foi previsto
TN = sum((yPredictions == 0) & (Ytest == 0)); % Não fraude prevista corretamente

% Calcular Precisão
if TP + FP > 0
    precision = TP / (TP + FP);
else
    precision = 0;
end

% Calcular Recall
if TP + FN > 0
    recall = TP / (TP + FN);
else
    recall = 0;
end

% Calcular F1-Score
if precision + recall > 0
    f1Score = 2 * (precision * recall) / (precision + recall);
else
    f1Score = 0;
end

% Exibir Resultados
fprintf("Acurácia: %.4f\n", accuracy);
fprintf("Precisão: %.4f\n", precision);
fprintf("Recall: %.4f\n", recall);
fprintf("F1-Score: %.4f\n", f1Score);

% Exibir Matriz de Confusão
figure;
confusionchart(Ytest, yPredictions, 'RowSummary', 'row-normalized', 'ColumnSummary', 'column-normalized');
title('Matriz de Confusão');

% Gráfico de Fraude vs. Não Fraude
figure;
counts = [sum(Ytest == 0), sum(Ytest == 1)]; % Contagem de não fraudes e fraudes
bar(categorical({'Não Fraude', 'Fraude'}), counts);
title('Distribuição de Transações no Conjunto de Teste');
ylabel('Número de Transações');
xlabel('Classe');
