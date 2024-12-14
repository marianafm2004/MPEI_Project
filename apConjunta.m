load("dados.mat");

fprintf("Introduz uma transação para avaliar se é fraude ou não\n");

fprintf("Credit Card Number: ");
cc_num = input('', 's');

fprintf("Merchant: ");
merchant = input('', 's');

fprintf("Category: ");
category = input('', 's');

testTransaction = {cc_num, merchant, category};

foundFraud = false;
for i = 1:size(fraudulentTransactions, 1)
    if isequal(fraudulentTransactions{i, 1}, testTransaction{1}) && ...
       isequal(fraudulentTransactions{i, 2}, testTransaction{2}) && ...
       isequal(fraudulentTransactions{i, 3}, testTransaction{3})
        foundFraud = true;
        break;
    end
end

if foundFraud
    fprintf("Essa transação é considerada fraudulenta segundo o Bloom Filter.\n");
    return;
end

testTransaction = detailsTransaction(cc_num, merchant,category);

fraudPrediction = predict(NBModel, testTransaction);

if fraudPrediction == 1
    fprintf("A transação é considerada fraudulenta segundo o classificador Naive Bayes.\n");
    return;
end

amt = testTransaction(5);
testShingle = cc_num + "    " + merchant + "    " + category + "    " + amt; % Exemplo de forma de criar um shingle simples
testSignature = zeros(1, 3);

for i = 1:3
    testSignature(i) = hashFunctions{i}(testShingle);
end

foundFraud = false;
for i = 1:length(fraudClusters)
    similarity = sum(testSignature == fraudClusters{i}) / length(fraudClusters{i});
    
    if similarity > similarityThreshold
        foundFraud = true;
        break;
    end
end

if foundFraud
    fprintf("Essa transação é considerada fraudulenta segundo o MinHash.\n");
    return;
end

fprintf("Essa transação não é fraudulenta\n");
