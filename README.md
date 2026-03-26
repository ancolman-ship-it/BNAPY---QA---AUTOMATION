# BNAPY QA Automation

## Requisitos Previos
- Python 3.10+
- Git
- Robot Framework 7.0+
- SeleniumLibrary

## Instalación
1. Clonar el repositorio
2. Copiar `.env.example` a `.env` y completar credenciales
3. Instalar dependencias:
```
pip install -r requirements.txt
```

## Ejecutar pruebas
```
python -m robot --outputdir web-robot/results web-robot/tests/
```

## Publicar resultados en Kiwi TCMS
```
python scripts/publish_robot_results.py web-robot/results/output.xml
```