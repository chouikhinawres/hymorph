import streamlit as st
from utils import process_and_vectorize
from pathlib import Path
import os

st.set_page_config(page_title="Admin - Knowledge Base", layout="wide")

st.title("📚 Gestion de la Connaissance (RAG)")

# 🔴 زر reset database
def reset_database(db_path="data/pdf_vector_multi.pkl"):
    if Path(db_path).exists():
        os.remove(db_path)
        return True
    return False


# ✅ SIDEBAR
with st.sidebar:
    st.header("⚙️ Admin Panel")

    uploaded_files = st.file_uploader(
        "Charger des dictionnaires de rêves (PDF)",
        type="pdf",
        accept_multiple_files=True
    )

    if st.button("🗑️ Reset Knowledge Base"):
        if reset_database():
            st.success("Base de données supprimée avec succès.")
        else:
            st.warning("Aucune base à supprimer.")


# ✅ MAIN CONTENT
if uploaded_files:

    st.subheader("📄 Traitement des documents")

    total_chunks = 0

    for file in uploaded_files:
        with st.spinner(f"Indexation de {file.name}..."):

            try:
                num_chunks = process_and_vectorize(file)
                total_chunks += num_chunks

                st.success(f"✅ {file.name} → {num_chunks} segments ajoutés.")

            except Exception as e:
                st.error(f"❌ Erreur avec {file.name} : {e}")

    st.info(f"📊 Total segments ajoutés : {total_chunks}")

else:
    st.info("⬅️ Veuillez uploader des documents PDF depuis la sidebar.")