import streamlit as st
from utils import process_and_vectorize, retrieve_relevant_context
from pathlib import Path
import os
import openai  # pip install openai

# ⚙️ Configure OpenAI
openai.api_key = "TON_CLE_API_OPENAI"  # 🔥 mets ta clé ici

# --------------------------
# Streamlit
# --------------------------
st.set_page_config(page_title="🔮 Dream Interpreter", layout="wide")
st.title("🔮 Dream Interpreter - RAG + GPT")

# Sidebar pour upload PDF
with st.sidebar:
    st.header("📤 Charger PDFs de rêves")
    uploaded_files = st.file_uploader(
        "Upload PDF files (dictionnaires de rêves ou livres)",
        type="pdf",
        accept_multiple_files=True
    )

    if st.button("🗑 Réinitialiser la base"):
        db_path = Path("data/pdf_vector_multi.pkl")
        if db_path.exists():
            os.remove(db_path)
            st.success("Base supprimée.")
        else:
            st.warning("Aucune base trouvée.")

# Indexation des PDFs
if uploaded_files:
    total = 0
    for file in uploaded_files:
        with st.spinner(f"Indexation de {file.name}..."):
            chunks = process_and_vectorize(file)
            total += chunks
            st.success(f"{file.name} → {chunks} segments ajoutés")
    st.info(f"Total segments ajoutés : {total}")

# Input rêve
st.header("💭 Interprétation de rêve")
user_dream = st.text_area("Décris ton rêve ici…")

if st.button("🧠 Interpréter le rêve"):
    if not user_dream.strip():
        st.warning("Veuillez écrire votre rêve d'abord.")
    else:
        with st.spinner("Recherche dans la base et génération de l'interprétation..."):
            # 🔹 Récupère contexte depuis RAG
            contexts = retrieve_relevant_context(user_dream, top_k=3)
            context_text = "\n".join(contexts)

            # 🔹 Prompt GPT
            prompt = f"""
Voici le contexte extrait de la base de rêves :
{context_text}

Rêve à interpréter :
{user_dream}

Donne une interprétation claire, concise et compréhensible.
"""

            try:
                response = openai.ChatCompletion.create(
                    model="gpt-4",
                    messages=[{"role": "user", "content": prompt}],
                    max_tokens=300,
                    temperature=0.7
                )
                interpretation = response['choices'][0]['message']['content']
                st.success("✅ Interprétation terminée")
                st.write(interpretation)
            except Exception as e:
                st.error(f"Erreur GPT : {e}")