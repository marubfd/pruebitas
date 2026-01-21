*** Settings ***
Library    SeleniumLibrary
Library    AppiumLibrary

*** Variables ***
${URL}    https://la100.cienradios.com/
${txt_Noticia_mobile}    ${EMPTY}
${txt_Noticia_web}    ${EMPTY}


*** Test Cases ***

Busqueda en la 100 y Mitre 
### Busqueda en la 100 web
    SeleniumLibrary.Open Browser    ${URL}    Chrome
    Sleep    10s
    SeleniumLibrary.Click Element   xpath=//*[@id="main"]/div[1]/div[5]/div/div[1]/div/div/article/div/h2/a
     ${txt_Noticia_web}=    SeleniumLibrary.Get Text   xpath=//*[@id="main"]/div[1]/h2
    Log To Console    ${txt_Noticia_web}
  
    SeleniumLibrary.Close Browser
    Sleep    5s
### Busqueda App 100 Radios
  Open Application   http://localhost:4723    platformName=Android    deviceName=emulator-5554    appPackage=com.cmd.cienradios   appActivity=com.cmd.cienradios.ui.activity.MainActivity    automationName=UiAutomator2    adbExecTimeout=60000
    Sleep    10s
    AppiumLibrary.Click Element   xpath=//android.widget.Button[@resource-id="com.cmd.cienradios:id/google_button"]
    Sleep    2s
    AppiumLibrary.Click Element   xpath=(//android.widget.LinearLayout[@resource-id="com.google.android.gms:id/container"])[1]/android.widget.LinearLayout
    Sleep    5s
    AppiumLibrary.Click Element    xpath=//android.widget.TextView[@resource-id="com.cmd.cienradios:id/breaking_news_title"]
    Sleep    5s
    ${txt_Noticia_mobile}=    AppiumLibrary.Get text   xpath=//android.widget.TextView[@resource-id="com.cmd.cienradios:id/news_tag_text"]
    Log To Console    ${txt_Noticia_mobile}
    AppiumLibrary.Close Application
    
    ### Comparacion de resultados
    Should Be Equal As Strings    ${txt_Noticia_mobile}    ${txt_Noticia_web}    ignore_case=True    msg=Las noticias coinciden
  

 

  