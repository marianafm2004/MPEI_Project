data = readcell("fraudTest.csv");

category = categorical(data(2:end, 2));              %Categoria da compra realizada
amount = cell2mat(data(2:end, 3));                   %Preço da compra
lastName = categorical(data(2:end, 5));              %Apelido da pessoa que fez a compra
gender = categorical(data(2:end, 6));                %Género da pessoa
states = categorical(data(2:end, 8));                %Estado onde a pessoa vive
jobs = categorical(data(2:end, 9));                  %Profissão da pessoa
frauds = cell2mat(data(2:end, end));                 %Informação sobre se foi fraude ou não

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
X = [category, categorical(string(amount)), lastName, gender, states, jobs];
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
