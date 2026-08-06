import streamlit as st
import ollama
from utils import retrieve_relevant_context
from langdetect import detect

st.set_page_config(
    page_title="Hymorph Dream AI Pro",
    page_icon="🌙",
    layout="wide"
)

# ─── CSS ──────────────────────────────
st.markdown("""
<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap');
* { font-family: 'Inter', sans-serif; }
.main { background: linear-gradient(135deg, #f8fafc 0%, #f1f5f9 100%); color: #1e293b; }
[data-testid="stSidebar"] { background: #ffffff; border-right: 1px solid #e2e8f0; padding: 1rem; }
h1 { color: #4f46e5 !important; font-weight: 700; font-size: 3rem !important; }

.stChatMessage {
    border-radius: 16px !important;
    padding: 1.5rem !important;
    margin: 0.5rem 0;
    box-shadow: 0 2px 10px rgba(0,0,0,0.05);
}
.stChatMessage.user {
    background: #f8fafc !important;
    border-left: 4px solid #4f46e5 !important;
}
.stChatMessage.assistant {
    background: #ffffff !important;
    border-left: 4px solid #10b981 !important;
}

.stChatInput input {
    border-radius: 16px !important;
    border: 2px solid #e2e8f0 !important;
    padding: 14px 20px !important;
    font-size: 16px;
}
.stChatInput input:focus {
    border-color: #4f46e5 !important;
    box-shadow: 0 0 0 3px rgba(79,70,229,0.1) !important;
}
</style>
""", unsafe_allow_html=True)

# ─── Header ──────────────────────────────
st.markdown("""
<div style='text-align:center; padding:2rem; background:white; border-radius:20px; box-shadow:0 20px 60px rgba(0,0,0,0.1);'>
    <div style='font-size:4rem;'>🌙</div>
    <h1>Hymorph Dream AI Pro</h1>
    <p style='color:#64748b; font-size:1.2rem;'>
        Interpréteur de rêves intelligent et conversationnel
    </p>
</div>
""", unsafe_allow_html=True)

# ─── Sidebar ──────────────────────────────
with st.sidebar:
    st.markdown("### 🔧 Actions")
    
    if st.button("🗑️ Nouveau Chat", use_container_width=True):
        st.session_state.messages = []
        st.rerun()

    st.markdown("---")
    st.caption("AI Dream Interpreter")

# ─── Session State ──────────────────────────────
if "messages" not in st.session_state:
    st.session_state.messages = []

# ─── Display Messages ──────────────────────────────
for message in st.session_state.messages:
    with st.chat_message(message["role"]):
        st.markdown(message["content"])

# ─── Input ──────────────────────────────
user_input = st.chat_input("Décris ton rêve ou pose une question...")

if user_input:
    # USER
    st.session_state.messages.append({"role": "user", "content": user_input})
    with st.chat_message("user"):
        st.markdown(user_input)

    # ASSISTANT
    with st.chat_message("assistant"):
        with st.spinner("Analyse en cours... 🔮"):

            # Langue
            try:
                lang = detect(user_input)
            except:
                lang = "fr"

            # Contexte RAG
            context = retrieve_relevant_context(user_input)

            # Historique limité (important performance)
            history = st.session_state.messages[-5:]

            # PROMPT INTELLIGENT
            prompt = f"""
Tu es Dr Morph, expert en interprétation des rêves. 

RÊVE / QUESTION INITIALE: {user_input}
CONTEXTE: {context}
HISTORIQUE DE CONVERSATION: {history}

OBJECTIF:
- Fournir une interprétation naturelle, intelligente et personnalisée
- Maintenir cohérence avec le rêve initial et les réponses précédentes
- Répondre aux questions de suivi en profondeur, en lien avec le rêve et le contexte

RÈGLES:
- Adapte-toi au contexte utilisateur
- Si une personne est déjà pratiquante → parle de stabilité, élévation et guidance
- Ne jamais être générique, éviter les répétitions et les listes
- Relie toujours les questions de suivi aux émotions, relations et symboles du rêve initial
- Rends les réponses conversationnelles, fluides, humaines et rassurantes
- Mets l’accent sur l’interprétation personnelle et subtile, même pour les questions de suivi

STYLE:
Humain, profond, empathique, conversationnel

LONGUEUR:
5 à 7 lignes maximum
"""

            try:
                response = ollama.generate(
                    model="mistral",
                    prompt=prompt,
                    options={"temperature": 0.7}
                )["response"]
            except Exception as e:
                response = f"Erreur Ollama : {str(e)}"

            st.markdown(response)

            st.session_state.messages.append({
                "role": "assistant",
                "content": response
            })

    st.rerun()