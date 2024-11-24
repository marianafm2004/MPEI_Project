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

probFraudTreino = sum(yTreino == 1) / numTreino;
probNotFraudTreino = sum(yTreino == 0) / numTreino;

fprintf("Probabilidade de ser fraude no conjunto de treino: %.4f\n", probFraudTreino);
fprintf("Probabilidade de não ser fraude no conjunto de treino: %.4f\n", probNotFraudTreino);
fprintf("--------------------\n");

probFraudTeste = sum(yTeste == 1) / (linhas - numTreino);
probNotFraudTeste = sum(yTeste == 0) / (linhas - numTreino);

fprintf("Probabilidade de ser fraude no conjunto de teste: %.4f\n", probFraudTeste);
fprintf("Probabilidade de não ser fraude no conjunto de teste: %.4f\n", probNotFraudTeste);
fprintf("--------------------\n");

% A partir deste momento, apenas vão ser utilizados os dados do conjunto de treino

%% Cálculo das probabilidades de ser fraude para cada uma das categorias

fprintf("---CATEGORIAS---\n");
uniqueCategory = unique(category);

probCategoriesFraud = zeros(length(uniqueCategory), 1);
probCategoriesNotFraud = zeros(length(uniqueCategory), 1);

for i = 1:length(uniqueCategory)
    lengthCategory = sum(xTreino(:, 1) == uniqueCategory(i));

    probCategoriesFraud(i) = (sum(xTreino(:, 1) == uniqueCategory(i) & yTreino == 1)) / lengthCategory;
    fprintf("Probabilidade de ser uma fraude sabendo que a categoria é %s: %.4f\n", uniqueCategory(i), probCategoriesFraud(i));
    
    probCategoriesNotFraud(i) = (sum(xTreino(:, 1) == uniqueCategory(i) & yTreino == 0)) / lengthCategory;
    fprintf("Probabilidade de não ser uma fraude sabendo que a categoria é %s: %.4f\n", uniqueCategory(i), probCategoriesNotFraud(i));
    fprintf("--------------------\n");
end

[maiorValor, indiceMaior] = max(probCategoriesFraud);
maiorFraudeCategoria = uniqueCategory(indiceMaior);
fprintf("A categoria que tem maior probabilidade de ser uma fraude é: %s\n", maiorFraudeCategoria);

%% Cálculo das probabilidades de ser fraude para cada um dos apelidos

fprintf("---APELIDOS---\n");
uniqueLastName = unique(lastName);

probLastNameFraud = zeros(length(uniqueLastName), 1);
probLastNameNotFraud = zeros(length(uniqueLastName), 1);

for i = 1:length(uniqueLastName)
    lengthLastName = sum(xTreino(:, 3) == uniqueLastName(i));

    probLastNameFraud(i) = (sum(xTreino(:, 3) == uniqueLastName(i) & yTreino == 1)) / lengthLastName;
    fprintf("Probabilidade de ser uma fraude sabendo que o apelido é %s: %.4f\n", uniqueLastName(i), probLastNameFraud(i));
    
    probLastNameNotFraud(i) = (sum(xTreino(:, 3) == uniqueLastName(i) & yTreino == 0)) / lengthLastName;
    fprintf("Probabilidade de não ser uma fraude sabendo que o apelido é %s: %.4f\n", uniqueLastName(i), probLastNameNotFraud(i));
    fprintf("--------------------\n");
end

[maiorValor, indiceMaior] = max(probLastNameFraud);
maiorFraudeLastName = uniqueLastName(indiceMaior);
fprintf("O apelido que tem maior probabilidade de sofrer uma fraude é: %s\n", maiorFraudeLastName);

%% Cálculo das probabilidades de ser fraude para cada um dos géneros

fprintf("---GÉNEROS---\n");
uniqueGender = unique(gender);

probGenderFraud = zeros(length(uniqueGender), 1);
probGenderNotFraud = zeros(length(uniqueGender), 1);

for i = 1:length(uniqueGender)
    lengthGender = sum(xTreino(:, 4) == uniqueGender(i));

    probGenderFraud(i) = (sum(xTreino(:, 4) == uniqueGender(i) & yTreino == 1)) / lengthGender;
    fprintf("Probabilidade de ser uma fraude sabendo que o género é %s: %.4f\n", uniqueGender(i), probGenderFraud(i));
    
    probGenderNotFraud(i) = (sum(xTreino(:, 4) == uniqueGender(i) & yTreino == 0)) / lengthGender;
    fprintf("Probabilidade de não ser uma fraude sabendo que o género é %s: %.4f\n", uniqueGender(i), probGenderNotFraud(i));
    fprintf("--------------------\n");
end

[maiorValor, indiceMaior] = max(probGenderFraud);
maiorFraudeGender = uniqueGender(indiceMaior);
fprintf("O género que tem maior probabilidade de sofrer uma fraude é: %s\n", maiorFraudeGender);

%% Cálculo das probabilidades de ser fraude para cada um dos estados

fprintf("---ESTADOS---\n");
uniqueStates = unique(states);

probStatesFraud = zeros(length(uniqueStates), 1);
probStatesNotFraud = zeros(length(uniqueStates), 1);

for i = 1:length(uniqueStates)
    lengthStates = sum(xTreino(:, 5) == uniqueStates(i));

    probStatesFraud(i) = (sum(xTreino(:, 5) == uniqueStates(i) & yTreino == 1)) / lengthStates;
    fprintf("Probabilidade de ser uma fraude sabendo que o estado é %s: %.4f\n", uniqueStates(i), probStatesFraud(i));
    
    probStatesNotFraud(i) = (sum(xTreino(:, 5) == uniqueStates(i) & yTreino == 0)) / lengthStates;
    fprintf("Probabilidade de não ser uma fraude sabendo que o estado é %s: %.4f\n", uniqueStates(i), probStatesNotFraud(i));
    fprintf("--------------------\n");
end

[maiorValor, indiceMaior] = max(probStatesFraud);
maiorFraudeStates = uniqueStates(indiceMaior);
fprintf("O estado que tem maior probabilidade de acontecer uma fraude é: %s\n", maiorFraudeStates);

%% Cálculo das probabilidades de ser fraude para cada uma das profissões

fprintf("---PROFISSÕES---\n");
uniqueJobs = unique(jobs);

probJobsFraud = zeros(length(uniqueJobs), 1);
probJobsNotFraud = zeros(length(uniqueJobs), 1);

for i = 1:length(uniqueJobs)
    lengthJobs = sum(xTreino(:, 6) == uniqueJobs(i));

    probJobsFraud(i) = (sum(xTreino(:, 6) == uniqueJobs(i) & yTreino == 1)) / lengthJobs;
    fprintf("Probabilidade de ser uma fraude sabendo que a profissão é %s: %.4f\n", uniqueJobs(i), probJobsFraud(i));
    
    probJobsNotFraud(i) = (sum(xTreino(:, 6) == uniqueJobs(i) & yTreino == 0)) / lengthJobs;
    fprintf("Probabilidade de não ser uma fraude sabendo que a profissão é %s: %.4f\n", uniqueJobs(i), probJobsNotFraud(i));
    fprintf("--------------------\n");
end

[maiorValor, indiceMaior] = max(probJobsFraud);
maiorFraudeJobs = uniqueJobs(indiceMaior);
fprintf("A profissão que tem maior probabilidade de acontecer uma fraude é: %s\n", maiorFraudeJobs);

%% Passamos a contar com os valores do conjunto de teste para aplicar o classificador

comparacoesTeste = zeros(length(yTeste), 1);