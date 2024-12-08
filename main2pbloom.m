% Parâmetros do Bloom Filter
m = 1e6; % Tamanho do vetor de bits
k = 3;   % Número de funções hash

% Carregar o dataset
data = readtable("fraudData.xlsx");

% Selecionar características para o Bloom Filter
if all(ismember({'cc_num', 'merchant', 'category'}, data.Properties.VariableNames))
    fraudulentTransactions = [string(data.cc_num), string(data.merchant), string(data.category)];
else
    error("As colunas necessárias ('cc_num', 'merchant', 'category') não estão no dataset.");
end

% Selecionar transações fraudulentas
fraudulent = data.is_fraud == 1;
fraudulentTransactions = fraudulentTransactions(fraudulent, :);

% Escolher uma transação de teste
testTransaction = [string(data.cc_num(1)), string(data.merchant(1)), string(data.category(1))];

% Chamar a função Build Bloom Filter
[bloomFilter, isFraudulent] = buildBloomFilter(fraudulentTransactions, testTransaction, m, k);

% Exibir o resultado
if isFraudulent
    fprintf("A transação de teste foi identificada como potencialmente fraudulenta.\n");
else
    fprintf("A transação de teste não foi identificada como fraudulenta.\n");
end
