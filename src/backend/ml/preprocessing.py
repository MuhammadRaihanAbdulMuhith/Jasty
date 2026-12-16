import re

STOPWORDS = set("""
yang dan di ke dari untuk dengan pada saya aku sudah sejak sedang ini itu atau juga karena ada
ya dok dokter dr halo hai alo selamat pagi siang sore malam tolong mohon tanya mau ingin bisa
apakah apa bagaimana kenapa mengapa kah lah nya pun oleh akan agar supaya seperti sebagai
adalah ialah yaitu yakni dalam saat ketika jika bila namun tetapi tapi lalu kemudian setelah
sebelum masih sangat agak cukup lebih kira kali sekali banyak sedikit mungkin harus perlu
usia tahun laki perempuan wanita pria penjelasannya terima kasih mas mbak kak
""".split())


def bersihkan_teks(teks: str) -> str:
    teks = str(teks).lower()
    teks = re.sub(r"[^a-z\s]", " ", teks)          # buang angka & tanda baca
    token = [t for t in teks.split() if len(t) > 2 and t not in STOPWORDS]
    return " ".join(token)