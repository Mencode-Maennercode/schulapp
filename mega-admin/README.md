# Mega Admin Dashboard

Separates Admin-Dashboard zur Verwaltung aller Schulen im School Reward System.

## Zugriff

**Nur autorisiert für:** heidenreich89@gmail.com

**URL:** `https://your-domain.web.app/mega-admin/`

## Funktionen

- **School Management**: Neue Schulen erstellen mit initialen Admin-Usern
- **Email Invitations**: Einladungslinks für initiale Admins generieren
- **Whitelist Management**: Automatische Whitelist-Erstellung für neue Admins
- **Statistics**: Übersicht über alle Schulen und Admins

## Setup

### 1. Firebase-Konfiguration aktualisieren

Bearbeite `config.js` und ersetze die Platzhalter mit deinen echten Firebase-Credentials:

```javascript
const firebaseConfig = {
    apiKey: "YOUR_API_KEY",
    authDomain: "schulen-8a266.firebaseapp.com",
    projectId: "schulen-8a266",
    storageBucket: "schulen-8a266.appspot.com",
    messagingSenderId: "YOUR_MESSAGING_SENDER_ID",
    appId: "YOUR_APP_ID"
};
```

Diese Werte findest du in der Firebase Console unter:
**Project Settings → General → Your apps → Web app**

### 2. Google Sign-In aktivieren

1. Firebase Console → **Authentication** → **Sign-in method**
2. **Google** aktivieren
3. Support-E-Mail eintragen: `heidenreich89@gmail.com`
4. Speichern

### 3. Lokales Testen

```bash
# Im mega-admin Verzeichnis
python -m http.server 8000
# oder
npx serve .
```

Dann öffne: `http://localhost:8000`

### 4. Deployment

Das Mega-Admin-Dashboard wird automatisch mit der Haupt-App deployed:

```bash
# Im Projekt-Root
flutter build web
firebase deploy --only hosting
```

Zugriff dann über: `https://your-domain.web.app/mega-admin/`

## Workflow: Neue Schule erstellen

1. **Mega-Admin-Dashboard öffnen** und mit heidenreich89@gmail.com anmelden
2. **"Add School"** klicken
3. Formular ausfüllen:
   - **School ID**: z.B. `grundschule-berlin` (lowercase, keine Leerzeichen)
   - **School Name**: z.B. `Grundschule Berlin Mitte`
   - **Address**: Straße, Stadt, PLZ
   - **Initial Admin Name**: Name des Schul-Administrators
   - **Initial Admin Email**: E-Mail des Administrators
4. **"Create School & Send Invite"** klicken
5. **Einladungslink kopieren** und an den Admin senden

## Workflow: Admin-User erstellt Account

Der initiale Admin erhält einen Link wie:
```
https://your-domain.web.app/#/login/grundschule-berlin
```

1. Admin öffnet den Link
2. Klickt auf **"Registrieren"**
3. Gibt Name, E-Mail (muss mit Whitelist übereinstimmen) und Passwort ein
4. Nach Registrierung ist der User automatisch als Admin markiert
5. Admin kann nun weitere Lehrer zur Whitelist hinzufügen

## Sicherheit

- Nur `heidenreich89@gmail.com` kann sich am Mega-Admin-Dashboard anmelden
- Alle anderen Google-Accounts werden automatisch abgelehnt
- Firestore-Regeln sollten den Zugriff auf `/schools` Collection beschränken

## Firestore-Struktur

```
schools/
  {schoolId}/
    - name: string
    - address: string
    - createdAt: timestamp
    - createdBy: string (mega admin email)
    
    whitelist/
      {email}/
        - email: string
        - name: string
        - addedBy: string
        - addedAt: timestamp
        - isInitialAdmin: boolean
    
    users/
      {uid}/
        - name: string
        - email: string
        - isAdmin: boolean
        - assignedClassIds: array
        - createdAt: timestamp
```

## Troubleshooting

**Problem:** "Access denied" beim Login
- **Lösung:** Stelle sicher, dass du mit heidenreich89@gmail.com angemeldet bist

**Problem:** School ID bereits vorhanden
- **Lösung:** Wähle eine andere School ID

**Problem:** Firebase-Fehler
- **Lösung:** Überprüfe die Firebase-Konfiguration in `config.js`

**Problem:** Einladungslink funktioniert nicht
- **Lösung:** Stelle sicher, dass die Haupt-App deployed ist und die School ID korrekt ist
