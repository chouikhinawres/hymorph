from PyPDF2 import PdfReader
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
from pathlib import Path
import pickle
import numpy as np
import hashlib
import joblib

DB_PATH = "data/db.pkl"
VECTORIZER_PATH = "data/vectorizer.joblib"

# ------------------ UTIL ------------------

def get_file_hash(file):
    file.seek(0)
    return hashlib.md5(file.read()).hexdigest()


def chunk_text(text, chunk_size=300):
    return [text[i:i+chunk_size] for i in range(0, len(text), chunk_size)]


def extract_text_from_pdf(file):
    pdf = PdfReader(file)
    return "\n".join(
        page.extract_text() or ""
        for page in pdf.pages
    ).strip()


def vectorizer_exists():
    return Path(VECTORIZER_PATH).exists()


def load_db():
    if not Path(DB_PATH).exists():
        return None
    try:
        with open(DB_PATH, "rb") as f:
            return pickle.load(f)
    except:
        return None

# ------------------ RAG PIPELINE ------------------

def process_and_vectorize(file):
    file_hash = get_file_hash(file)

    Path("data").mkdir(exist_ok=True)

    data = load_db()

    # already processed file
    if data and file_hash in data.get("file_hashes", []):
        return len(data["documents"])

    text = extract_text_from_pdf(file)
    if not text:
        return 0

    chunks = chunk_text(text)

    # FIRST TIME
    if not vectorizer_exists():
        vectorizer = TfidfVectorizer(
            max_features=3000,
            ngram_range=(1, 2),
            stop_words="english"
        )

        vectors = vectorizer.fit_transform(chunks)
        joblib.dump(vectorizer, VECTORIZER_PATH)

        data = {
            "vectors": vectors,
            "documents": chunks,
            "file_hashes": [file_hash]
        }

    # UPDATE EXISTING DB
    else:
        vectorizer = joblib.load(VECTORIZER_PATH)
        new_vectors = vectorizer.transform(chunks)

        if data:
            vectors = np.vstack([data["vectors"], new_vectors])
            documents = data["documents"] + chunks
            file_hashes = data["file_hashes"] + [file_hash]
        else:
            vectors = new_vectors
            documents = chunks
            file_hashes = [file_hash]

        data = {
            "vectors": vectors,
            "documents": documents,
            "file_hashes": file_hashes
        }

    with open(DB_PATH, "wb") as f:
        pickle.dump(data, f)

    return len(data["documents"])

# ------------------ SMART SEARCH ------------------

def retrieve_relevant_context(query):
    data = load_db()
    if not data:
        return "No documents found."

    try:
        vectorizer = joblib.load(VECTORIZER_PATH)

        query_vec = vectorizer.transform([query])
        vectors = data["vectors"]

        sims = cosine_similarity(query_vec, vectors)[0]

        top_indices = np.argsort(sims)[-3:][::-1]

        results = [
            data["documents"][i]
            for i in top_indices
            if sims[i] > 0
        ]

        if not results:
            return "No relevant context found."

        return "\n\n".join(results)[:800]

    except Exception as e:
        return f"RAG error: {str(e)[:120]}"