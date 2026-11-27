from src.llm import client

print("Modelos disponibles:\n")

for modelo in client.models.list():
    if "generateContent" in (modelo.supported_actions or []):
        print(modelo.name)