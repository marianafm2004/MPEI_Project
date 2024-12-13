%% Processamento de Dados
% Lê a informação do ficheiro csv e guarda os nomes das colunas
% Por causa do VariableNamingRule
data = readtable("fraudData.csv", 'VariableNamingRule', 'preserve');

% Conversão dos valores de cada coluna categórica para valores numéricos
categoricalColumns = {'category', 'gender', 'state', 'job', 'merchant', 'street', ...
                      'city', 'zip', 'trans_num', 'first', 'last'};
for col = categoricalColumns
    if ismember(col{1}, data.Properties.VariableNames)
        if iscell(data.(col{1}))
            data.(col{1}) = categorical(data.(col{1}));         % Converte as células para categórico
        end
        data.(col{1}) = grp2idx(data.(col{1}));                 % Transforma valores categóricos em numéricos
    end
end

% Normalização de colunas contínuas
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

%% Validação das Colunas a utilizar
% Seleção de colunas numéricas e categóricas
numericColumns = varfun(@isnumeric, data, 'OutputFormat', 'uniform');
categoricalColumns = varfun(@iscategorical, data, 'OutputFormat', 'uniform');
validColumns = numericColumns | categoricalColumns;

%% Menu que permite a seleção das colunas a considerar no Naive Bayes
% Exibição das opções disponíveis
categories = data.Properties.VariableNames; % Lista de todas as colunas disponíveis
fprintf('Categorias disponíveis para o Naive Bayes:\n');
for i = 2:length(categories) - 2 %Quero que salte a primeira coluna à frente e as vá até à antepenúltima coluna
    fprintf('%d. %s\n', i-1, categories{i});
end
fprintf('%d. Todas as Opções\n', i);

% Solicitação ao usuário para selecionar categorias
fprintf('Selecione as categorias desejadas digitando os números separados por vírgulas.\n');
selectedIndices = input('Exemplo: [1, 3, 5]: ')+ 1;

% Garantir que as seleções são válidas
while any(selectedIndices < 1 | selectedIndices > length(categories))
    fprintf('Seleção inválida. Tente novamente.\n');
    selectedIndices = input('Exemplo: [1, 3, 5]: ');
end

if numel(selectedIndices) == 1 && selectedIndices(1) == i
    selectedCategories = categories(2:end-1);
else
    selectedCategories = validColumns;
end

% Filtrar os dados para incluir apenas as categorias selecionadas
X = table2array(data(:, selectedCategories));
Y = data.is_fraud;

%Gráfico para ver em que hora é mais provável de haver fraude
fraudByHour(data);

% Divisão dos dados em treino (70%) e teste (30%)
cv = cvpartition(height(data), 'HoldOut', 0.3);
Xtrain = X(training(cv), :);
Ytrain = Y(training(cv), :);
Xtest = X(test(cv), :);
Ytest = Y(test(cv), :);

% Remoção de colunas com variância zero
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

% Treino do modelo e avaliação
[NBModel, yPredictions, accuracy, precision, recall, f1Score] = naiveBayesClassifier(Xtrain, Ytrain, Xtest, Ytest);

% Exibição dos resultados
fprintf("Acurácia: %.4f\n", accuracy);
fprintf("Precisão: %.4f\n", precision);
fprintf("Recall: %.4f\n", recall);
fprintf("F1-Score: %.4f\n", f1Score);

% Matriz de confusão
figure;
confusionchart(Ytest, yPredictions, 'RowSummary', 'row-normalized', 'ColumnSummary', 'column-normalized');
title('Matriz de Confusão');

% Gráfico de distribuição de classes no conjunto de teste
figure;
counts = [sum(Ytest == 0), sum(Ytest == 1)];
bar(categorical({'Não Fraude', 'Fraude'}), counts);
title('Distribuição de Transações no Conjunto de Teste');
ylabel('Número de Transações');
xlabel('Classe');

%% Implementação do Bloom Filter
% Parâmetros do Bloom Filter
m = 1e6;            % Tamanho do vetor de bits
k = 3;              % Número de funções hash

