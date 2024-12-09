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
[clusters, similarityMatrix] = detectFraudClustersBia(shingles, numHashFunctions, similarityThreshold);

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

% Mostrar todos os clusters (fraudulentos + legítimos)
numClustersToPlot = length(fraudClusters);
clusterIDs = 1:min(numClustersToPlot, length(fraudClusters)); 

% Combinar os índices dos clusters selecionados
combinedIndices = [];
clusterBoundaries = zeros(length(clusterIDs), 1);
for i = 1:length(clusterIDs)
    indices = fraudClusters{clusterIDs(i)}; % Acessa os índices do cluster na célula
    combinedIndices = [combinedIndices; indices]; %#ok<AGROW>
    clusterBoundaries(i) = length(combinedIndices); % Marcar o final do cluster
end

% Reorganizar a matriz de similaridade
reorderedMatrix = similarityMatrix(combinedIndices, combinedIndices);

% Plotar o heatmap
figure;
imagesc(reorderedMatrix);
colorbar;
title(sprintf('Heatmap de Similaridade - %d Clusters Fraudulentos', numClustersToPlot));
xlabel('Transações (Reorganizadas)');
ylabel('Transações (Reorganizadas)');

% Adicionar divisores entre clusters no gráfico
hold on;
for i = 1:length(clusterBoundaries)
    xline(clusterBoundaries(i) + 0.5, 'r--', 'LineWidth', 1.5); % Linha vertical
    yline(clusterBoundaries(i) + 0.5, 'r--', 'LineWidth', 1.5); % Linha horizontal
end
hold off;

hold off;
