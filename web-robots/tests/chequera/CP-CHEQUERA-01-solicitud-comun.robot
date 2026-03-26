*** Settings ***
Resource    common.robot
Test Setup        Abrir Navegador Al Login
Test Teardown     Cerrar Navegador

*** Test Cases ***
CP-CHEQUERA-01 Solicitud exitosa de chequera común talonario
    [Tags]    CP-CHEQUERA-01    smoke
    [Teardown]    Run Keyword If Test Failed    Capturar Pantalla En Fallo    CP-CHEQUERA-01
    Navegar Al Módulo Solicitud De Chequera
    Capture Page Screenshot    filename=CP01-01-modulo-chequera.png
    Completar Formulario Chequera    Normal    Talonario    25    1
    Capture Page Screenshot    filename=CP01-02-formulario-completado.png
    Enviar Solicitud
    Capture Page Screenshot    filename=CP01-03-solicitud-enviada.png
    Log To Console    ✅ CP-CHEQUERA-01: Solicitud enviada exitosamente