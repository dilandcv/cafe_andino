import ast
import csv
import json
from collections import Counter
from datetime import date
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent
SQL_ESPERADO = {
    "01_entorno.sql", "02_cargas_por_lotes.sql", "03_pedidos_json.sql",
    "04_procesamiento_incremental.sql", "05_rendimiento_costos.sql",
    "06_seguridad.sql", "verificaciones.sql",
}


def leer_csv(ruta):
    with (RAIZ / ruta).open(encoding="utf-8", newline="") as archivo:
        return list(csv.DictReader(archivo))


def test_csv_originales_conservan_sus_irregularidades():
    v1, v2, v3 = (leer_csv(f"datos/ventas_{n}.csv") for n in (1, 2, 3))
    assert [len(v1), len(v2), len(v3)] == [8, 6, 3]
    assert v1[6]["cantidad"] == "dos"
    assert v2[0]["cantidad"] == "2" and v2[0]["id_venta"] == "7"
    assert v2[1]["id_venta"] == "8"
    assert v2[4]["fecha"] == "05/11/2026"
    assert all("precio_unit" not in venta for venta in v3)
    ids = {venta["id_venta"] for venta in v1 + v2 + v3}
    assert len(ids) == 15
    clientes = leer_csv("datos/clientes.csv")
    assert len(clientes) == len({cliente["id_cliente"] for cliente in clientes}) == 5
    assert all(all(cliente.values()) for cliente in clientes)


def test_json_y_resumen_esperado_con_archivos_locales():
    clientes = {int(c["id_cliente"]): c["ciudad"] for c in leer_csv("datos/clientes.csv")}
    pedidos = [
        [json.loads(linea) for linea in (RAIZ / "datos" / f"pedidos_{n}.json").read_text(
            encoding="utf-8"
        ).splitlines()]
        for n in (1, 2, 3)
    ]
    assert [len(lote) for lote in pedidos] == [4, 2, 2]
    assert [p["pedido_id"] for p in pedidos[0]] == [101, 102, 103, 104]
    assert [p["pedido_id"] for p in pedidos[1]] == [105, 106]
    assert [p["pedido_id"] for p in pedidos[2]] == [107, 102]
    assert pedidos[0][1]["items"][0]["cantidad"] == "3"
    assert pedidos[0][2]["cliente"] == {}
    assert pedidos[0][3]["items"] == []
    assert [sum(len(p["items"]) for p in lote) for lote in pedidos] == [5, 3, 2]

    vigentes = {p["pedido_id"]: p for lote in pedidos for p in lote}
    assert sum(len(p["items"]) for p in vigentes.values()) == 9
    assert [p["pedido_id"] for p in vigentes.values() if not p["items"]] == [104]

    unidades = Counter()
    ingresos = Counter()
    for pedido in vigentes.values():
        fecha = date.fromisoformat(pedido["fecha"])
        ciudad = pedido["cliente"].get("ciudad") or clientes[pedido["id_cliente"]]
        for item in pedido["items"]:
            clave = (fecha.isoformat(), ciudad, item["producto"])
            unidades[clave] += int(item["cantidad"])
            ingresos[clave] += int(item["cantidad"]) * item["precio"]
    for clave, valores in (
        (("2026-11-05", "Cali", "Café americano"), (4, 26000)),
        (("2026-11-08", "Medellín", "Croissant"), (6, 48000)),
    ):
        assert (unidades[clave], ingresos[clave]) == valores


def test_csv_de_control_sin_columnas_desalineadas():
    for nombre in ("bitacora", "matriz_tareas"):
        registros = leer_csv(f"documentacion/{nombre}.csv")
        assert registros
        assert all(None not in fila and None not in fila.values() for fila in registros)
    assert len(leer_csv("documentacion/bitacora.csv")) == 18


def test_estructura_sql_y_ausencia_de_conectores_o_ejecutores():
    assert {p.name for p in (RAIZ / "snowflake").glob("*.sql")} == SQL_ESPERADO
    codigo = [
        RAIZ / "main.py", RAIZ / "listar_modelos.py", *(RAIZ / "src").glob("*.py"),
    ]
    importaciones = set()
    for ruta in codigo:
        arbol = ast.parse(ruta.read_text(encoding="utf-8"))
        for nodo in ast.walk(arbol):
            if isinstance(nodo, ast.Import):
                importaciones.update(alias.name.split(".")[0] for alias in nodo.names)
            if isinstance(nodo, ast.ImportFrom) and nodo.module:
                importaciones.add(nodo.module.split(".")[0])
            if isinstance(nodo, ast.Call) and isinstance(nodo.func, ast.Name):
                assert nodo.func.id not in {"exec", "eval", "compile", "open"}
            if isinstance(nodo, ast.Call) and isinstance(nodo.func, ast.Attribute):
                assert nodo.func.attr not in {"execute", "executemany", "cursor", "write_text", "write_bytes"}

    assert importaciones <= {
        "contextlib", "dotenv", "google", "httpx2", "json", "os", "pathlib", "re", "src",
    }
    dependencias = (RAIZ / "requirements.txt").read_text(encoding="utf-8").splitlines()
    assert {d.split("==")[0] for d in dependencias} == {
        "google-genai", "httpx2", "python-dotenv", "pytest",
    }
    ejemplo = (RAIZ / ".env.example").read_text(encoding="utf-8").splitlines()
    assert ejemplo == ["GEMINI_API_KEY=", "GEMINI_MODEL=gemini-3.5-flash-lite"]
