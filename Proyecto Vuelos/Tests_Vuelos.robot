*** Settings ***
Documentation    Suite de tests para búsqueda de vuelos en BlazeDemo
Library          SeleniumLibrary
Resource         Recursos/Variables.robot    
Resource         Recursos/Locators.robot
Resource         Recursos/Keywords.robot

Suite Setup      Inicializar Suite


*** Variables ***
${CONTADOR_CASO}      value
${CARPETA_CAPTURAS}   value


*** Test Cases ***

Test Busqueda Simple
    [Documentation]    Prueba de búsqueda de vuelo simple
    [Tags]    smoke    busqueda
    Busqueda de pasajes

Test Busqueda Con Datos CSV
    [Documentation]    Prueba de búsqueda con múltiples datos del CSV
    [Tags]    regression    data-driven
    Busqueda Con Datos CSV