% Leitura dos dados relevantes
fraudulentTransactions = [string(data.cc_num), string(data.merchant), string(data.category)];
fraudulent = data.is_fraud == 1;
fraudulentTransactions = fraudulentTransactions(fraudulent, :);

transactionIndex = randi(height(data));
testTransaction = [string(data.cc_num(transactionIndex)), string(data.merchant(transactionIndex)), string(data.category(transactionIndex))];
[bloomFilter, isFraudulent] = buildBloomFilter(fraudulentTransactions, testTransaction, m, k);

if isFraudulent
    fprintf("A transação de teste foi identificada como potencialmente fraudulenta.\n");
else
    fprintf("A transação de teste foi identificada como não fraudulenta.\n");
end

%% MinHash e Agrupamento de Transações Similares
% Seleção de colunas relevantes
relevantColumns = {'cc_num', 'merchant', 'category', 'amt'};
data_relevant = data(:, relevantColumns);
isFraud = data.is_fraud;

% Criação de shingles
cc_num = string(data_relevant.cc_num);
merchant = string(data_relevant.merchant);
category = string(data_relevant.category);
amt = string(data_relevant.amt);
shingles = cell(height(data_relevant), 1);
for i = 1:height(data_relevant)
    shingle = cc_num(i) + "    " + merchant(i) + "    " + category(i) + "    " + amt(i);
    shingles{i} = shingle;
end

% Funções hash e geração de signatures
m = 1000;
hashFunctions = {@(x) mod(abs(sum(double(char(x))) + 31), m) + 1, ...
                 @(x) mod(abs(sum(double(char(x))) * 17 + 7), m) + 1, ...
                 @(x) mod(abs(prod(double(char(x))) + 53), m) + 1};

signatures = generateSignatures(shingles, 3, hashFunctions);

% Cálculo da matriz de similaridade de Jaccard
similarityMatrix = zeros(height(data_relevant));
for i = 1:height(data_relevant)
    for j = 1:height(data_relevant)
        similarityMatrix(i, j) = jaccardSimilarity(signatures(i), signatures(j));
        similarityMatrix(j, i) = similarityMatrix(i, j);
    end
end

% Gráfico de heatmap de similaridade
figure;
imagesc(similarityMatrix);
colorbar;
title('Matriz de Similaridade de Jaccard');
xlabel('Transação 1');
ylabel('Transação 2');

% Agrupamento baseado em similaridade
numHashFunctions = 3;
similarityThreshold = 0.8;
[clusters, similarityMatrix] = detectFraudClusters(shingles, numHashFunctions, similarityThreshold);

% Identificação de clusters fraudulentos
fraudClusters = {};
for i = 1:length(clusters)
    clusterFraud = isFraud(clusters{i});
    if any(clusterFraud)
        fraudClusters{end + 1} = clusters{i};
    end
end

% Reorganização de transações para visualização
numClustersToPlot = length(fraudClusters);
clusterIDs = 1:min(numClustersToPlot, length(fraudClusters)); 
combinedIndices = [];
clusterBoundaries = zeros(length(clusterIDs), 1);
for i = 1:length(clusterIDs)
    indices = fraudClusters{clusterIDs(i)};
    combinedIndices = [combinedIndices; indices];
    clusterBoundaries(i) = length(combinedIndices);
end

reorderedMatrix = similarityMatrix(combinedIndices, combinedIndices);

% Gráfico de heatmap com clusters fraudulentos destacados
figure;
imagesc(reorderedMatrix);
colorbar;
title(sprintf('Heatmap de Similaridade - %d Clusters Fraudulentos', numClustersToPlot));
xlabel('Transações (Reorganizadas)');
ylabel('Transações (Reorganizadas)');
hold on;
for i = 1:length(clusterBoundaries)
    xline(clusterBoundaries(i) + 0.5, 'r--', 'LineWidth', 1.5);
    yline(clusterBoundaries(i) + 0.5, 'r--', 'LineWidth', 1.5);
end
hold off;
