*** Settings ***
Resource    common.robot
Test Setup        Abrir Navegador Al Login
Test Teardown     Cerrar Navegador

*** Test Cases ***
CP-CHEQUERA-03 Solicitud sin completar campos obligatorios
    [Tags]    CP-CHEQUERA-03    validacion
    [Teardown]    Run Keyword If Test Failed    Capturar Pantalla En Fallo    CP-CHEQUERA-03
    Navegar Al Módulo Solicitud De Chequera
    Capture Page Screenshot    filename=CP03-01-modulo-chequera.png
    Execute Javascript    document.getElementById('ck-confirm-btn').click()
    Sleep    2s
    Capture Page Screenshot    filename=CP03-02-validacion.png
    Page Should Not Contain    exitoso
    Log To Console    ✅ CP-CHEQUERA-03: Validación de campos correcta