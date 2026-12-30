# Modul 9 — AIoT Peringatan Dini Bencana dengan Hive

Fitur project:

- menyimpan riwayat pembacaan sensor menggunakan Hive;
- menyimpan ambang Waspada dan Siaga menggunakan SharedPreferences;
- menampilkan riwayat terbaru;
- mengoreksi dan menghapus pembacaan;
- mengubah ambang batas pada halaman Pengaturan;
- mempertahankan data setelah aplikasi dibuka kembali.

```bash
flutter create .
flutter pub get
flutter run
flutter build apk --release
```

Screenshot yang diperlukan: dashboard, riwayat, hasil edit, hasil hapus, halaman pengaturan ambang batas, dan riwayat setelah aplikasi dibuka ulang.

## Praktikum di Chrome

Jalankan `flutter pub get`, lalu `flutter run -d chrome`.
Masukkan pembacaan asli melalui **Tambah Data**. Dashboard menampilkan lima
pembacaan terakhir dan status tertinggi dari data terbaru setiap jenis sensor.
Gunakan ikon jam untuk membuka riwayat. Ikon pensil mengoreksi data tanpa
mengubah waktu pembacaan. Ikon tempat sampah atau geser ke kiri membuka
konfirmasi hapus. Ikon pengaturan membuka ambang ketiga jenis sensor.
Ambang Siaga harus lebih besar dari Waspada. Nilai yang sama dengan ambang
sudah masuk ke status tersebut.

Untuk bukti persistensi, sisakan minimal satu pembacaan. Muat ulang halaman
di Chrome dan buka Riwayat. Untuk menutup dan membuka kembali tab, gunakan
profil Chrome serta alamat dan port yang sama. Flutter dapat membuat profil
sementara dan port berbeda setiap kali dijalankan. Untuk praktikum lintas
sesi, jalankan `flutter run -d web-server --web-port=8080` sejak awal dan
buka http://localhost:8080 di profil Chrome biasa yang sama.

Verifikasi kode dengan `flutter analyze` dan `flutter test --platform chrome`.
Pengujian otomatis memakai penyimpanan browser pengujian terpisah.
