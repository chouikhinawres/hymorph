# utils.py
from PyPDF2 import PdfReader
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
import pickle
from pathlib import Path
import numpy as np

DB_PATH = "data/pdf_vector_multi.pkl"

# --------------------------
# Extraction PDF
# --------------------------
def extract_text_from_pdf(file):
    pdf = PdfReader(file)
    text = ""
    for page in pdf.pages:
        content = page.extract_text()
        if content:
            text += content + "\n"
    return text.strip()

# --------------------------
# Découpage en chunks
# --------------------------
def chunk_text(text, chunk_size=300, overlap=50):
    chunks = []
    start = 0
    while start < len(text):
        end = start + chunk_size
        chunks.append(text[start:end])
        start += chunk_size - overlap
    return chunks

# --------------------------
# Process + Vectorize
# --------------------------
def process_and_vectorize(file):
    text = extract_text_from_pdf(file)
    if not text:
        return 0

    chunks = chunk_text(text)
    Path("data").mkdir(exist_ok=True)

    # Charger DB existante
    if Path(DB_PATH).exists():
        with open(DB_PATH, "rb") as f:
            data = pickle.load(f)
        documents = data.get("documents", [])
    else:
        documents = []

    documents += chunks

    # Vectorisation TF-IDF
    vectorizer = TfidfVectorizer(stop_words=None)
    vectors = vectorizer.fit_transform(documents)

    data = {
        "vectorizer": vectorizer,
        "vectors": vectors,
        "documents": documents
    }

    with open(DB_PATH, "wb") as f:
        pickle.dump(data, f)

    return len(chunks)

# --------------------------
# Récupération du contexte (RAG)
# --------------------------
def retrieve_hybrid(query, top_k=1):
    if not Path(DB_PATH).exists():
        return "Aucune base de connaissances disponible."

    with open(DB_PATH, "rb") as f:
        data = pickle.load(f)

    vectorizer = data["vectorizer"]
    vectors = data["vectors"]
    documents = data["documents"]

    query_vector = vectorizer.transform([query])
    similarities = cosine_similarity(query_vector, vectors)

    top_indices = np.argsort(similarities[0])[::-1][:top_k]
    contexts = [documents[i] for i in top_indices]

    # Retourner un seul contexte concaténé (limité à 800 caractères)
    return " ".join([c[:800] for c in contexts])