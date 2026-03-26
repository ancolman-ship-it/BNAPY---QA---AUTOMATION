*** Settings ***
Resource    common.robot
Suite Setup       Abrir Navegador Al Login
Suite Teardown    Cerrar Navegador

*** Test Cases ***
CP-CHEQUE-GERENCIA-03 Solicitud sin completar campos obligatorios
    [Tags]    CP-CHEQUE-GERENCIA-03    validacion
    [Teardown]    Run Keyword If Test Failed    Capturar Pantalla En Fallo    CP-CHEQUE-GERENCIA-03
    Navegar Al Módulo Cheque Gerencia
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-03-01-modulo.png
    Execute Javascript    document.getElementById('ck-confirm-btn').click()
    Sleep    2s
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-03-02-validacion-parte1.png
    Execute Javascript    window.scrollTo(0, document.body.scrollHeight)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-03-03-validacion-parte2.png
    Page Should Not Contain    exitoso
    Log To Console    ✅ CP-CHEQUE-GERENCIA-03: Validación de campos correcta