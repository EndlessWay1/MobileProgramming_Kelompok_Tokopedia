# Implementasi Aplikasi Tokopedia

## Dalam Proyek UAS ini, terdapat 2 folder utama, yaitu:
- Backend = berisi server dan simpanan data seeder 
- Flutter = berisi tampilan halaman aplikasi

## Implementasi ini ada menggunakan fitur chatbot atau chat dengan penjual, oleh karena itu, agar chatbotnya dapat bekerja, dapat melihat langkah-langkah berikut:
- Buat file baru bernama ```secrets.dart``` pada direktori ```Flutter/lib/core```
- Isi file ```secrets.dart``` dengan code dibawah ini:
```
class Secrets {
  static const String geminiApiKey = 'GET_YOUR_API_KEY';
}
```
- Ganti teks GET_YOUR_API_KEY dengan API key mu yang dapat dibuat di aistudio.google

## Cara run aplikasi
- Lakukan ```git clone https://github.com/Monicaa21/MobileProgramming_Kelompok_Tokopedia``` pada terminal anda
- Masuk ke dalam folder Flutter dengan...
```
cd aplikasi_tokped
cd Flutter
```
- Sambungkan proyek ini dengan emulator
- Jika emulator dapat terconnect dengan baik, dapat langsung jalankan aplikasi dengan perintah ```flutter run```