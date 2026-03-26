*** Settings ***
Library    SeleniumLibrary

*** Variables ***
${URL}                      http://192.168.16.128:8398/bnaweb/login
${CHEQUERA_URL}             http://192.168.16.128:8398/bnaweb/request/check-book
${BROWSER}                  chrome
${DOCUMENTO}                786276
${PASSWORD}                 Abcd1234

*** Keywords ***
Abrir Navegador Al Login
    Open Browser              ${URL}    ${BROWSER}
    Maximize Browser Window
    Sleep    5s
    Wait Until Page Contains Element    id=inputDocument    timeout=30s
    Sleep    2s
    Click Element             id=inputDocument
    Sleep    1s
    Input Text                id=inputDocument    ${DOCUMENTO}
    Sleep    1s
    Execute Javascript    document.getElementById('inputPassword').removeAttribute('class')
    Click Element             id=inputPassword
    Sleep    1s
    Input Text                id=inputPassword    ${PASSWORD}
    Sleep    2s
    Click Element             css=button.login-btn-send
    Sleep    8s
    Wait Until Page Contains Element    css=div.header-main-block    timeout=30s
    Log    Login exitoso

Navegar Al Módulo Solicitud De Chequera
    Go To    ${CHEQUERA_URL}
    Wait Until Page Contains    Solicitudes de Chequeras    timeout=15s

Completar Formulario Chequera
    [Arguments]    ${tipo_cheque}    ${tipo_chequera}    ${cant_hojas}    ${cant_talonarios}
    Wait Until Element Is Visible    id=originAccount    timeout=10s
    Sleep    2s
    Execute Javascript    document.getElementById('originAccount').selectedIndex = 1
    Execute Javascript    document.getElementById('originAccount').dispatchEvent(new Event('change'))
    Sleep    1s
    Execute Javascript    document.getElementById('checkbooksType').value = '${tipo_cheque}'
    Execute Javascript    document.getElementById('checkbooksType').dispatchEvent(new Event('change'))
    Sleep    1s
    Execute Javascript    document.getElementById('checkType').value = '${tipo_chequera}'
    Execute Javascript    document.getElementById('checkType').dispatchEvent(new Event('change'))
    Execute Javascript    document.getElementById('cantidadHojas').value = '${cant_hojas}'
    Execute Javascript    document.getElementById('checkbooks').value = '${cant_talonarios}'

Enviar Solicitud
    Execute Javascript    document.getElementById('ck-confirm-btn').click()
    Sleep    3s

Capturar Pantalla En Fallo
    [Arguments]    ${nombre}
    Capture Page Screenshot    filename=${nombre}.png

Cerrar Navegador
    Close Browser