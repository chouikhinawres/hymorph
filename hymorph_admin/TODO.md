# Séparation User/Admin - Suppression Liens

**Status: Plan & Implémentation**

**✅ Info gathered:**
- `dream_app.py`: Sidebar → lien `[📚 Knowledge Base](http://localhost:8501)` ← **À supprimer** (user interface)
- `main.py`: Sidebar → lien Dream App ← Correct (admin → user)

**Plan d'action:**
1. **Supprimer** lien KB de `dream_app.py` sidebar 
2. Main.py inchangé (admin peut accéder user app)

**Files à modifier:** `app/dream_app.py`

**✅ TERMINÉ:** Lien KB supprimé de dream_app.py sidebar.

**Résumé:**
- dream_app.py → Interface USER pure (chat uniquement)
- main.py → Interface ADMIN KB (lien vers user OK)

**Lancer user app:** `streamlit run app/dream_app.py`
