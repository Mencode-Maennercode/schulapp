# Google Sign-In Setup für Mega-Admin

## ⚠️ Wichtig: Google Sign-In nur für Mega-Admin

- **Mega-Admin-Dashboard**: Verwendet Google Sign-In (nur für heidenreich89@gmail.com)
- **Haupt-Flutter-App**: Verwendet NUR Email/Passwort (kein Google)

## 🔧 Google OAuth Client ID erstellen

### Schritt 1: Google Cloud Console öffnen

1. Gehe zu: https://console.cloud.google.com/apis/credentials?project=schulen-8a266
2. Stelle sicher, dass Projekt "schulen-8a266" (project-871226156728) ausgewählt ist

### Schritt 2: OAuth-Zustimmungsbildschirm konfigurieren

1. Klicke links auf **"OAuth-Zustimmungsbildschirm"**
2. Wähle **"Extern"** (falls noch nicht konfiguriert)
3. Fülle aus:
   - **App-Name**: School Reward System - Mega Admin
   - **Nutzer-Support-E-Mail**: heidenreich89@gmail.com
   - **App-Logo**: Optional
   - **Autorisierte Domains**: schulen-8a266.web.app
   - **Kontakt-E-Mail**: heidenreich89@gmail.com
4. Klicke **"Speichern und fortfahren"**
5. Bei **Bereiche**: Klicke **"Speichern und fortfahren"** (keine zusätzlichen Bereiche nötig)
6. Bei **Testnutzer**: Füge `heidenreich89@gmail.com` hinzu
7. Klicke **"Speichern und fortfahren"**

### Schritt 3: OAuth 2.0-Client-ID erstellen

1. Klicke links auf **"Anmeldedaten"**
2. Klicke oben **"+ ANMELDEDATEN ERSTELLEN"** → **"OAuth-Client-ID"**
3. Wähle **"Webanwendung"**
4. Fülle aus:
   - **Name**: Mega Admin Dashboard
   - **Autorisierte JavaScript-Quellen**:
     - `http://localhost:8000` (für lokales Testen)
     - `https://schulen-8a266.web.app` (für Production)
   - **Autorisierte Weiterleitungs-URIs**:
     - `http://localhost:8000` (für lokales Testen)
     - `https://schulen-8a266.web.app/mega-admin/` (für Production)
5. Klicke **"Erstellen"**

### Schritt 4: Client-ID kopieren

Nach dem Erstellen siehst du ein Popup mit:
- **Client-ID**: `871226156728-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com`
- **Clientschlüssel**: (wird nicht benötigt)

**Kopiere die Client-ID!**

### Schritt 5: Client-ID in config.js eintragen

Öffne: `mega-admin/config.js`

Ersetze die Zeile:
```javascript
const GOOGLE_CLIENT_ID = "871226156728-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx.apps.googleusercontent.com";
```

Mit deiner echten Client-ID:
```javascript
const GOOGLE_CLIENT_ID = "871226156728-DEINE_ECHTE_CLIENT_ID.apps.googleusercontent.com";
```

**HINWEIS**: Diese Client-ID wird aktuell nicht verwendet, da Firebase Auth die Google-Anmeldung direkt handhabt. Sie ist für zukünftige Erweiterungen vorbereitet.

## 🔥 Firebase Authentication konfigurieren

### Google Sign-In in Firebase aktivieren

1. Öffne: https://console.firebase.google.com/u/0/project/schulen-8a266/authentication/providers
2. Klicke auf **"Google"**
3. Aktiviere den Schalter
4. **Projekt-Support-E-Mail**: `heidenreich89@gmail.com`
5. **Web-Client-ID**: Wird automatisch ausgefüllt
6. Klicke **"Speichern"**

### Email/Password in Firebase aktivieren

1. In derselben Ansicht, klicke auf **"E-Mail/Passwort"**
2. Aktiviere **nur** "E-Mail/Passwort" (NICHT "E-Mail-Link")
3. Klicke **"Speichern"**

## ✅ Testen

### Mega-Admin lokal testen:

```bash
cd mega-admin
python -m http.server 8000
```

Öffne: http://localhost:8000

1. Klicke "Sign in with Google"
2. Wähle heidenreich89@gmail.com
3. Du solltest das Dashboard sehen

### Haupt-App testen:

Die Flutter-App verwendet NUR Email/Passwort - kein Google Sign-In!

## 🔒 Sicherheit

- **Mega-Admin**: Nur `heidenreich89@gmail.com` kann sich anmelden (hardcoded in `app.js`)
- **Haupt-App**: Nur Emails in der Firestore-Whitelist können sich registrieren
- **Firestore Rules**: Sollten den Zugriff auf `/schools` Collection beschränken

## 📝 Zusammenfassung

| Feature | Mega-Admin | Haupt-App |
|---------|-----------|-----------|
| Google Sign-In | ✅ Ja (nur heidenreich89@gmail.com) | ❌ Nein |
| Email/Password | ❌ Nein | ✅ Ja (mit Whitelist) |
| Zugriff | Nur Mega-Admin | Alle whitelisteten User |
| Zweck | Schulen verwalten | Punkte vergeben |
