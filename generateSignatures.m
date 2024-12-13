function [signatures] = generateSignatures(shingles, numHashFunctions, hashFunctions)
%Função que gera as assinaturas minHash para os shingles
%Shingles -> Conjunto de shingles
%numHashFunctions -> Número de funções hash que se são usadas

    signatures = zeros(length(shingles), numHashFunctions);
    for i = 1:numHashFunctions
        hashValues = arrayfun(@(shingle) hashFunctions{i}(cellstr(shingle)), shingles);
        signatures(:, i) = hashValues;
    end
end
