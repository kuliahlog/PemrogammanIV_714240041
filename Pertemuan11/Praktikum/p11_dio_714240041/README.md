# Praktikum 11 — REST API dengan Dio

Jalankan perintah berikut dari folder `Pertemuan11/Praktikum/p11_dio_714240041`. Isi variabel `REQRES_API_KEY` dengan kunci latihan yang tercantum di modul, atau dengan kunci ReqRes milik sendiri.

```bash
flutter pub get
flutter run --dart-define=REQRES_API_KEY="$REQRES_API_KEY"
```

Untuk Chrome, tambahkan `-d chrome`. Gunakan emulator atau perangkat Android jika memilih menjalankan aplikasi versi mobile.

- **GET** menampilkan JSON mentah dari `GET /users`.
- **POST** mengirim Name dan Job ke `/users` dan menampilkan kartu biru.
- **PUT** mengirim Name dan Job ke `/users/3` dan menampilkan Name, Job, serta `updatedAt` di bagian Result.
- **DELETE** mengirim request ke `/users/4` dan menampilkan pesan sukses jika statusnya `204`.
- **Model Class User Example** menampilkan nama, email, dan avatar dari daftar pengguna.
- **Reset** mengembalikan Result ke `-` dan mengosongkan daftar pengguna.

Endpoint `/users` di ReqRes memakai data latihan: POST, PUT, dan DELETE tidak mengubah daftar pengguna yang dikembalikan GET.
