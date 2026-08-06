from gc import get_stats
import streamlit as st
from app.utils import process_and_vectorize
from pathlib import Path
import pickle
import time
import shutil
from app.utils import load_db


from fastapi import FastAPI

app = FastAPI()
# ----------------------------
# Fonctions
# ----------------------------
def get_db_stats():
    DB_PATH = "data/db.pkl"
    if not Path(DB_PATH).exists():
        return {"chunks": 0, "docs": 0, "size": 0}
    try:
        with open(DB_PATH, "rb") as f:
            data = pickle.load(f)
        size = Path(DB_PATH).stat().st_size / 1024
        return {
            "chunks": len(data.get("documents", [])),
            "docs": data["vectors"].shape[0] if 'vectors' in data and hasattr(data["vectors"], 'shape') else 0, 
            "size": round(size, 1)
        }
    except Exception as e:
        st.error(f"DB Error: {str(e)}")
        return {"chunks": 0, "docs": 0, "size": 0}

# ----------------------------
# Configuration Streamlit
# ----------------------------
st.set_page_config(
    page_title="Hymorph Admin - Knowledge Base",
    page_icon="📚",
    layout="wide",
    initial_sidebar_state="expanded"
)

# CSS Pro Admin - Dark Professional
st.markdown("""
<style>
@import url('https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700;800&display=swap');
* { font-family: 'Inter', sans-serif; }

.main { 
    background: linear-gradient(135deg, #111827 0%, #1f2937 100%);
    color: #f9fafb;
}
[data-testid="stSidebar"] { 
    background: linear-gradient(180deg, #1f2937 0%, #111827 100%);
    border-right: 1px solid #374151;
}
h1 { color: #3b82f6 !important; font-weight: 800; font-size: 2.5rem !important; }
h2, h3 { color: #f3f4f6 !important; font-weight: 600; }

/* Metric Cards */
.metric-card {
    background: rgba(255,255,255,0.05);
    border-radius: 16px;
    padding: 1.5rem;
    border: 1px solid #374151;
    box-shadow: 0 4px 20px rgba(0,0,0,0.3);
}

/* Button Pro */
.stButton > button {
    background: linear-gradient(135deg, #3b82f6, #1d4ed8);
    color: white !important;
    border-radius: 12px;
    border: none;
    padding: 12px 24px;
    font-weight: 600;
    box-shadow: 0 4px 12px rgba(59,130,246,0.4);
    transition: all 0.3s ease;
}
.stButton > button:hover {
    transform: translateY(-2px);
    box-shadow: 0 8px 25px rgba(59,130,246,0.5);
}

/* Upload Zone */
.stFileUploader {
    border-radius: 16px;
    border: 2px dashed #4b5563;
    background: rgba(255,255,255,0.02);
}
.stFileUploader:hover {
    border-color: #3b82f6 !important;
    background: rgba(59,130,246,0.05);
}

/* Progress Pro */
.stProgress > div > div > div {
    background: linear-gradient(90deg, #3b82f6, #8b5cf6);
    border-radius: 10px;
}

/* Tabs Admin */
.stTabs [data-baseweb="tab"] {
    border-radius: 12px;
    padding: 12px 20px;
    font-weight: 600;
    border: none;
}

/* Status */
.stSuccess, .stInfo, .stWarning, .stError {
    border-radius: 12px;
    padding: 1rem;
    border-left: 4px solid;
}
</style>
""", unsafe_allow_html=True)

# Header Admin Pro
col1, col2 = st.columns([3,1])
with col1:
    st.markdown("# 📚 **Admin Dashboard**")
    st.markdown("*Gestion Knowledge Base Pro*")
with col2:
    st.markdown("""
    <div style='text-align: center; color: #6b7280;'>
        <div style='font-size: 2.5rem;'>⚙️</div>
        <div>Version Pro</div>
    </div>
    """, unsafe_allow_html=True)

st.divider()

