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

% Coletar mais dados para a transação
fprintf("Amount: ");
amt = input('', 's');

fprintf("Latitude: ");
lat = input('', 's');

fprintf("Longitude: ");
lon = input('', 's');

fprintf("City Pop: ");
city_pop = input('', 's');

fprintf("Job: ");
job = input('', 's');

fprintf("Gender: (M/F): ");
gender = input('', 's');

%% CORRIGIR

% Garantir que as variáveis sejam convertidas adequadamente
% Conversão para numérico para variáveis categóricas
%merchant_numeric = grp2idx(categorical(cellstr(merchant)));  % Convertendo para célula de caracteres antes de categorizar
%category_numeric = grp2idx(categorical(cellstr(category)));  % Convertendo para célula de caracteres antes de categorizar

% Converter as variáveis contínuas para numérico
cc_num_numeric = str2double(cc_num);  % Se for um número, pode ser diretamente convertido
amt_numeric = str2double(amt);
lat_numeric = str2double(lat);
lon_numeric = str2double(lon);
city_pop_numeric = str2double(city_pop);
job_numeric = grp2idx(categorical(cellstr(job)));  % Convertendo para índice numérico para o trabalho
gender_numeric = grp2idx(categorical(cellstr(gender)));  % Convertendo o gênero para índice numérico

% Criar a transação de teste com as variáveis numéricas
testTransaction = [cc_num_numeric, merchant_numeric, category_numeric, amt_numeric, ...
                  lat_numeric, lon_numeric, city_pop_numeric, job_numeric, gender_numeric];  % Usando números

% Verificar se 'testTransaction' tem o número correto de colunas
assert(numel(testTransaction) == 8, 'O número de entradas na transação de teste deve ser 8!');

% Converter para uma matriz de ponto flutuante (double), se necessário
testTransaction = double(testTransaction);

% Prever se a transação é fraudulenta usando o modelo Naive Bayes
fraudPrediction = predict(NBModel, testTransaction);

% Exibir o resultado da previsão
if fraudPrediction == 1
    fprintf("A transação é considerada fraudulenta.\n");
else
    fprintf("A transação não é fraudulenta.\n");
end