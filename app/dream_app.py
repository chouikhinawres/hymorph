import streamlit as st
import ollama
from utils import retrieve_relevant_context

st.set_page_config(page_title="Dream Interpreter Pro", page_icon="🔮")
st.title("🔮 Interpréteur de Rêves Professionnel")

dream_input = st.text_area("Décrivez votre rêve avec précision :", height=150)

if st.button("Analyser"):
    if not dream_input.strip():
        st.error("Le récit est vide.")
    else:
        with st.spinner("Recherche de symboles dans la base de données..."):
            # RÉCUPÉRATION (Retrieval)
            context = retrieve_relevant_context(dream_input)

            # CONSTRUCTION DU PROMPT (Augmentation)
            prompt = f"""Tu es un expert en psychologie analytique et interprétation de rêves.
            Utilise UNIQUEMENT les références fournies ci-dessous pour interpréter le rêve de l'utilisateur.
            Si la réponse n'est pas dans le contexte, utilise tes connaissances générales en précisant que c'est une analyse libre.

            CONTEXTE RÉFÉRENTIEL :
            {context}

            RÊVE À ANALYSER :
            {dream_input}

            RÉPONSE (en respectant la langue du rêve) :"""

        with st.chat_message("assistant"):
            response_placeholder = st.empty()
            full_response = ""

            # GÉNÉRATION (Generation)
            try:
                # Utilisation du streaming pour une expérience plus fluide
                for chunk in ollama.chat(model="mistral", messages=[{"role": "user", "content": prompt}], stream=True):
                    full_response += chunk['message']['content']
                    response_placeholder.markdown(full_response + "▌")
                response_placeholder.markdown(full_response)
            except Exception as e:
                st.error(f"Erreur de connexion à Ollama : {e}")