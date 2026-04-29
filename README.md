# 🔍 CRIMEXA – AI Powered Crime Scene Investigation App

> Production-grade Flutter + FastAPI forensic platform

---

## 📱 Flutter App Setup

### Prerequisites
- Flutter SDK ≥ 3.2.0
- Dart ≥ 3.2.0
- Android Studio / Xcode
- Firebase project

### 1 – Clone & install
```bash
git clone https://github.com/your-org/crimexa.git
cd crimexa
flutter pub get
```

### 2 – Firebase
```bash
npm install -g firebase-tools
flutterfire configure
```
Place `google-services.json` → `android/app/`  
Place `GoogleService-Info.plist` → `ios/Runner/`

### 3 – Environment
```
# .env (root)
API_BASE_URL=http://localhost:8000/api
```

### 4 – Fonts
Download from Google Fonts and place in `assets/fonts/`:
- Rajdhani (Regular / Medium / Bold)
- Share Tech Mono (Regular)

### 5 – Run
```bash
flutter run
# Release build
flutter build apk --release
flutter build ios --release
```

---

## 🐍 Backend Setup

```bash
cd backend
python -m venv venv
source venv/bin/activate          # Windows: venv\Scripts\activate
pip install -r requirements.txt

# Firebase service account
# Download from Firebase Console → Project Settings → Service Accounts
# Save as backend/serviceAccountKey.json

cp .env.example .env              # fill in values

uvicorn app.main:app --reload
```

### Docker
```bash
cd backend
docker-compose up --build
```

API docs → http://localhost:8000/docs

---

## 📂 Project Structure

```
crimexa/
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── constants/app_constants.dart
│   │   └── theme/app_theme.dart
│   ├── models/models.dart
│   ├── navigation/app_router.dart
│   ├── providers/providers.dart
│   ├── services/
│   │   ├── firebase/firestore_service.dart
│   │   ├── ai/ai_service.dart
│   │   └── report/report_service.dart
│   ├── screens/
│   │   ├── splash/
│   │   ├── auth/
│   │   ├── dashboard/
│   │   ├── upload/
│   │   ├── evidence/
│   │   ├── crime_details/
│   │   ├── ai_analysis/
│   │   ├── reconstruction/
│   │   ├── report/
│   │   └── profile/
│   └── widgets/common/
│
├── backend/
│   ├── app/
│   │   ├── main.py
│   │   ├── config.py
│   │   ├── database.py
│   │   ├── dependencies.py
│   │   ├── routes/          (auth, cases, ai, reconstruction, reports, dashboard)
│   │   ├── ai/              (image_analyzer, text_analyzer, prediction_model, scene_logic)
│   │   └── security/        (jwt_handler, hashing, permissions)
│   ├── requirements.txt
│   ├── Dockerfile
│   └── docker-compose.yml
│
├── assets/
│   ├── fonts/
│   └── images/
└── pubspec.yaml
```

---

## 🔗 API Endpoints

| Method | Route | Description |
|--------|-------|-------------|
| POST | `/api/auth/register` | Register officer |
| POST | `/api/auth/login` | Login + tokens |
| POST | `/api/cases/create` | New case |
| GET  | `/api/cases/all` | List cases |
| GET  | `/api/cases/{id}` | Case detail |
| PUT  | `/api/cases/{id}` | Update case |
| POST | `/api/cases/{id}/upload-scene` | Upload images |
| POST | `/api/evidence/{id}/add` | Add evidence |
| POST | `/api/ai/analyze/{id}` | Run AI analysis |
| GET  | `/api/ai/result/{id}` | Fetch AI result |
| POST | `/api/reconstruction/generate/{id}` | 3D scene data |
| POST | `/api/reports/generate/{id}` | PDF report |
| GET  | `/api/dashboard/stats` | Stats |

---

## 🎨 Theme

| Token | Value |
|-------|-------|
| Background | `#0B1220` |
| Card | `#111827` |
| Accent | `#2563EB` |
| Danger | `#DC2626` |
| Success | `#16A34A` |
| Warning | `#D97706` |

---

## 📦 Key Packages

**Flutter**
- `flutter_riverpod` – State management  
- `go_router` – Navigation  
- `firebase_*` – Auth / Firestore / Storage  
- `flutter_animate` – Animations  
- `image_picker` – Camera / Gallery  
- `pdf` + `printing` – PDF reports  
- `local_auth` – Biometric login  
- `dio` – HTTP client  

**Python Backend**
- `fastapi` + `uvicorn`  
- `firebase-admin`  
- `python-jose` + `passlib` – JWT / bcrypt  
- `opencv-python-headless` – Computer vision  
- `scikit-learn` – ML prediction  
- `spacy` – NLP  
- `redis` + `celery` – Async jobs  

---

## 🚀 Deployment

**Flutter** → Firebase App Distribution / Play Store / App Store  
**Backend** → Google Cloud Run / AWS ECS / DigitalOcean  
**Redis** → Redis Cloud / ElastiCache  
**Storage** → Firebase Storage (configured)  

---

*CRIMEXA v2.1.0 – Built for law enforcement professionals*
