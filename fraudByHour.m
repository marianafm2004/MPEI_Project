function fraudByHour(data)
    %Função que calcula e apresenta num gráfico as transações fraudulentas que existem por hora do dia

    % Verificar se as colunas necessárias existem na tabela
    if ~ismember('trans_hour', data.Properties.VariableNames) || ...
       ~ismember('is_fraud', data.Properties.VariableNames)
        error('As colunas trans_hour e is_fraud devem estar presentes na tabela.');
    end

    % Filtrar apenas as transações fraudulentas
    fraudHours = data.trans_hour(data.is_fraud == 1);

    % Contar o número de fraudes por hora
    numHours = 0:23;
    fraudCounts = histcounts(fraudHours, [numHours, 24]);

    % Identificar a hora com maior número de fraudes
    [maxFraudCount, maxFraudHour] = max(fraudCounts);

    % Gráfico de barras
    figure;
    bar(numHours, fraudCounts, 'FaceColor', 'r');
    title('Frequência de Fraudes por Hora do Dia');
    xlabel('Hora do Dia');
    ylabel('Número de Fraudes');
    xticks(numHours);
    grid on;
end
