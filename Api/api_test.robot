*** Settings ***
Documentation    Suite de tests para API RESTful
Library          RequestsLibrary    # Para hacer peticiones HTTP
Library          OperatingSystem    # Para leer archivos del sistema
Library          Collections        # Para trabajar con diccionarios y listas
Library          String             # Para manipular strings

Suite Setup      Inicializar Suite API    # Se ejecuta una vez al inicio de la suite

*** Test Cases ***

Test GET Objects
    [Documentation]    Prueba de consulta GET al endpoint /objects
    [Tags]    api    smoke
    # Realiza una petición GET a /objects
    ${response}=    GET On Session    api_session    /objects
    # Verifica que el código de respuesta sea 200
    Should Be Equal As Strings    ${response.status_code}    200
    # Convierte la respuesta a JSON
    ${json_response}=    Set Variable    ${response.json()}
    # Registra la respuesta en el log
    Log    ${json_response}
    # Verifica que la respuesta no esté vacía
    Should Not Be Empty    ${json_response}
    # Itera sobre cada objeto en la lista de respuesta
    FOR    ${item}    IN    @{json_response}
        # Verifica que cada objeto tenga 'id' no vacío
        Should Not Be Empty    ${item}[id]
        # Verifica que cada objeto tenga 'name' no vacío
        Should Not Be Empty    ${item}[name]
    END

Test POST Object
    [Documentation]    Prueba de creación POST al endpoint /objects con datos del CSV
    [Tags]    api    regression
    # Lee el contenido del archivo CSV
    ${csv_content}=    Get File    Api/Data/datos_post.csv
    # Divide el contenido en líneas
    @{lines}=    Split String    ${csv_content}    \n
    # Obtiene la primera línea como headers
    ${header}=    Set Variable    ${lines}[0]
    # Divide los headers por coma
    @{headers}=    Split String    ${header}    ,
    # Itera sobre cada línea de datos (desde la segunda línea)
    FOR    ${line}    IN    @{lines}[1:]
        # Divide la línea en valores por coma
        @{values}=    Split String    ${line}    ,
        # Crea un diccionario vacío para los datos
        &{data_dict}=    Create Dictionary
        # Itera sobre cada header y asigna el valor correspondiente
        FOR    ${i}    IN RANGE    0    ${headers.__len__()}
            Set To Dictionary    ${data_dict}    ${headers}[${i}]    ${values}[${i}]
        END
        # Crea el diccionario 'data' con los campos específicos
        ${data}=    Create Dictionary    year=${data_dict}[year]    price=${data_dict}[price]    CPU model=${data_dict}[CPU model]    Hard disk size=${data_dict}[Hard disk size]
        # Crea el body completo con 'name' y 'data'
        ${body}=    Create Dictionary    name=${data_dict}[name]    data=${data}
        # Formatea el body como JSON para mostrarlo
        ${json_body}=    Evaluate    json.dumps(${body}, indent=4)    json
        # Muestra el body en consola
        Log To Console    Body enviado:
        Log To Console    ${json_body}
        # Envía la petición POST con el body JSON
        ${response}=    POST On Session    api_session    /objects    json=${body}
        # Verifica que el código de respuesta sea 200
        Should Be Equal As Strings    ${response.status_code}    200
        # Convierte la respuesta a JSON
        ${json_response}=    Set Variable    ${response.json()}
        # Registra la respuesta en el log
        Log    ${json_response}
        # Verifica que la respuesta no esté vacía
        Should Not Be Empty    ${json_response}
        # Verifica que la respuesta contenga 'id'
        Should Contain    ${json_response}    id
    END

*** Keywords ***

Inicializar Suite API
    # Crea una sesión HTTP para la API
    Create Session    api_session    https://api.restful-api.dev
