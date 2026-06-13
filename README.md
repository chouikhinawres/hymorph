# Hymorph-LLM-Dream-Analysis

## Description
Hymorph is a generative AI application for automatic dream interpretation. It combines **Streamlit**, a **Large Language Model (LLM) via Ollama**, and a **RAG (Retrieval-Augmented Generation)** approach to analyse dream text.

The application includes two main interfaces:
1. **Admin / Book Interface** — upload and manage documents used to enrich the model's interpretations.
2. **User Interface** — enter a dream description  and receive an AI-generated interpretation, enriched by the uploaded documents.

## Architecture
Admin (upload book) → RAG → LLM → Streamlit → Output

User  (dream input) → Streamlit → LLM (+ RAG) → Output
- **User** — enters dream description in Streamlit
- **Admin** — uploads books to enrich the model
- **Streamlit** — web interface handling input/output
- **Ollama** — API communicating with the LLM
- **LLM** — generative model analysing text and producing interpretations
- **Output** — interpretation returned to the user

## Tech Stack
- Python
- Streamlit
- Ollama (LLM API)
- RAG (Retrieval-Augmented Generation)
- NLP pipeline

## Installation

1. Clone the repository:
   git clone https://github.com/chouikhinawres/Hymorph-LLM-Dream-Analysis.git

2. Install dependencies:
   pip install -r requirements.txt

3. Run the application:
   Admin interface:
   streamlit run app/main.py

   User interface:
   streamlit run app/dream_app.py

## Author
Nawres Mechergui — Data Scientist & Full-Stack Developer
nawresmechergui019@gmail.com
github.com/chouikhinawres





streamlit run app/dream_app.py

