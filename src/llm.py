import os
from dotenv import load_dotenv
from google import genai
from google.genai import types

load_dotenv()

api_key = os.getenv("GEMINI_API_KEY")
model = os.getenv("GEMINI_MODEL")

if not api_key:
    raise ValueError("No se encontró la API Key")

client = genai.Client(api_key=api_key)


def generar_respuesta(pregunta, instrucciones):

    respuesta = client.models.generate_content(
        model=model,
        contents=pregunta,
        config=types.GenerateContentConfig(
            system_instruction=instrucciones
        )
    )

    return respuesta.text