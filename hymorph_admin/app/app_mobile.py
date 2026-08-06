from fastapi import FastAPI
from pydantic import BaseModel
from fastapi.middleware.cors import CORSMiddleware
import ollama
from app.utils import retrieve_relevant_context
from langdetect import detect

app = FastAPI(title="Hymorph Dream AI Pro")

# ------------------ CORS ------------------
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# ------------------ REQUEST MODEL ------------------
class DreamRequest(BaseModel):
    text: str
    history: list = []

# ------------------ SMART MODEL ROUTER ------------------
def choose_model(text: str):
    text_lower = text.lower()

    if len(text) < 60:
        return "phi3"

    if any(word in text_lower for word in ["blood", "death", "fear", "accident"]):
        return "mistral"

    return "phi3"

# ------------------ PROMPT ENGINE ------------------
def build_prompt(user_input, context, history):
    return f"""
Tu es Dr Morph, expert en interprétation des rêves.

RÊVE:
{user_input}

CONTEXTE (RAG):
{context}

HISTORIQUE:
{history[-5:]}

INSTRUCTIONS:
- Donne une interprétation humaine et symbolique
- Sois précis, pas générique
- Réponse 5-7 lignes
"""

# ------------------ MAIN ENDPOINT ------------------
@app.post("/interpret")
def interpret_dream(req: DreamRequest):

    user_input = req.text.strip()
    history = req.history if req.history else []

    # ------------------ LANGUAGE DETECTION ------------------
    try:
        lang = detect(user_input)
    except:
        lang = "fr"

    # ------------------ RAG CONTEXT ------------------
    context = retrieve_relevant_context(user_input)

    # ------------------ MODEL ------------------
    model = choose_model(user_input)

    prompt = build_prompt(user_input, context, history)

    # ------------------ OLLAMA CALL ------------------
    try:
        response = ollama.generate(
            model=model,
            prompt=prompt,
            options={
                "temperature": 0.7,
                "num_predict": 150,
                "top_p": 0.9
            }
        )["response"]

    except Exception as e:
        response = f"Ollama error: {str(e)}"

    # ------------------ RESPONSE ------------------
    return {
        "result": response,
        "model_used": model,
        "language": lang,
        "context_used": len(context)
    }