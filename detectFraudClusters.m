% Função detectFraudClusters
function [clusters, similarity] = detectFraudClusters(transactions, numHashFunctions, similarityThreshold)
    % Número de transações
    numTransactions = length(transactions);
    
    % Criar universo de shingles
    shingles = unique([transactions{:}]);
    universeSize = length(shingles);
    
    % Inicializar a matriz de assinaturas
    signatureMatrix = inf(numHashFunctions, numTransactions);
    
    % Gerar funções hash
    a = randi([1, universeSize], numHashFunctions, 1);
    b = randi([1, universeSize], numHashFunctions, 1);
    hashFunctions = @(x, h) mod(a(h) * x + b(h), universeSize);
    
    % Criar assinaturas MinHash
    for i = 1:numTransactions
        elements = find(ismember(shingles, transactions{i}));
        for h = 1:numHashFunctions
            hashedValues = hashFunctions(elements, h);
            signatureMatrix(h, i) = min(hashedValues);
        end
    end

    % Calcular similaridade Jaccard
    similarity = zeros(numTransactions);
    for i = 1:numTransactions
        for j = i:numTransactions
            if i == j
                similarity(i, j) = 1; % Similaridade máxima consigo mesmo
            else
                numMatches = sum(signatureMatrix(:, i) == signatureMatrix(:, j));
                similarity(i, j) = numMatches / numHashFunctions;
                similarity(j, i) = similarity(i, j); % Matriz simétrica
            end
        end
    end

    % Identificar clusters de transações similares
    clusters = {};
    visited = false(numTransactions, 1);
    for i = 1:numTransactions
        if ~visited(i)
            cluster = find(similarity(i, :) >= similarityThreshold);
            clusters{end + 1} = cluster; %#ok<AGROW>
            visited(cluster) = true;
        end
    end
end