*** Settings ***
Resource    common.robot
Suite Setup       Abrir Navegador Al Login
Suite Teardown    Cerrar Navegador

*** Test Cases ***
CP-CHEQUE-GERENCIA-02 Solicitud exitosa en Dólares
    [Tags]    CP-CHEQUE-GERENCIA-02
    [Teardown]    Run Keyword If Test Failed    Capturar Pantalla En Fallo    CP-CHEQUE-GERENCIA-02
    Navegar Al Módulo Cheque Gerencia
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-02-01-modulo.png
    Completar Formulario Cheque Gerencia
    ...    1
    ...    1000
    ...    Juan Perez
    ...    Juan Perez
    ...    CI
    ...    1234567
    ...    0981123456
    ...    346097
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-02-02-formulario-parte1.png
    Execute Javascript    window.scrollTo(0, document.body.scrollHeight)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-02-03-formulario-parte2.png
    Enviar Solicitud
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-02-04-solicitud-parte1.png
    Execute Javascript    window.scrollTo(0, document.body.scrollHeight)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-02-05-solicitud-parte2.png
    Log To Console    ✅ CP-CHEQUE-GERENCIA-02: Solicitud en Dólares enviada exitosamente