import pandas as pd
import numpy as np
import matplotlib.pyplot as plt
from scipy import signal

# ==========================================
# 0. PERSIAPAN: FUNGSI DAN DATA
# ==========================================

# MASUKKAN KOEFISIEN HASIL HITUNGAN TRANSFORMASI BILINEAR-MU DI SINI!
# b = Pembilang (Numerator / Input), a = Penyebut (Denominator / Output)
b = [0.05, 0.10, 0.05]  # Contoh: [b0, b1, b2]
a = [1.0, -1.20, 0.40]  # Contoh: [1, a1, a2] -> a0 SELALU bernilai 1 di rumus standar

def digital_lowpass_filter(input_signal):
    """Realisasi Difference Equation untuk Filter IIR Orde 2"""
    y = np.zeros(len(input_signal))
    for n in range(len(input_signal)):
        x_n = input_signal[n]
        x_n1 = input_signal[n-1] if (n-1) >= 0 else 0
        x_n2 = input_signal[n-2] if (n-2) >= 0 else 0
        
        y_n1 = y[n-1] if (n-1) >= 0 else 0
        y_n2 = y[n-2] if (n-2) >= 0 else 0
        
        # Operasi MAC (Multiply-Accumulate)
        y[n] = (b[0]*x_n) + (b[1]*x_n1) + (b[2]*x_n2) - (a[1]*y_n1) - (a[2]*y_n2)
    return y

# Membaca data CSV dan membersihkan nama kolom
print("Membaca data MIT-BIH...")
df = pd.read_csv('100.csv')
df.columns = df.columns.str.replace("'", "").str.replace(" ", "")

sinyal_kotor = df['MLII'].values 
nomor_sampel = df['sample#'].values

# Tentukan rentang visualisasi (Ambil 3-4 detik agar bentuk P-QRS-T terlihat)
batas_awal = 1000
batas_akhir = 2500

# ==========================================
# GRAFIK 1: ANALISIS SINYAL ASLI
# ==========================================
print("Menampilkan Grafik 1: Sinyal Asli (Close jendela grafik untuk lanjut...)")
plt.figure(figsize=(12, 5))
plt.plot(nomor_sampel[batas_awal:batas_akhir], sinyal_kotor[batas_awal:batas_akhir], 
         label='Sinyal Raw ECG (MIT-BIH MLII)', color='gray')
plt.title('Tahap 1: Sinyal Jantung Asli (Mengandung Noise High-Frequency)')
plt.xlabel('Nomor Sampel')
plt.ylabel('Amplitudo (mV)')
plt.legend()
plt.grid(True)
plt.tight_layout()
plt.show() # Program akan berhenti di sini sampai kamu menutup grafiknya

# ==========================================
# GRAFIK 2: BUKTI TEORI (RESPONS FREKUENSI)
# ==========================================
print("Menampilkan Grafik 2: Respons Frekuensi (Close jendela grafik untuk lanjut...)")
# Menghitung respons frekuensi dari koefisien b dan a
w, h = signal.freqz(b, a, worN=8000)

plt.figure(figsize=(10, 5))
plt.plot(w / np.pi, 20 * np.log10(abs(h)), 'blue', linewidth=2)
plt.title('Tahap 2: Respons Frekuensi Filter Digital (Bode Plot)')
plt.ylabel('Amplitude [dB]')
plt.xlabel('Normalized Frequency (x $\pi$ rad/sample)')
plt.axhline(y=-3, color='red', linestyle='--', label='-3 dB Cut-off Point')
plt.fill_between(w / np.pi, 20 * np.log10(abs(h)), -80, alpha=0.1, color='blue') # Efek arsiran
plt.ylim([-80, 5])
plt.legend()
plt.grid(True)
plt.tight_layout()
plt.show()

# ==========================================
# GRAFIK 3: HASIL EKSPERIMEN (RAW VS FILTERED)
# ==========================================
print("Memproses Filter untuk seluruh 65.000 data. Mohon tunggu...")
sinyal_bersih = digital_lowpass_filter(sinyal_kotor)

print("Menampilkan Grafik 3: Hasil Eksperimen")
plt.figure(figsize=(12, 5))
# Plot numpuk untuk membandingkan
plt.plot(nomor_sampel[batas_awal:batas_akhir], sinyal_kotor[batas_awal:batas_akhir], 
         label='Sebelum Filter (Kotor)', color='gray', alpha=0.4, linewidth=1.5)
plt.plot(nomor_sampel[batas_awal:batas_akhir], sinyal_bersih[batas_awal:batas_akhir], 
         label='Sesudah Filter (Bersih)', color='red', linewidth=2)

plt.title('Tahap 3: Uji Eksperimental Pemfilteran Sinyal ECG')
plt.xlabel('Nomor Sampel')
plt.ylabel('Amplitudo (mV)')
plt.legend()
plt.grid(True)
plt.tight_layout()
plt.show()

print("Selesai! Laporan siap disusun.")