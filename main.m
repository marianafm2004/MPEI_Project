data = readcell("fraudData.csv");

trans_date_trans_time = datetime(data(2:end, 1), 'InputFormat', 'dd/MM/yyyy HH:mm');
cc_num = categorical(string(data(2:end, 2)));
merchant = categorical(data(2:end, 3));
category = categorical(data(2:end, 4));
amount = cell2mat(data(2:end, 5));
firstName = categorical(data(2:end, 6));
lastName = categorical(data(2:end, 7));
gender = categorical(data(2:end, 8));
street = categorical(string(data(2:end, 9)));
city = categorical(string(data(2:end, 10)));
state = categorical(data(2:end, 11));
zip = categorical(data(2:end, 12));
lat = cell2mat(data(2:end, 13));
long = cell2mat(data(2:end, 14));
cityPop = cell2mat(data(2:end, 15));
job = categorical(data(2:end, 16));
dob = datetime(data(2:end, 17), 'InputFormat', 'dd/MM/yyyy');
transNum = categorical(data(2:end, 18));
unixTime = cell2mat(data(2:end, 19));  % ou para datetime: datetime(unixTime, 'ConvertFrom', 'posixtime');
merchLat = cell2mat(data(2:end, 20));
merchLong = cell2mat(data(2:end, 21));
isFraud = cell2mat(data(2:end, 22));


%Probabilidades à Priori
probFraud = sum(frauds == 1) / length(frauds);
probNotFraud = sum(frauds == 0) / length(frauds);

%Gráfico para mostrar a diferença entre as probabilidades
bar("Não ser Fraude", probNotFraud);
hold on
bar("Fraude", probFraud);
hold off
title("Probabilidade de ser fraude");
ylim([0 1.1]);

fprintf("Probabilidade de ser fraude: %.4f\n", probFraud);
fprintf("Probabilidade de não ser fraude: %.4f\n", probNotFraud);
fprintf("--------------------\n");

%Criar uma matriz onde estejam apenas os dados que interessam simultaneamente
%Não se pode usar a matriz data porque tem mais informações que não pretendemos usar
%Foi preciso transformar o amount numa string para depois tornar numa variável categórica
X = [category, categorical(string(amount)), firstName, lastName, gender, street, city, state, zip, lat, ...
    long, cityPop, job, birth, transNum, unixTime,merchLat, merchLong];
Y = frauds;

%Seleção aleatória de casos para serem considerados como treino e as restantes serem teste
linhas = length(frauds);
indices = randperm(linhas);
percentagemTreino = 0.7;
numTreino = fix(linhas * percentagemTreino);

indicesTreino = indices(1:numTreino);
indicesTeste = indices(numTreino+1:end);

%Cria a matriz X de treino e a matriz Y de treino com os valores de fraudes correspondentes
xTreino = X(indicesTreino, :); 
yTreino = Y(indicesTreino, :);

%Cria a matriz X de teste e a matriz Y de teste com os valores de fraudes correspondentes
xTeste = X(indicesTeste, :);
yTeste = Y(indicesTeste, :);

%Utilização do Classificador de Naive Bayes
yPredictions = naiveBayes(xTreino, yTreino, xTeste);

% Avaliar a performance (exemplo de acurácia)
accuracy = sum(yPredictions == yTeste) / length(yTeste);
fprintf("Acurácia do classificador: %.4f\n", accuracy);

% Calcular Verdadeiros Positivos, Falsos Positivos, e Falsos Negativos
TP = sum((yPredictions == 1) & (yTeste == 1));  % Fraude prevista corretamente
FP = sum((yPredictions == 1) & (yTeste == 0));  % Previsão de fraude, mas não era
FN = sum((yPredictions == 0) & (yTeste == 1));  % Era fraude, mas não foi previsto

% Precision
if TP + FP == 0
    precision = 0;  % Para evitar divisão por zero
else
    precision = TP / (TP + FP);
end

% Recall
if TP + FN == 0
    recall = 0;  % Para evitar divisão por zero
else
    recall = TP / (TP + FN);
end

% F1-Score
if precision + recall == 0
    F1 = 0;  % Para evitar divisão por zero
else
    F1 = 2 * (precision * recall) / (precision + recall);
end

% Exibir as métricas
fprintf("Precision: %.4f\n", precision);
fprintf("Recall: %.4f\n", recall);
fprintf("F1-Score: %.4f\n", F1);
