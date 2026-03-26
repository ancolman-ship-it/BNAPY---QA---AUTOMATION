# ======================================================
# ADJUNTAR SCREENSHOT A EJECUCIÓN DE CASO
# ======================================================
def attach_screenshot_to_execution(client, execution_id, screenshot_path, cp_id):
    if not os.path.exists(screenshot_path):
        print(f"⚠ Screenshot no encontrado: {screenshot_path}")
        return
    with open(screenshot_path, "rb") as img:
        content = img.read()
    client.server.TestExecution.add_attachment(execution_id, {
        "filename": os.path.basename(screenshot_path),
        "content": content,
        "description": f"Evidencia automática para {cp_id}"
    })
    print(f"📎 Evidencia adjuntada a ejecución {execution_id}: {screenshot_path}")
#!/usr/bin/env python3
import sys
import ssl
import xml.etree.ElementTree as ET
from tcms_api.xmlrpc import TCMSXmlrpc
import os
from datetime import datetime
import base64
import zipfile
import io
from dotenv import load_dotenv

# Cargar variables de entorno desde .env
load_dotenv()

# ======================================================
# CONFIGURACIÓN
# ======================================================
TCMS_URL = os.getenv("TCMS_URL", "https://kiwi-server/xml-rpc/")
TCMS_USER = os.getenv("TCMS_USER", "your_tcms_user")
TCMS_PASSWORD = os.getenv("TCMS_PASSWORD", "")

# Usar el Test Run ID desde .env o valor por defecto
TEST_RUN_ID = int(os.getenv("TEST_RUN_ID", "1"))

# ======================================================
# MAPEO DE ESTADOS ROBOT → KIWI
# ======================================================
ROBOT_TO_KIWI_STATUS = {
    "PASS": 4,   # PASSED
    "FAIL": 5,   # FAILED
}

# ======================================================
# BUSQUEDA SCREEN SHOT
# ======================================================
def find_screenshots(screenshots_dir="web-robot"):
    # Solo adjuntar screenshots de fallos (FAIL en el nombre o generados por teardown)
    screenshots = []
    for f in os.listdir(screenshots_dir):
        if f.startswith("screenshot_CP-") and f.endswith(".png") and ("FAIL" in f or "fail" in f or "error" in f):
            screenshots.append(os.path.join(screenshots_dir, f))
    return screenshots

# ======================================================
# PARSEO DE output.xml DE ROBOT
# ======================================================
def parse_robot_output(xml_path):
    print(f"📄 Leyendo Robot output: {xml_path}")
    tree = ET.parse(xml_path)
    root = tree.getroot()

    results = []

    for test in root.iter("test"):
        name = test.attrib.get("name", "")
        status_elem = test.find("status")
        status = status_elem.attrib.get("status")
        message = (status_elem.text or "").strip()

        cp_id = None
        for token in name.split():
            if token.startswith("CP-"):
                cp_id = token

        if cp_id:
            results.append({
                "cp_id": cp_id,
                "status": status,
                "message": message,
            })

    return results


# ======================================================
# CONEXIÓN A KIWI
# ======================================================
def connect_kiwi():
    print("🔌 Conectando a Kiwi TCMS (SSL deshabilitado)...")
    ssl._create_default_https_context = ssl._create_unverified_context

    client = TCMSXmlrpc(
        TCMS_USER,
        TCMS_PASSWORD,
        TCMS_URL
    )

    print("✅ Conectado a Kiwi TCMS")
    return client


# ======================================================
# OBTENER EXECUTIONS DEL TEST RUN POR CP-ID
# ======================================================
def get_executions_by_cp_id(client, run_id):
    executions = client.server.TestExecution.filter({
        "run": run_id
    })

    exec_by_cp = {}

    for e in executions:
        cases = client.server.TestCase.filter({
            "id": e["case"]
        })
        if not cases:
            continue

        case = cases[0]
        summary = case.get("summary", "")

        for token in summary.split():
            if token.startswith("CP-"):
                exec_by_cp[token] = e["id"]

    return exec_by_cp


# ======================================================
# ACTUALIZAR EJECUCIÓN
# ======================================================
def update_execution(client, execution_id, status_id, notes):
    client.server.TestExecution.update(
        execution_id,
        {
            "status": status_id,
            "notes": notes
        }
    )


