import json
import os
import sys

import joblib

import preprocessing  # noqa: F401  (diperlukan agar model bisa di-load)

MIN_ISTILAH = 2  # minimal istilah teks yang dikenali kosakata model

sys.stdin.reconfigure(encoding="utf-8")
path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "model_svm.joblib")
teks = sys.stdin.read().strip()

if not teks or not os.path.exists(path):
    sys.exit(1)

paket = joblib.load(path)
model, ambang = paket["model"], paket["ambang"]

vektor = model.named_steps["tfidf"].transform([teks])
skor = model.decision_function([teks])[0]

# Tolak (kategori null) bila teks tidak mengandung cukup istilah dikenali atau skor terlalu rendah
if vektor.nnz < MIN_ISTILAH or skor.max() < ambang:
    print(json.dumps({"kategori": None}))
else:
    print(json.dumps({"kategori": str(model.classes_[skor.argmax()]).title()}))