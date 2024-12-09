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