# ======================================================
# ADJUNTAR LOG (ZIP) AL TEST RUN
# ======================================================
def attach_log_to_test_run(client, run_id, log_path="web-robot/log.html"):
    if not os.path.exists(log_path):
        print(f"⚠ log.html no encontrado en {log_path}")
        return

    timestamp = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    zip_name = f"log_TR-{run_id}_{timestamp}.zip"

    print(f"📎 Adjuntando evidencia comprimida: {zip_name}")

    # Crear ZIP en memoria
    zip_buffer = io.BytesIO()
    with zipfile.ZipFile(zip_buffer, "w", zipfile.ZIP_DEFLATED) as zip_file:
        zip_file.write(log_path, arcname="log.html")

    zip_buffer.seek(0)
    b64_content = base64.b64encode(zip_buffer.read()).decode("utf-8")

    client.server.TestRun.add_attachment(
        run_id,
        zip_name,
        b64_content
    )

    client.server.TestRun.update(
        run_id,
        {
            "notes": f"Ejecución automática Robot Framework – {timestamp}. "
                     f"Log Robot adjunto como ZIP."
        }
    )

    print("✅ Evidencia adjuntada correctamente")


# ======================================================
# ADJUNTAR SCREENSHOT (ZIP) AL TEST RUN
# ======================================================
def attach_screenshots_to_test_run(client, run_id, screenshots):
    if not screenshots:
        print("ℹ No hay screenshots para adjuntar")
        return

    timestamp = datetime.now().strftime("%Y-%m-%d_%H-%M-%S")
    zip_name = f"screenshots_TR-{run_id}_{timestamp}.zip"

    print(f"📎 Adjuntando screenshots: {zip_name}")

    zip_buffer = io.BytesIO()
    with zipfile.ZipFile(zip_buffer, "w", zipfile.ZIP_DEFLATED) as zip_file:
        for screenshot in screenshots:
            zip_file.write(screenshot, arcname=os.path.basename(screenshot))

    zip_buffer.seek(0)
    b64_content = base64.b64encode(zip_buffer.read()).decode("utf-8")

    client.server.TestRun.add_attachment(
        run_id,
        zip_name,
        b64_content
    )

    print("✅ Screenshots adjuntados correctamente")
# ======================================================
# MAIN
# ======================================================
def main():
    if len(sys.argv) != 2:
        print("Uso: publish_robot_results.py output.xml")
        sys.exit(1)

    xml_path = sys.argv[1]

    robot_results = parse_robot_output(xml_path)
    if not robot_results:
        print("⚠ No se encontraron casos CP-XXXX en el output de Robot")
        return

    client = connect_kiwi()
    executions = get_executions_by_cp_id(client, TEST_RUN_ID)

    print(f"📌 Ejecutando publicación en Test Run {TEST_RUN_ID}")


    for result in robot_results:
        cp_id = result["cp_id"]
        robot_status = result["status"]
        notes = result["message"]

        if cp_id not in executions:
            print(f"⚠ Caso {cp_id} no existe en el Test Run, se omite")
            continue

        execution_id = executions[cp_id]
        kiwi_status = ROBOT_TO_KIWI_STATUS.get(robot_status)

        if not kiwi_status:
            print(f"⚠ Estado Robot desconocido: {robot_status}")
            continue

        update_execution(
            client,
            execution_id,
            kiwi_status,
            f"Resultado automático Robot Framework:\n{notes}"
        )

        # Ya no se intenta adjuntar screenshot a la ejecución individual porque la API de Kiwi no lo soporta
        if robot_status == "FAIL":
            print(f"❌ {cp_id} → Execution {execution_id} actualizado a {robot_status}")

    # Evidencias generales (log y screenshots comprimidos en el Test Run)
    attach_log_to_test_run(client, TEST_RUN_ID, "web-robot/log.html")
    screenshots = find_screenshots("web-robot")
    attach_screenshots_to_test_run(client, TEST_RUN_ID, screenshots)

    print("✅ Publicación finalizada correctamente")

if __name__ == "__main__":
    main()