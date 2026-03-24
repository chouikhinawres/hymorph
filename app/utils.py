# utils.py
from PyPDF2 import PdfReader
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
import pickle
from pathlib import Path
import numpy as np

def extract_text_from_pdf(file):
    pdf = PdfReader(file)
    text = ""
    for page in pdf.pages:
        content = page.extract_text()
        if content:
            text += content + "\n"
    return text.strip()

def chunk_text(text, chunk_size=500, overlap=100):
    chunks = []
    start = 0
    while start < len(text):
        end = start + chunk_size
        chunks.append(text[start:end])
        start += chunk_size - overlap
    return chunks

def process_and_vectorize(file, output_file="data/pdf_vector_multi.pkl"):
    text = extract_text_from_pdf(file)
    if not text:
        return 0
    chunks = chunk_text(text)
    Path("data").mkdir(exist_ok=True)
    if Path(output_file).exists():
        with open(output_file, "rb") as f:
            data = pickle.load(f)
        all_docs = data.get("documents", []) + chunks
    else:
        all_docs = chunks
    vectorizer = TfidfVectorizer(stop_words=None)
    vectors = vectorizer.fit_transform(all_docs)
    data = {"vectorizer": vectorizer, "vectors": vectors, "documents": all_docs}
    with open(output_file, "wb") as f:
        pickle.dump(data, f)
    return len(chunks)

def retrieve_relevant_context(query, top_k=1, vector_file="data/pdf_vector_multi.pkl"):
    if not Path(vector_file).exists():
        return "No knowledge base available."
    with open(vector_file, "rb") as f:
        data = pickle.load(f)
    vectorizer = data["vectorizer"]
    vectors = data["vectors"]
    documents = data["documents"]
    query_vector = vectorizer.transform([query])
    similarities = cosine_similarity(query_vector, vectors)
    top_indices = np.argsort(similarities[0])[-top_k:]
    context = "\n\n".join([documents[i] for i in top_indices])
    return context