*** Settings ***
Documentation    Keywords para búsqueda de vuelos

Library    SeleniumLibrary
Library    OperatingSystem
Library    DateTime
Library    Collections
Resource    Variables.robot
Resource    Locators.robot


*** Variables ***
${CARPETA_CAPTURAS}    ${EMPTY}
${CONTADOR_CASO}       ${0}


*** Keywords ***

# ============================================================================
# KEYWORDS DE SETUP Y DATOS
# ============================================================================

Inicializar Suite
    [Documentation]    Inicializa la suite creando la carpeta de capturas única para toda la ejecución
    ${timestamp}=    Get Current Date    result_format=%Y-%m-%d_%H-%M-%S
    ${carpeta_nombre}=    Set Variable    busqueda_de_pasajes_${timestamp}
    ${ruta_carpeta}=    Set Variable    ${EXECDIR}${/}Proyecto Vuelos${/}Capturas${/}${carpeta_nombre}
    Create Directory    ${ruta_carpeta}
    Set Suite Variable    ${CARPETA_CAPTURAS}    ${ruta_carpeta}
    Set Suite Variable    ${CONTADOR_CASO}    ${0}
    Log    Carpeta de capturas de la suite: ${CARPETA_CAPTURAS}    console=True

Leer Datos CSV
    [Documentation]    Lee el archivo CSV y retorna una lista de registros
    ${file_content}=    Get File    datos_prueba.csv
    ${lines}=    Evaluate    '''${file_content}'''.splitlines()
    ${datos}=    Create List
    ${total_lineas}=    Get Length    ${lines}
    FOR    ${i}    IN RANGE    1    ${total_lineas}
        ${data_row}=    Set Variable    ${lines}[${i}]
        Continue For Loop If    '${data_row}' == ''
        ${fields}=    Evaluate    [f.strip() for f in '''${data_row}'''.split(',')]
        Append To List    ${datos}    ${fields}
    END
    RETURN    ${datos}

Cargar Datos De Fila
    [Documentation]    Carga los datos de una fila del CSV en variables de suite
    [Arguments]    ${fields}
    Set Suite Variable    ${origen}        ${fields}[0]
    Set Suite Variable    ${destino}       ${fields}[1]
    Set Suite Variable    ${Nombre}        ${fields}[2]
    Set Suite Variable    ${Direccion}     ${fields}[3]
    Set Suite Variable    ${Ciudad}        ${fields}[4]
    Set Suite Variable    ${Provincia}     ${fields}[5]
    Set Suite Variable    ${CodigoPostal}  ${fields}[6]
    Set Suite Variable    ${TipoTarjeta}   ${fields}[7]
    Set Suite Variable    ${NroTarjeta}    ${fields}[8]
    Set Suite Variable    ${MesTarjeta}    ${fields}[9]
    Set Suite Variable    ${AnioTarjeta}   ${fields}[10]
    Set Suite Variable    ${NombreTitularTarjeta}    ${fields}[11]

Preparar Carpeta Caso
    [Documentation]    Crea la carpeta para el caso actual e incrementa el contador
    ${carpeta_existe}=    Run Keyword And Return Status    Variable Should Exist    ${CARPETA_CAPTURAS}
    Run Keyword Unless    ${carpeta_existe}    Inicializar Suite
    
    ${nuevo_contador}=    Evaluate    ${CONTADOR_CASO} + 1
    Set Suite Variable    ${CONTADOR_CASO}    ${nuevo_contador}
    
    ${carpeta_caso}=    Set Variable    ${CARPETA_CAPTURAS}${/}caso${CONTADOR_CASO}
    Create Directory    ${carpeta_caso}
    Log    Guardando capturas en: ${carpeta_caso}    console=True
    Set Screenshot Directory    ${carpeta_caso}
    RETURN    ${carpeta_caso}

# ============================================================================
# KEYWORDS DE NAVEGACIÓN
# ============================================================================

Abrir Navegador Blazedemo
    [Documentation]    Abre el navegador y navega a la página de BlazeDemo
    Open Browser    ${URL}    Chrome 
    Maximize Browser Window
    Sleep    2s

Buscar Vuelo
    [Documentation]    Busca un vuelo desde origen a destino
    [Arguments]    ${origen_vuelo}    ${destino_vuelo}
    Select From List By Value    ${Lst_Origen}     ${origen_vuelo}
    Select From List By Value    ${Lst_Destino}    ${destino_vuelo}
    Capture Page Screenshot    captura_busqueda.png
    Click Element    ${Btn_BuscarVuelos}
    Sleep    2s

Seleccionar Vuelo
    [Documentation]    Selecciona el primer vuelo disponible
    Capture Page Screenshot    captura_vuelos.png
    Click Button    ${Btn_SeleccionarVuelo}
    Sleep    2s

Ingresar Datos Pasajero
    [Documentation]    Ingresa los datos del pasajero en el formulario
    [Arguments]    ${nombre}    ${direccion}    ${ciudad}    ${provincia}    ${codigo_postal}
    Input Text    ${Input_Nombre}          ${nombre}
    Input Text    ${Input_Direccion}       ${direccion}      
    Input Text    ${Input_Ciudad}          ${ciudad}
    Input Text    ${Input_Provincia}       ${provincia}
    Input Text    ${Input_CodigoPostal}    ${codigo_postal}

Ingresar Datos Tarjeta
    [Documentation]    Ingresa los datos de la tarjeta de crédito
    [Arguments]    ${tipo}    ${numero}    ${mes}    ${anio}    ${titular}
    Select From List By Value    ${Lst_TipoTarjeta}              ${tipo}
    Input Text                   ${Input_NroTarjeta}             ${numero}
    Input Text                   ${Input_MesTarjeta}             ${mes}
    Input Text                   ${Input_AnioTarjeta}            ${anio}
    Input Text                   ${Input_NombreTitularTarjeta}   ${titular}
    Capture Page Screenshot    captura_datos.png

Procesar Compra
    [Documentation]    Procesa la compra y toma captura de confirmación
    Click Button    ${Btn_ProcesarCompra}
    Sleep    2s
    Capture Page Screenshot    captura_confirmacion.png

Cerrar Navegador
    [Documentation]    Cierra el navegador
    Close Browser

# ============================================================================
# KEYWORDS DE FLUJOS COMPLETOS
# ============================================================================

Busqueda de pasajes
    [Documentation]    Flujo completo de búsqueda y compra de pasaje
    Preparar Carpeta Caso
    
    Abrir Navegador Blazedemo
    Buscar Vuelo    ${origen}    ${destino}
    Seleccionar Vuelo
    Ingresar Datos Pasajero    ${Nombre}    ${Direccion}    ${Ciudad}    ${Provincia}    ${CodigoPostal}
    Ingresar Datos Tarjeta    ${TipoTarjeta}    ${NroTarjeta}    ${MesTarjeta}    ${AnioTarjeta}    ${NombreTitularTarjeta}
    Procesar Compra
    Cerrar Navegador

Busqueda Con Datos CSV
    [Documentation]    Ejecuta múltiples búsquedas usando datos del CSV
    ${datos_csv}=    Leer Datos CSV
    FOR    ${fila}    IN    @{datos_csv}
        Cargar Datos De Fila    ${fila}
        Busqueda de pasajes
    END
