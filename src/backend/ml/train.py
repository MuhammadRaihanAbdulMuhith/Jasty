import collections as C
import json
from pathlib import Path
import re

import joblib
import numpy as np
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics import accuracy_score, classification_report, f1_score
from sklearn.model_selection import StratifiedKFold, cross_val_predict, train_test_split
from sklearn.pipeline import Pipeline
from sklearn.svm import LinearSVC

from preprocessing import bersihkan_teks

# Dataset: id_medical_ner.json (pertanyaan Alodokter, anotasi NER).
# Kategori keluhan diturunkan dari anotasi "PENYAKIT" pada dataset. Hanya penyakit dengan
# >= MIN_DOK dokumen yang dipakai; nama penyakit DISAMARKAN dari teks agar model belajar dari gejala.
MIN_DOK = 10
SINONIM = {"wasir": "ambeien", "tekanan darah tinggi": "hipertensi", "kolesterol": "kolesterol tinggi"}

BASE_DIR = Path(__file__).resolve().parent
DATASET_PATH = BASE_DIR / "id_medical_ner.json"


def norm(s):
    return re.sub(r"\s+", " ", s.lower().strip())


def kanon(s):
    return SINONIM.get(norm(s), norm(s))


def skor_2d(skor_raw, n_kelas):
    arr = np.asarray(skor_raw)
    if arr.ndim == 1:
        if n_kelas == 2:
            return np.column_stack([-arr, arr])
        return arr.reshape(-1, 1)
    return arr


if not DATASET_PATH.exists():
    raise FileNotFoundError(
        f"Dataset tidak ditemukan di '{DATASET_PATH}'. "
        "Pastikan file id_medical_ner.json sudah diletakkan di folder ml/ atau sesuaikan DATASET_PATH."
    )

with DATASET_PATH.open("r", encoding="utf-8") as f:
    data = json.load(f)

frek = C.Counter()
for r in data:
    for t in {kanon(a["token"]) for a in r["annotations"] if a["label"] == "PENYAKIT"}:
        frek[t] += 1
kategori = {k for k, v in frek.items() if v >= MIN_DOK}

X, y, terlihat = [], [], set()
for r in data:
    ds = [a for a in r["annotations"] if a["label"] == "PENYAKIT" and kanon(a["token"]) in kategori]
    if not ds or r["text"] in terlihat:
        continue
    terlihat.add(r["text"])
    teks = r["text"]
    for a in r["annotations"]:
        if a["label"] == "PENYAKIT":
            teks = re.sub(re.escape(a["token"]), " ", teks, flags=re.I)
    X.append(teks)
    y.append(kanon(ds[0]["token"]))

print("Jumlah data:", len(X), "| kategori:", len(set(y)))
print(C.Counter(y).most_common())


def buat_model():
    return Pipeline([
        ("tfidf", TfidfVectorizer(preprocessor=bersihkan_teks, ngram_range=(1, 1), sublinear_tf=True)),
        ("svm", LinearSVC(C=1.0, class_weight="balanced")),
    ])


# Evaluasi 1: data latih 80% / data uji 20%
X_latih, X_uji, y_latih, y_uji = train_test_split(X, y, test_size=0.2, random_state=42, stratify=y)
m = buat_model().fit(X_latih, y_latih)
pred = m.predict(X_uji)
laporan = classification_report(y_uji, pred, zero_division=0)
acc = accuracy_score(y_uji, pred)

# Evaluasi 2: 5-fold cross validation (lebih stabil karena datanya sedikit)
cv = StratifiedKFold(5, shuffle=True, random_state=42)
skor_raw = cross_val_predict(buat_model(), X, y, cv=cv, method="decision_function")
kelas = np.array(sorted(set(y)))
skor = skor_2d(skor_raw, len(kelas))
pred_cv = kelas[skor.argmax(axis=1)]
acc_cv = accuracy_score(y, pred_cv)
f1_cv = f1_score(y, pred_cv, average="macro")

# Ambang penolakan: skor tertinggi minimal sebesar ini agar hasil ditampilkan
tabel = ["Ambang skor | cakupan | akurasi pada yang diterima"]
terbaik = None
for th in (-0.5, -0.4, -0.3, -0.2, -0.1, 0.0):
    ok = skor.max(axis=1) >= th
    if ok.sum() == 0:
        continue
    a = accuracy_score(np.array(y)[ok], pred_cv[ok])
    tabel.append("%+.1f | %.0f%% | %.1f%%" % (th, 100 * ok.mean(), 100 * a))
    if terbaik is None and a >= 0.75 and ok.mean() >= 0.5:
        terbaik = th
if terbaik is None:
    terbaik = -0.3
ringkas = "\n".join([
    "Hold-out 80/20 -> accuracy: %.4f (n uji = %d)" % (acc, len(y_uji)),
    "5-fold CV      -> accuracy: %.4f | macro-F1: %.4f" % (acc_cv, f1_cv),
    "", *tabel, "", "Ambang dipakai aplikasi: %+.1f" % terbaik, "", "Laporan hold-out:", laporan,
])
print(ringkas)
(BASE_DIR / "evaluasi.txt").write_text(ringkas, encoding="utf-8")

# Model final: dilatih dengan seluruh data
final = buat_model().fit(X, y)
joblib.dump({"model": final, "ambang": float(terbaik)}, BASE_DIR / "model_svm.joblib")
print("Model disimpan: model_svm.joblib")