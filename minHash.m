data = readtable("fraudData.csv", 'VariableNamingRule', 'preserve');

relevantColumns = {'cc_num', 'merchant', 'category', 'amt'};
data_relevant = data(:, relevantColumns);
isFraud = data.is_fraud;

cc_num = string(data_relevant.cc_num);
merchant = string(data_relevant.merchant);
category = string(data_relevant.category);
amt = string(data_relevant.amt);

shingles = cell(height(data_relevant), 1);

for i = 1:height(data_relevant)
    shingle = cc_num(i) + "    " + merchant(i) + "    " + category(i) + "    " + amt(i);
    shingles{i} = shingle;
end

m = 1000;
hashFunctions = {@(x) mod(abs(sum(double(char(x))) + 31), m) + 1, ...
                     @(x) mod(abs(sum(double(char(x))) * 17 + 7), m) + 1, ...
                     @(x) mod(abs(prod(double(char(x))) + 53), m) + 1};

signatures = generateSignatures(shingles, 3, hashFunctions);

similarityMatrix = zeros(height(data_relevant));
for i = 1:height(data_relevant)
    for j = 1:height(data_relevant)
        similarityMatrix(i, j) = jaccardSimilarity(signatures(i), signatures(j));
        similarityMatrix(j, i) = similarityMatrix(i, j);
    end
end

%Para observar a similaridade entre as transações
figure;
imagesc(similarityMatrix);
colorbar;
title('Matriz de Similaridade de Jaccard');
xlabel('Transação 1');
ylabel('Transação 2');

% Configuração do algoritmo MinHash
numHashFunctions = 3; % Número de funções hash para MinHash
similarityThreshold = 0.8; % Limiar de similaridade para clustering

% Detectar clusters de transações semelhantes
[clusters, similarityMatrix] = detectFraudClusters(shingles, numHashFunctions, similarityThreshold);

% Lista para armazenar os clusters fraudulentos
fraudClusters = {};

% Associar clusters com potencial fraude
for i = 1:length(clusters)
    % Verificar se o cluster contém transações fraudulentas
    clusterFraud = isFraud(clusters{i}); % Obtém as transações fraudulentas no cluster
    if any(clusterFraud)  % Se qualquer transação for fraudulenta
        fprintf("Cluster %d contém transações fraudulentas.\n", i);
        fraudClusters{end + 1} = clusters{i}; % Adiciona o cluster à lista de fraudulentos
    end
end

%VER
fraudCounts = cellfun(@(cluster) sum(isFraud(cluster)), clusters);
bar(fraudCounts);
xlabel('Cluster');
ylabel('Número de Fraudes');
title('Número de Fraudes por Cluster');

% Para cada cluster, plotar transações (amt) e sua similaridade
figure;
hold on;
for i = 1:length(clusters)
    % Obter dados do cluster
    clusterTransactions = clusters{i};
    clusterFraud = isFraud(clusterTransactions);
    scatter(clusterTransactions, isFraud(clusterTransactions), 'filled');
end
hold off;
xlabel('Valor da Transação');
ylabel('Fraude (1=Fraudulenta, 0=Não)');
title('Dispersão das Transações por Cluster');

% Para cada cluster, plotar histograma do valor das transações fraudulentas
figure;
hold on;
for i = 1:length(clusters)
    clusterTransactions = clusters{i};
    fraudTransactions = clusterTransactions(isFraud(clusterTransactions));
    histogram(data.amt(fraudTransactions), 'DisplayName', sprintf('Cluster %d', i));
end
hold off;
title('Distribuição de Valores de Transações Fraudulentas por Cluster');
xlabel('Valor da Transação');
ylabel('Frequência');
legend;