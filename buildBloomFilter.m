function [bloomFilter, isFraudulent] = buildBloomFilter(fraudulentTransactions, testTransaction, m, k)
    % Implementação do Bloom Filter
    % fraudulentTransactions: Matriz de características de transações fraudulentas
    % testTransaction: Características da transação a ser verificada
    % m: Tamanho do vetor de bits
    % k: Número de funções hash

    % Inicializar o vetor de bits
    bloomFilter = false(1, m);

    % Definir funções hash
    hashFunctions = {@(x) mod(abs(sum(double(char(x))) + 31), m) + 1, ...
                     @(x) mod(abs(sum(double(char(x))) * 17 + 7), m) + 1, ...
                     @(x) mod(abs(prod(double(char(x))) + 53), m) + 1};

    % Adicionar transações fraudulentas ao Bloom Filter
    for i = 1:size(fraudulentTransactions, 1)
        for j = 1:k
            idx = hashFunctions{j}(fraudulentTransactions(i, :));
            bloomFilter(idx) = true;
        end
    end

    % Verificar se a transação de teste é fraudulenta
    isFraudulent = true;
    for j = 1:k
        idx = hashFunctions{j}(testTransaction);
        if ~bloomFilter(idx)
            isFraudulent = false;
            break;
        end
    end
end
