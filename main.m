%Lê a informação do ficheiro csv e guarda os nomes das colunas
%Por causa do VariableNamingRule
data = readtable("fraudData.csv", 'VariableNamingRule', 'preserve');

%Conversão dos valores de cada coluna categórica para valores numéricos através do grp2idx
%Caso a informação da coluna seja um array de células,
%Tranforma-se os valores em categóricos e só depois em numéricos
categoricalColumns = {'category', 'gender', 'state', 'job', 'merchant', 'street', ...
                      'city', 'zip', 'trans_num', 'first', 'last'};
for col = categoricalColumns
    if ismember(col{1}, data.Properties.VariableNames)
        if iscell(data.(col{1}))
            data.(col{1}) = categorical(data.(col{1}));         %Converte as células para categórico
        end
        data.(col{1}) = grp2idx(data.(col{1}));                 %Transforma valores categóricos em numéricos
    end
end

%Quando as colunas são contínuas, precisam de ser normalizadas para que
%Seja mais fácil de trabalhar com os valores
continuousColumns = {'amt', 'lat', 'long', 'city_pop', 'merch_lat', 'merch_long'};
for col = continuousColumns
    if ismember(col{1}, data.Properties.VariableNames)
        if isnumeric(data.(col{1}))
            data.(col{1}) = normalize(data.(col{1}));
        end
    end
end

%Retira-se a hora da transação da coluna que contém as informações sobre a data e a hora
if ismember('trans_date_trans_time', data.Properties.VariableNames)
    data.trans_hour = hour(datetime(data.trans_date_trans_time, 'InputFormat', 'yyyy-MM-dd HH:mm:ss'));
    data.trans_date_trans_time = [];
end

%Seleciona as colunas numéricas e categóricas para poder utilizar o
%Classificador de Naive Bayes apenas nessas colunas
numericColumns = varfun(@isnumeric, data, 'OutputFormat', 'uniform');
categoricalColumns = varfun(@iscategorical, data, 'OutputFormat', 'uniform');
validColumns = numericColumns | categoricalColumns;

%A matriz X é composta por todas as linhas das colunas válidas (categóricas ou numéricas)
%A matriz Y é onde se encontram os valores para verificar se as transações são fraudes ou não
X = table2array(data(:, validColumns));
Y = data.is_fraud;

%Divide a informação do ficheiro para a matriz de treino (70%) e a de teste (30%)
cv = cvpartition(height(data), 'HoldOut', 0.3);
Xtrain = X(training(cv), :);
Ytrain = Y(training(cv), :);
Xtest = X(test(cv), :);
Ytest = Y(test(cv), :);

%Remover colunas onde todas as linhas de uma coluna tenham resultados idênticos,
%Ou seja, a variância é 0 porque as variáveis não variam
colsToRemove = false(1, size(Xtrain, 2));
for i = 1:size(Xtrain, 2)
    class0Var = var(Xtrain(Ytrain == 0, i));
    class1Var = var(Xtrain(Ytrain == 1, i));
    if class0Var == 0 || class1Var == 0
        colsToRemove(i) = true;
    end
end

%As matrizes de teste e de treino passam a não contar com essas colunas
Xtrain(:, colsToRemove) = [];
Xtest(:, colsToRemove) = [];

%Tenta executar o classificador de Naive Bayes com a matriz de treino
try
    NBModel = fitcnb(Xtrain, Ytrain, 'DistributionNames', 'kernel', 'Prior', 'empirical');
catch ME
    error("Erro ao treinar o modelo Naïve Bayes: %s", ME.message);
end

%Com base nas informações que teve com a matriz de treino, tenta prever
%Se as transações da matriz de teste são fraude ou não
yPredictions = predict(NBModel, Xtest);

%Probabilidade de ter acertado nas previsões, ou seja, os valores têm de ser
%Iguais à matriz Ytest
accuracy = sum(yPredictions == Ytest) / length(Ytest);

%Cálculo de verdadeiros positivos, falsos positivos,
%Falsos negativos e verdadeiros negativos
TP = sum((yPredictions == 1) & (Ytest == 1));           %Fraude prevista corretamente
FP = sum((yPredictions == 1) & (Ytest == 0));           %Previsão de fraude, mas não era
FN = sum((yPredictions == 0) & (Ytest == 1));           %Era fraude, mas não foi previsto
TN = sum((yPredictions == 0) & (Ytest == 0));           %Não fraude prevista corretamente

%Cálculo da precisão (Se as fraudes foram previstas corretamente)
if TP + FP > 0
    precision = TP / (TP + FP);
else
    precision = 0;
end

%Cálculo do recall (Número de items selecionados que eram fraudes)
if TP + FN > 0
    recall = TP / (TP + FN);
else
    recall = 0;
end

%Cálculo do F1-Score (Média da precisão com o recall)
if precision + recall > 0
    f1Score = 2 * (precision * recall) / (precision + recall);
else
    f1Score = 0;
end

%Exibição dos resultados
fprintf("Acurácia: %.4f\n", accuracy);
fprintf("Precisão: %.4f\n", precision);
fprintf("Recall: %.4f\n", recall);
fprintf("F1-Score: %.4f\n", f1Score);

%Criação da matriz de confusão que tem as informações sobre os 
%verdadeiros negativos, falsos positivos, falsos negativos e verdadeiros positivos
figure;
confusionchart(Ytest, yPredictions, 'RowSummary', 'row-normalized', 'ColumnSummary', 'column-normalized');
title('Matriz de Confusão');

%Gráfico que demonstra a probabilidade das transações serem fraudes ou não na matriz de teste 
figure;
counts = [sum(Ytest == 0), sum(Ytest == 1)];            %Contagem de não fraudes e fraudes
bar(categorical({'Não Fraude', 'Fraude'}), counts);
title('Distribuição de Transações no Conjunto de Teste');
ylabel('Número de Transações');
xlabel('Classe');