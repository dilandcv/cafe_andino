from src.llm import generar_respuesta
from pathlib import Path


RAIZ = Path(__file__).resolve().parent.parent


def leer_archivo(ruta):
    archivo = RAIZ / ruta

    return archivo.read_text(encoding="utf-8")

def cargar_contexto():
    instrucciones = leer_archivo("AGENTS.md")
    negocio = leer_archivo("contexto/negocio.md")
    glosario = leer_archivo("contexto/glosario.md")
    decisiones = leer_archivo("contexto/decisiones.md")
    estructura = leer_archivo("contexto/estructura_snowflake.md")

    contexto = f"""
    INSTRUCCIONES GENERALES:
    {instrucciones}

    CONTEXTO DEL NEGOCIO:
    {negocio}

    GLOSARIO:
    {glosario}

    DECISIONES TECNICAS:
    {decisiones}

    ESTRUCTURA DE SNOWFLAKE:
    {estructura}
    """

    return contexto

def cargar_agente(nombre_agente):
    contexto = cargar_contexto()

    ficha = leer_archivo(f"agentes/{nombre_agente}.md")

    instrucciones = f"""
    {contexto}

    FICHA DEL AGENTE:
    {ficha}
    """

    return instrucciones

def ejecutar_agente(nombre_agente, pregunta):

    instrucciones = cargar_agente(nombre_agente)

    respuesta = generar_respuesta(
        pregunta,
        instrucciones
    )

    return respuesta