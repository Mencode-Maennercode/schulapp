# 🏆 Schulbelohnungssystem

Ein plattformübergreifendes Belohnungssystem für Schulen – Klasse-gegen-Klasse Punktewettbewerb mit Echtzeit-Bestenliste.

**Technologie:** Flutter 3.x · Firebase · Riverpod · GoRouter

---

## Funktionen

- **Echtzeit-Bestenliste** – Live-Rangliste aller Klassen mit Animationen
- **Schnelle Punktevergabe** – Zwei-Klick-Workflow: Aktion → Klasse
- **Punkteverlauf** – Filterbarer Audit-Trail aller Transaktionen
- **Einstellungen** – Schulkonfiguration, Benutzerverwaltung, Klassen, Aktionen
- **Öffentliche Ansicht** – View-Only Bestenliste für Smart Boards (kein Login nötig)
- **DSGVO-konform** – Minimale Datenerfassung, schulisolierte Datenbanken

---

## Voraussetzungen

1. **Flutter SDK** ≥ 3.2.0 – [Installationsanleitung](https://docs.flutter.dev/get-started/install)
2. **Firebase CLI** – `npm install -g firebase-tools`
3. **FlutterFire CLI** – `dart pub global activate flutterfire_cli`
4. **Node.js** ≥ 18

---

## Firebase Projekt einrichten

### 1. Firebase-Projekt erstellen

1. Öffne [Firebase Console](https://console.firebase.google.com)
2. Klicke auf **Projekt erstellen**
3. Name eingeben (z.B. "schulbelohnungssystem")
4. **Google Analytics deaktivieren** (DSGVO!)
5. Projekt erstellen

### 2. Firebase-Dienste aktivieren

**Authentication:**
1. Im Firebase-Projekt → **Authentication** → **Sign-in method**
2. **Google** aktivieren
3. Support-E-Mail eintragen

**Firestore Database:**
1. → **Firestore Database** → **Datenbank erstellen**
2. **Produktionsmodus** wählen
3. Standort: **europe-west3** (Frankfurt)

**Realtime Database:**
1. → **Realtime Database** → **Datenbank erstellen**
2. Standort: **europe-west1** (Belgien)

**Storage:**
1. → **Storage** → **Erste Schritte**
2. Produktionsmodus

**Hosting:**
1. → **Hosting** → **Erste Schritte**

### 3. Flutter mit Firebase verbinden

```bash
# Im Projektverzeichnis
firebase login
flutterfire configure
```

Dies erstellt automatisch `lib/firebase_options.dart`.

### 4. Firebase-Konfiguration in `main.dart` aktivieren

In `lib/main.dart`, die kommentierte Zeile aktivieren:

```dart
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform, // ← Einkommentieren
);
```

### 5. Sicherheitsregeln deployen

```bash
firebase deploy --only firestore:rules,database,storage
```

---

## Projekt starten

```bash
# Abhängigkeiten installieren
flutter pub get

# Web-Version starten
flutter run -d chrome

# iOS-Version starten (macOS + Xcode erforderlich)
flutter run -d ios

# Android-Version starten
flutter run -d android
```

---

## Projekt deployen (Web)

### Firebase Hosting
```bash
# Web-Build erstellen
flutter build web --release

# Auf Firebase Hosting deployen
firebase deploy --only hosting
```

### Vercel Deployment
```bash
# Web-Build für Vercel erstellen
flutter build web --web-renderer canvaskit --release

# Projekt auf Vercel deployen (automatisch via GitHub Integration)
# 1. Code auf GitHub pushen
# 2. Vercel mit GitHub-Repo verbinden
# 3. Build-Konfiguration wird automatisch durch package.json und vercel.json erkannt
```

**Wichtige Hinweise für Vercel:**
- Vercel baut das Projekt automatisch mit `flutter build web --web-renderer canvaskit --release`
- Die `vercel.json` Konfiguration sorgt für korrekte Routing-Regeln
- Firebase-Konfiguration muss im Repository vorhanden sein (`lib/firebase_options.dart`)
- Firebase Security Rules müssen separat deployed werden

---

## Erste Schritte nach dem Deploy

1. **Admin-Konto anlegen:** In Firebase Console → Firestore → `schools/{deine-schul-id}/whitelist/` ein Dokument mit deiner E-Mail erstellen
2. **Erste Anmeldung:** Die App öffnen, Schul-ID eingeben, mit Google anmelden
3. **Admin-Rechte:** In Firestore → `schools/{schul-id}/users/{uid}` → `isAdmin: true` setzen
4. **Schule konfigurieren:** In den Einstellungen Schulname, Adresse, Klassen und Aktionen einrichten
5. **Lehrer einladen:** In der Benutzerverwaltung E-Mail-Adressen hinzufügen (automatische Whitelist)
6. **QR-Code erstellen:** Link zum Login (`https://deine-domain.web.app/login/deine-schul-id`) als QR-Code teilen

---

## Projektstruktur

```
lib/
├── main.dart                          # Entry point
├── app.dart                           # MaterialApp + Router
├── core/
│   ├── theme/                         # Farben, Theme
│   ├── constants/                     # Deutsche Strings, Standard-Aktionen
│   ├── providers/                     # Riverpod State-Provider
│   ├── router/                        # GoRouter Konfiguration
│   ├── services/                      # Firebase Services
│   └── widgets/                       # Wiederverwendbare Widgets
├── features/
│   ├── auth/                          # Login-Screen
│   ├── dashboard/                     # Navigation-Shell
│   ├── leaderboard/                   # Echtzeit-Bestenliste
│   ├── quick_assign/                  # Punkte vergeben
│   ├── history/                       # Punkteverlauf
│   ├── settings/                      # Einstellungen (4 Tabs)
│   └── public_view/                   # Öffentliche Bestenliste
└── models/                            # Datenmodelle
```

---

## Lizenz

Erstellt im Rahmen der AI Coding Workshop / Udemy Schulung.
