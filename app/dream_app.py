import streamlit as st
import ollama
from utils import retrieve_hybrid

st.set_page_config(page_title="Dream AI", layout="centered")

st.title("🔮 AI Dream Interpreter")

dream_input = st.text_area("Describe your dream:", height=150)

if st.button("Analyze"):
    if not dream_input.strip():
        st.error("Please enter a dream.")
    else:
        with st.spinner("Analyzing..."):

            # 🔥 RAG
            context = retrieve_hybrid(dream_input)

            prompt = f"""
You are a professional dream interpreter.

Use the context if relevant.
If not, use your own reasoning.

Context:
{context}

Dream:
{dream_input}

Give a short, clear symbolic interpretation.
"""

            try:
                response = ollama.chat(
                    model="mistral",
                    messages=[{"role": "user", "content": prompt}]
                )

                st.subheader("Interpretation")
                st.write(response["message"]["content"])

            except Exception as e:
                st.error(f"Error: {e}")