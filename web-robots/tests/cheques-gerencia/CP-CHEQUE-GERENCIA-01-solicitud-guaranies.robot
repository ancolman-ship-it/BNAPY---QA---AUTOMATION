*** Settings ***
Resource    common.robot
Suite Setup       Abrir Navegador Al Login
Suite Teardown    Cerrar Navegador

*** Test Cases ***
CP-CHEQUE-GERENCIA-01 Solicitud exitosa en Guaraníes
    [Tags]    CP-CHEQUE-GERENCIA-01    smoke
    [Teardown]    Run Keyword If Test Failed    Capturar Pantalla En Fallo    CP-CHEQUE-GERENCIA-01
    Navegar Al Módulo Cheque Gerencia
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-01-01-modulo.png
    Completar Formulario Cheque Gerencia
    ...    0
    ...    500000
    ...    Juan Perez
    ...    Juan Perez
    ...    CI
    ...    1234567
    ...    0981123456
    ...    236572
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-01-02-formulario-parte1.png
    Execute Javascript    window.scrollTo(0, document.body.scrollHeight)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-01-03-formulario-parte2.png
    Enviar Solicitud
    Execute Javascript    window.scrollTo(0, 0)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-01-04-solicitud-parte1.png
    Execute Javascript    window.scrollTo(0, document.body.scrollHeight)
    Sleep    1s
    Capture Page Screenshot    filename=web-robots/results/CP-CG-01-05-solicitud-parte2.png
    Log To Console    ✅ CP-CHEQUE-GERENCIA-01: Solicitud en Guaraníes enviada exitosamente