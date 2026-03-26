*** Settings ***
Resource    common.robot
Test Setup        Abrir Navegador Al Login
Test Teardown     Cerrar Navegador

*** Test Cases ***
CP-CHEQUERA-02 Solicitud exitosa de chequera diferida continua
    [Tags]    CP-CHEQUERA-02
    [Teardown]    Run Keyword If Test Failed    Capturar Pantalla En Fallo    CP-CHEQUERA-02
    Navegar Al Módulo Solicitud De Chequera
    Capture Page Screenshot    filename=CP02-01-modulo-chequera.png
    Completar Formulario Chequera    Diferido    Continuo    50    2
    Capture Page Screenshot    filename=CP02-02-formulario-completado.png
    Enviar Solicitud
    Capture Page Screenshot    filename=CP02-03-solicitud-enviada.png
    Log To Console    ✅ CP-CHEQUERA-02: Solicitud diferida enviada exitosamente