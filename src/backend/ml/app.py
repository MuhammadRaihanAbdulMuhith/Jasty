import re
import mysql.connector
from fastapi import FastAPI
from pydantic import BaseModel
from Sastrawi.Stemmer.StemmerFactory import StemmerFactory
from Sastrawi.StopWordRemover.StopWordRemoverFactory import StopWordRemoverFactory
from sklearn.feature_extraction.text import CountVectorizer
from sklearn.naive_bayes import MultinomialNB

app = FastAPI(title="JASTY NLP & Multinomial Naive Bayes Service")

# 1. Inisialisasi Komponen NLP Bahasa Indonesia (PySastrawi)
stemmer = StemmerFactory().create_stemmer()
stopword_remover = StopWordRemoverFactory().create_stop_word_remover()

def preprocess_text(text: str) -> str:
    # Case folding & cleansing
    text = text.lower().strip()
    text = re.sub(r"[^a-z0-9\s]", " ", text)
    text = re.sub(r"\s+", " ", text).strip()
    # Stopword removal & stemming
    text = stopword_remover.remove(text)
    text = stemmer.stem(text)
    return text

# 2. Muat Dataset Latih dari Tabel intents MySQL & Latih Model MNB
def load_and_train_mnb():
    conn = mysql.connector.connect(
        host="127.0.0.1",
        user="root",
        password="",
        database="jasty_db" # sesuaikan dengan DB_DATABASE di .env Laravel Anda
    )
    cursor = conn.cursor(dictionary=True)
    cursor.execute("SELECT kode_intent, nama_layanan, keywords FROM intents")
    rows = cursor.fetchall()
    cursor.close()
    conn.close()

    corpus, labels = [], []
    for row in rows:
        kode = row["kode_intent"]
        # Gabungkan nama layanan & daftar keyword sebagai variasi kalimat latih
        samples = [row["nama_layanan"]] + [
            kw.strip() for kw in (row["keywords"] or "").split(",") if kw.strip()
        ]
        for s in samples:
            clean = preprocess_text(s)
            if clean:
                corpus.append(clean)
                labels.append(kode)

    vectorizer = CountVectorizer()
    X = vectorizer.fit_transform(corpus)
    model = MultinomialNB(alpha=1.0)  # Laplace smoothing alpha = 1
    model.fit(X, labels)
    return vectorizer, model

vectorizer, mnb_model = load_and_train_mnb()

class ChatRequest(BaseModel):
    pesan: str

@app.post("/predict")
def predict_intent(req: ChatRequest):
    clean_text = preprocess_text(req.pesan)
    if not clean_text:
        return {"intent": "FALLBACK", "confidence_score": 0.0, "status_respon": "FALLBACK"}

    vec = vectorizer.transform([clean_text])
    probs = mnb_model.predict_proba(vec)[0]
    best_idx = probs.argmax()
    confidence = round(float(probs[best_idx]), 4)
    predicted_intent = str(mnb_model.classes_[best_idx])

    if confidence >= 0.70:
        return {
            "intent": predicted_intent,
            "confidence_score": confidence,
            "status_respon": "SUCCESS",
        }
    return {
        "intent": "FALLBACK",
        "confidence_score": confidence,
        "status_respon": "FALLBACK",
    }

@app.post("/retrain")
def retrain_model():
    global vectorizer, mnb_model
    vectorizer, mnb_model = load_and_train_mnb()
    return {"status": "retrained"}