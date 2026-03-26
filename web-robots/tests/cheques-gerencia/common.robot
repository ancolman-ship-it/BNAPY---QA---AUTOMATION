*** Settings ***
Library    SeleniumLibrary

*** Variables ***
${URL}                          http://192.168.16.128:8398/bnaweb/login
${CHEQUE_GERENCIA_URL}          http://192.168.16.128:8398/bnaweb/request/management-check
${BROWSER}                      chrome
${DOCUMENTO}                    2455833
${PASSWORD}                     Abcd1234

# Selectores - Formulario
${MONEDA}                       id=coin
${IMPORTE}                      id=amount
${NOMBRE_ORDEN}                 id=nombreALaOrden
${NOMBRE_RETIRANTE}             id=authorizedPersonName
${TIPO_DOC_RETIRANTE}           id=authorizedPersonTypeDoc
${NRO_DOC_RETIRANTE}            id=authorizedPersonDocument
${TELEFONO_RETIRANTE}           id=authorizedPersonTelephone
${CUENTA_DEBITO}                id=debitAccount
${CUENTA_COMISION}              id=comissionAccount
${BTN_SOLICITAR}                id=ck-confirm-btn

*** Keywords ***
Abrir Navegador Al Login
    ${options}=    Evaluate    sys.modules['selenium.webdriver'].ChromeOptions()    sys
    Call Method    ${options}    add_argument    --start-maximized
    Create Webdriver    Chrome    options=${options}
    Go To    ${URL}
    Execute Javascript    document.body.style.zoom='75%'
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

Navegar Al Módulo Cheque Gerencia
    Go To    ${CHEQUE_GERENCIA_URL}
    Wait Until Page Contains Element    id=coin    timeout=15s
    Log    Módulo Cheque de Gerencia cargado

Completar Formulario Cheque Gerencia
    [Arguments]    ${moneda}    ${importe}    ${nombre_orden}    ${nombre_retirante}    ${tipo_doc}    ${nro_doc}    ${telefono}    ${cuenta_debito}
    Wait Until Element Is Visible    id=coin    timeout=10s
    Sleep    2s
    Execute Javascript    document.getElementById('coin').value = '${moneda}'
    Execute Javascript    document.getElementById('coin').dispatchEvent(new Event('change'))
    Sleep    1s
    Click Element         id=amount
    Input Text            id=amount    ${importe}
    Click Element         id=nombreALaOrden
    Input Text            id=nombreALaOrden    ${nombre_orden}
    Click Element         id=authorizedPersonName
    Input Text            id=authorizedPersonName    ${nombre_retirante}
    Click Element         id=authorizedPersonTypeDoc
    Input Text            id=authorizedPersonTypeDoc    ${tipo_doc}
    Click Element         id=authorizedPersonDocument
    Input Text            id=authorizedPersonDocument    ${nro_doc}
    Execute Javascript    window.scrollBy(0, 300)
    Sleep    1s
    Execute Javascript    document.getElementById('authorizedPersonTelephone').value = '${telefono}'
    Execute Javascript    document.getElementById('authorizedPersonTelephone').dispatchEvent(new Event('input'))
    Execute Javascript    window.scrollTo(0, document.body.scrollHeight)
    Sleep    1s
    Execute Javascript    document.getElementById('debitAccount').selectedIndex = 1
    Execute Javascript    document.getElementById('debitAccount').dispatchEvent(new Event('change'))
    Sleep    1s
    Execute Javascript    document.getElementById('comissionAccount').selectedIndex = 1
    Execute Javascript    document.getElementById('comissionAccount').dispatchEvent(new Event('change'))

Enviar Solicitud
    Execute Javascript    document.getElementById('ck-confirm-btn').click()
    Sleep    3s

Capturar Pantalla En Fallo
    [Arguments]    ${nombre}
    Capture Page Screenshot    filename=${nombre}.png

Cerrar Navegador
    Close Browser
    Sleep    300s