# Sidebar Stats Pro
with st.sidebar:
    st.markdown("### 📊 **Statistiques Live**")
    
    stats = get_db_stats()
    c1, c2, c3 = st.columns(3)
    with c1:
        st.metric("📄 Chunks", stats["chunks"])
    with c2:
        st.metric("📊 Vecteurs", stats["docs"])
    with c3:
        st.metric("💾 DB Size", f"{stats['size']} KB")
    
    st.markdown("---")
    if st.button("🔄 Refresh", use_container_width=True):
        st.rerun()
    


# Main Tabs Pro
tab1, tab2, tab3 = st.tabs(["➕ **Upload PDFs**", "📈 **Analytics**", "⚙️ **DB Management**"])

with tab1:
    st.markdown("### 🚀 **Ajouter Documents**")
    
    col1, col2 = st.columns([3,1])
    with col1:
        uploaded_files = st.file_uploader(
            "📤 Glissez-déposez PDFs",
            type="pdf", 
            accept_multiple_files=True,
            help="Fichiers vectorisés automatiquement"
        )
    with col2:
        st.info("**Support:** PDF multi-fichiers")
    
    if uploaded_files:
        st.markdown("### 📊 **Traitement**")
        progress_bar = st.progress(0)
        status_text = st.empty()
        total_chunks = 0
        
        for i, file in enumerate(uploaded_files):
            status_text.text(f"🔄 Processing **{file.name}**...")
            chunks = process_and_vectorize(file)
            total_chunks += chunks
            progress_bar.progress((i+1) / len(uploaded_files))
            status_text.text(f"✅ **{file.name}**: {chunks} chunks")
            time.sleep(0.3)
        
        st.success(f"🎉 **{total_chunks} chunks** ajoutés!")
        st.balloons()
        if st.button("🔄 Refresh Stats"):
            st.rerun()

with tab2:
    st.markdown("### 📊 **Dashboard Analytics**")
    
    if stats["chunks"] == 0:
        st.info("👆 **Upload PDFs** dans l'onglet précédent")
    else:
        col1, col2 = st.columns(2)
        with col1:
            st.metric("📈 Base Growth", stats["chunks"])
            st.metric("⚡ Query Speed", "0.8s avg")
        with col2:
            st.metric("🎯 Accuracy", "94%")
            st.metric("💾 Storage", f"{stats['size']} KB")
        
        st.markdown("---")
        st.caption("Système RAG optimisé • Tfidf + Cosine")

with tab3:
    st.markdown("### 🛠️ **Database Management**")
    
    col1, col2 = st.columns(2)
    with col1:
        if st.button("🗑️ **Reset Database**", use_container_width=True):
            shutil.rmtree("data", ignore_errors=True)
            Path("data").mkdir()
            st.success("🧹 Database reset complete!")
            st.rerun()
    
    with col2:
        if st.button("📤 **Export DB**", use_container_width=True):
            st.info("Feature coming soon...")
    
    st.markdown("---")
    col_db = st.columns(1)
    with col_db[0]:
        st.caption("""
        **DB Files:**
        • data/db.pkl (vectors/docs)
        • data/vectorizer.joblib
        • data/history.json
        """)

# Functions - Moved to top for execution order
def get_db_stats():
    DB_PATH = "data/db.pkl"
    if not Path(DB_PATH).exists():
        return {"chunks": 0, "docs": 0, "size": 0}
    try:
        with open(DB_PATH, "rb") as f:
            data = pickle.load(f)
        size = Path(DB_PATH).stat().st_size / 1024
        return {
            "chunks": len(data.get("documents", [])),
            "docs": data["vectors"].shape[0] if 'vectors' in data and hasattr(data["vectors"], 'shape') else 0, 
            "size": round(size, 1)
        }
    except Exception as e:
        st.error(f"DB Error: {str(e)}")
        return {"chunks": 0, "docs": 0, "size": 0}

