*** Settings ***
Documentation    Suite de tests para API de hechos de gatitos
Library          RequestsLibrary
Library          Collections
Library          OperatingSystem

Suite Setup      Inicializar Suite Gatito

*** Test Cases ***

Test GET Cat Fact
    [Documentation]    Prueba de consulta GET a la API de hechos de gatitos
    [Tags]    api    cat
    # Realiza una petición GET a la API de gatitos con count=5 para obtener múltiples hechos
    &{params}=    Create Dictionary    lang=esp    count=20
    ${response}=    GET On Session    cat_session    /    params=${params}
    # Verifica que el código de respuesta sea 200
    Should Be Equal As Strings    ${response.status_code}    200
    # Convierte la respuesta a JSON
    ${json_response}=    Set Variable    ${response.json()}
    # Registra la respuesta en el log
    Log    ${json_response}
    # Verifica que la respuesta no esté vacía
    Should Not Be Empty    ${json_response}
    # Verifica que contenga 'data' con hechos
    Should Contain    ${json_response}    data
    # Inicializar listas para hechos y filtrados
    @{todos_los_hechos}=    Create List
    @{hechos_filtrados}=    Create List
    # Itera sobre los hechos en 'data'
    FOR    ${fact}    IN    @{json_response}[data]
        # Verifica que cada hecho no esté vacío
        Should Not Be Empty    ${fact}
        # Agregar a la lista de todos
        Append To List    ${todos_los_hechos}    ${fact}
        # Muestra todos los hechos en consola
        Log To Console    Hecho de gatito: ${fact}
        # Filtra y muestra solo hechos que contengan "tienen"
        ${contains_tienen}=    Evaluate    "tienen" in "${fact}".lower()
        Run Keyword If    ${contains_tienen}    Run Keywords
        ...    Log To Console    *** FILTRADO *** Hecho de gatito con "tienen": ${fact}
        ...    AND    Append To List    ${hechos_filtrados}    ${fact}
    END
    # Generar reporte bonito
    Generar Reporte Bonito    ${todos_los_hechos}    ${hechos_filtrados}
    
*** Keywords ***

Inicializar Suite Gatito
    # Crea una sesión HTTP para la API de gatitos
    Create Session    cat_session    https://meowfacts.herokuapp.com

Generar Reporte Bonito
    [Arguments]    ${todos}    ${filtrados}
    ${html}=    Set Variable    <!DOCTYPE html>
    ${html}=    Catenate    ${html}    <html lang="es">
    ${html}=    Catenate    ${html}    <head>
    ${html}=    Catenate    ${html}    <meta charset="UTF-8">
    ${html}=    Catenate    ${html}    <title>Reporte de Hechos de Gatitos</title>
    ${html}=    Catenate    ${html}    <style>
    ${html}=    Catenate    ${html}    body { font-family: Arial, sans-serif; background-color: #f0f8ff; color: #333; text-align: center; }
    ${html}=    Catenate    ${html}    h1 { color: #ff69b4; }
    ${html}=    Catenate    ${html}    .gato { font-size: 50px; color: #ffa500; }
    ${html}=    Catenate    ${html}    .hecho { background-color: #e6f7ff; margin: 10px; padding: 10px; border-radius: 5px; }
    ${html}=    Catenate    ${html}    .filtrado { background-color: #ffe6e6; border: 2px solid #ff0000; }
    ${html}=    Catenate    ${html}    </style>
    ${html}=    Catenate    ${html}    </head>
    ${html}=    Catenate    ${html}    <body>
    ${html}=    Catenate    ${html}    <h1>Reporte de Hechos de Gatitos 🐱</h1>
    ${html}=    Catenate    ${html}    <div class="gato">🐱</div>
    ${html}=    Catenate    ${html}    <h2>Todos los Hechos Encontrados</h2>
    FOR    ${hecho}    IN    @{todos}
        ${html}=    Catenate    ${html}    <div class="hecho">${hecho}</div>
    END
    ${html}=    Catenate    ${html}    <h2>Hechos Filtrados (con "tienen")</h2>
    FOR    ${hecho}    IN    @{filtrados}
        ${html}=    Catenate    ${html}    <div class="hecho filtrado">${hecho}</div>
    END
    ${html}=    Catenate    ${html}    </body>
    ${html}=    Catenate    ${html}    </html>
    Create File    Api/Result/reporte_gatitos.html    ${html}
    Log To Console    Reporte generado: Api/Result/reporte_gatitos.html