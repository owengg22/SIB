import pandas as pd
import matplotlib.pyplot as plt

# 1. Membaca file CSV
df = pd.read_csv('100.csv')

# --- TAMBAHAN FIX ERROR ---
# Fungsi ini akan secara otomatis memperbaiki nama kolom:
# 1. Menghapus tanda petik tunggal (')
# 2. Menghapus spasi di manapun posisinya
df.columns = df.columns.str.replace("'", "").str.replace(" ", "")
# --------------------------

# Setelah dibersihkan, nama kolom yang tadinya "'sample #'" 
# kini akan berubah secara pasti menjadi "sample#"

# 2. Mengambil subset data untuk divisualisasikan (misal 1000 baris pertama)
n_samples = 100000
subset = df.head(n_samples)

# 3. Membuat Plot / Grafik
plt.figure(figsize=(12, 5))

# Plot garis untuk MLII
# PANGGIL DENGAN NAMA KOLOM BARU YANG SUDAH BERSIH DARI SPASI
plt.plot(subset['sample#'], subset['MLII'], label='Lead MLII', color='blue', linewidth=1.5)

# Plot garis untuk V5
plt.plot(subset['sample#'], subset['V5'], label='Lead V5', color='orange', alpha=0.7, linewidth=1.5)

# 4. Merapikan tampilan grafik
plt.title('Cuplikan Sinyal ECG (1000 Sampel Pertama)')
plt.xlabel('Nomor Sampel')
plt.ylabel('Amplitudo (mV / ADC units)')
plt.legend()
plt.grid(True)

# Tampilkan grafik
plt.show()