function testTransaction = detailsTransaction(cc_num, merchant, category)
    % Função que pede os parâmetros da transação que o utilizador quer testar

    fprintf("Date and time of the transfer (yyyy-MM-dd HH:mm:ss): ");
    date_trans_date_time = input('', 's');  % Obter data e hora
    date_trans_hour = hour(datetime(date_trans_date_time, 'InputFormat', 'yyyy-MM-dd HH:mm:ss'));

    fprintf("Amount: ");
    amt = input('', 's');  % Obter valor da transação
    amt = str2double(amt);  % Converter para número

    fprintf("First Name: ");
    first = input('', 's');  % Obter primeiro nome
    first = str2double(first);  % Se o nome for categórico, considere uma conversão simples

    fprintf("Last Name: ");
    last = input('', 's');  % Obter último nome
    last = str2double(last);  % Converter para número, se necessário

    fprintf("Gender (M/F): ");
    gender = input('', 's');  % Obter o gênero
    gender = double(strcmp(gender, 'M'));  % Converter para 1 ou 0 (M=1, F=0)

    fprintf("Street: ");
    street = input('', 's');  % Obter a rua
    street = str2double(street);  % Converter para número, se necessário

    fprintf("City: ");
    city = input('', 's');  % Obter cidade
    city = str2double(city);  % Converter para número, se necessário

    fprintf("State: ");
    state = input('', 's');  % Obter o estado
    state = str2double(state);  % Converter para número, se necessário

    fprintf("ZIP: ");
    zip_code = input('', 's');  % Obter código postal
    zip_code = str2double(zip_code);  % Converter para número, se necessário

    fprintf("Latitude: ");
    lat = input('', 's');  % Obter latitude
    lat = str2double(lat);  % Converter para número

    fprintf("Longitude: ");
    lon = input('', 's');  % Obter longitude
    lon = str2double(lon);  % Converter para número

    fprintf("City Pop: ");
    city_pop = input('', 's');  % Obter população da cidade
    city_pop = str2double(city_pop);  % Converter para número

    fprintf("Job: ");
    job = input('', 's');  % Obter a profissão
    job = str2double(job);  % Converter para número

    fprintf("DOB: ");
    dob = input('','s');  % Obter data de nascimento
    dob = str2double(dob);  % Converter para número

    fprintf("Transaction Number: ");
    trans_num = input('', 's');  % Obter número da transação
    trans_num = str2double(trans_num);  % Converter para número

    fprintf("Unix Time: ");
    unix_time = input('', 's');  % Obter o tempo Unix
    unix_time = str2double(unix_time);  % Converter para número

    fprintf("Merchant Latitude: ");
    merch_lat = input('', 's');  % Obter latitude do comerciante
    merch_lat = str2double(merch_lat);  % Converter para número

    fprintf("Merchant Longitude: ");
    merch_lon = input('', 's');  % Obter longitude do comerciante
    merch_lon = str2double(merch_lon);  % Converter para número

    % Construir o vetor testTransaction com todos os dados numéricos
    testTransaction = [date_trans_hour, str2double(cc_num), str2double(merchant), ...
                       str2double(category), amt, first, last, gender, street, city, ...
                       state, zip_code, lat, lon, city_pop, job, dob, trans_num, unix_time, ...
                       merch_lat, merch_lon];
end