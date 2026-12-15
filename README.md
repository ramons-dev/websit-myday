# My Day — To-do & Produktivitas (Flutter + Node.js + PostgreSQL)

```
todo_app/
├── backend/        API Express + PostgreSQL (JWT)
├── flutter_app/    Kode Flutter (lib/ + pubspec.yaml)
└── render.yaml     Blueprint deploy ke Render
```

## Menjalankan aplikasi secara lokal

XAMPP tidak menjalankan Flutter. Flutter dipakai untuk aplikasi Android dan web;
backend dijalankan terpisah dengan Node.js.

### 1. Siapkan platform Flutter (sekali saja)

Pasang Flutter SDK dan Android Studio (untuk Android), lalu buka PowerShell di
folder `flutter_app`:

```powershell
cd C:\path\to\todo_app\flutter_app
flutter doctor
flutter create . --project-name my_day_app --org com.example
flutter pub get
```

Perintah `flutter create .` membuat folder platform yang belum ada seperti
`android/` dan `web/`. Jika hanya ingin web, jalankan
`flutter create . --platforms web --project-name my_day_app --org com.example`.

### 2. Database dan backend

Buat database PostgreSQL (misalnya di Neon atau Supabase), lalu jalankan isi
`backend/schema.sql` pada SQL Editor database. Untuk menjalankan backend lokal,
buka PowerShell lain:

```powershell
cd C:\path\to\todo_app\backend
Copy-Item .env.example .env
```

Edit `backend/.env`, isi `DATABASE_URL` dengan connection string database dan
`JWT_SECRET` dengan string acak panjang. Setelah itu:

```powershell
npm install
npm run dev
```

Backend tersedia di `http://localhost:3000/health`.

### 3. Jalankan Flutter

Di terminal Flutter:

```powershell
flutter devices
flutter run -d chrome
```

Untuk Android Emulator, jalankan `flutter run` setelah emulator aktif. Nilai
default API adalah `http://10.0.2.2:3000` untuk emulator Android dan
`http://localhost:3000` untuk web. Perangkat Android fisik harus memakai alamat
IP lokal komputer atau URL backend HTTPS melalui `--dart-define=API_URL=...`.
Untuk mengakses backend lokal melalui HTTP dari Android Emulator, izinkan
cleartext traffic hanya di `android/app/src/debug/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application android:usesCleartextTraffic="true" />
</manifest>
```

Jangan aktifkan cleartext traffic untuk rilis; gunakan API HTTPS.

## Hosting gratis

Hosting memerlukan akun GitHub, Firebase, Render, dan penyedia PostgreSQL.
Jangan unggah file `backend/.env` atau kredensial database ke GitHub.

### 1. Database PostgreSQL

Buat database gratis di Neon atau Supabase dan salin connection string
`DATABASE_URL`. Jalankan `backend/schema.sql` melalui SQL Editor penyedia database.

### 2. Backend API di Render

Push folder proyek ini ke repository GitHub. Di Render, buat **Blueprint** dari
repository tersebut dan pilih `render.yaml` di root `todo_app`. Isi environment
variable `DATABASE_URL` dengan connection string database; `JWT_SECRET` dibuat
oleh Blueprint. Tunggu deploy selesai dan uji
`https://<nama-service>.onrender.com/health` — respons seharusnya
`{"ok":true}`. Instance gratis dapat tidur saat tidak digunakan, sehingga
permintaan pertama mungkin lambat.

### 3. Aplikasi web di Firebase Hosting

Pasang Firebase CLI (`npm install -g firebase-tools`), buat Firebase project,
lalu dari root `todo_app`:

```powershell
firebase login
firebase use --add
cd flutter_app
flutter create . --platforms web --project-name my_day_app --org com.example
flutter pub get
flutter build web --release --dart-define=API_URL=https://<nama-service>.onrender.com
cd ..
firebase deploy --only hosting
```

Saat `firebase use --add`, pilih project Firebase yang baru dibuat. Hosting
diatur oleh `firebase.json` dan menyajikan `flutter_app/build/web`.

### 4. Aplikasi Android

Di folder `flutter_app`, build APK dengan URL backend Render:

```powershell
flutter build apk --release --dart-define=API_URL=https://<nama-service>.onrender.com
```

APK siap dibagikan berada di
`build/app/outputs/flutter-apk/app-release.apk`. Untuk instal melalui USB,
aktifkan USB debugging lalu jalankan `flutter install`.

Google Play Store bukan hosting gratis (memerlukan biaya pendaftaran developer).
APK dapat dibagikan langsung atau melalui halaman Releases repository GitHub.

## Endpoint
POST /auth/register · POST /auth/login · GET/POST /tasks · PATCH/DELETE /tasks/:id ·
GET/POST /projects · DELETE /projects/:id · GET /stats
