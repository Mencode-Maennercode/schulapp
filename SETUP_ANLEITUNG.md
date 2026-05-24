# 🎯 Setup-Anleitung - School Reward System

## ✅ Was bereits erledigt ist:

- ✅ Mega-Admin-Dashboard erstellt
- ✅ Email-Authentifizierung implementiert
- ✅ Firebase-Konfiguration aktualisiert
- ✅ Whitelist-System eingerichtet

## 🔧 Was du jetzt tun musst:

### Schritt 1: Firebase Authentication aktivieren

1. Öffne: https://console.firebase.google.com/u/0/project/schulen-8a266/authentication/providers

2. **E-Mail/Passwort aktivieren (für Haupt-App):**
   - Klicke auf "E-Mail/Passwort"
   - Aktiviere den Schalter
   - **WICHTIG:** Aktiviere NICHT "E-Mail-Link (passwortlose Anmeldung)"
   - Klicke "Speichern"

3. **Google Sign-In aktivieren (NUR für Mega-Admin-Dashboard):**
   - Klicke auf "Google"
   - Aktiviere den Schalter
   - Support-E-Mail: `heidenreich89@gmail.com`
   - Klicke "Speichern"
   - **HINWEIS:** Die Haupt-Flutter-App verwendet KEIN Google Sign-In, nur Email/Passwort!

### Schritt 2: Firestore Security Rules deployen

```powershell
cd c:\Users\Heidenreich\CascadeProjects\Schule\school_reward_system
firebase deploy --only firestore:rules
```

### Schritt 3: Mega-Admin lokal testen

```powershell
cd c:\Users\Heidenreich\CascadeProjects\Schule\school_reward_system\mega-admin
python -m http.server 8000
```

Öffne: http://localhost:8000

**Test-Schritte:**
1. Klicke "Sign in with Google"
2. Melde dich mit `heidenreich89@gmail.com` an
3. Du solltest das Dashboard sehen
4. Klicke "Add School" und teste das Formular

### Schritt 4: Flutter-App lokal testen

```powershell
cd c:\Users\Heidenreich\CascadeProjects\Schule\school_reward_system
flutter run -d chrome
```

**Test-Schritte:**
1. App sollte auf http://localhost:xxxxx öffnen
2. Du siehst den Login-Screen
3. Teste später nach dem ersten School-Setup

### Schritt 5: Erste Schule erstellen (Mega-Admin)

1. Öffne Mega-Admin-Dashboard
2. Klicke "Add School"
3. Fülle aus:
   - **School ID:** `test-schule` (lowercase, keine Leerzeichen)
   - **School Name:** `Test Grundschule`
   - **Address:** `Teststraße 1, 12345 Berlin`
   - **Initial Admin Name:** `Dein Name`
   - **Initial Admin Email:** `deine-email@gmail.com`
4. Klicke "Create School & Send Invite"
5. **WICHTIG:** Kopiere den Einladungslink aus dem Alert

### Schritt 6: Als Admin registrieren

1. Öffne den Einladungslink (z.B. `http://localhost:xxxxx/#/login/test-schule`)
2. Klicke "Registrieren"
3. Fülle aus:
   - **School ID:** `test-schule` (sollte vorausgefüllt sein)
   - **Name:** Dein Name
   - **E-Mail:** Die Email, die du in Schritt 5 angegeben hast
   - **Passwort:** Mindestens 6 Zeichen
4. Klicke "Registrieren"
5. Du solltest automatisch eingeloggt werden und das Dashboard sehen

### Schritt 7: Build und Deploy

```powershell
cd c:\Users\Heidenreich\CascadeProjects\Schule\school_reward_system
.\build_and_deploy.ps1
```

Oder manuell:

```powershell
# Build
flutter build web --release

# Mega-Admin kopieren
Copy-Item -Path mega-admin -Destination build/web/mega-admin -Recurse

# Deploy
firebase deploy --only hosting
```

Nach dem Deploy:
- **Haupt-App:** https://schulen-8a266.web.app
- **Mega-Admin:** https://schulen-8a266.web.app/mega-admin/

---

## 🔄 Workflow-Übersicht

### Als Mega-Admin (heidenreich89@gmail.com):

1. Öffne: https://schulen-8a266.web.app/mega-admin/
2. Melde dich mit Google an
3. Erstelle neue Schulen
4. Sende Einladungslinks an Schul-Admins

### Als Schul-Admin:

1. Öffne Einladungslink (z.B. `https://schulen-8a266.web.app/#/login/meine-schule`)
2. Registriere dich mit Email + Passwort
3. Du hast automatisch Admin-Rechte
4. Gehe zu **Einstellungen** → **Benutzerverwaltung**
5. Füge weitere Lehrer zur Whitelist hinzu

### Als Lehrer:

1. Admin fügt deine Email zur Whitelist hinzu
2. Öffne Login-Link: `https://schulen-8a266.web.app/#/login/meine-schule`
3. Klicke "Registrieren"
4. Registriere dich mit deiner Email + Passwort
5. Fertig! Du kannst jetzt Punkte vergeben

---

## 🐛 Troubleshooting

### Problem: "Access denied" im Mega-Admin
**Lösung:** Nur `heidenreich89@gmail.com` kann sich anmelden. Stelle sicher, dass du mit diesem Account eingeloggt bist.

### Problem: "E-Mail nicht freigeschaltet" bei Registrierung
**Lösung:** 
1. Prüfe, ob die Email in Firestore unter `schools/{school-id}/whitelist/{email}` existiert
2. Email muss exakt übereinstimmen (lowercase)

### Problem: Flutter-App zeigt Ladescreen
**Lösung:**
1. Öffne Browser-Konsole (F12)
2. Prüfe auf Firebase-Fehler
3. Stelle sicher, dass Email/Password-Auth in Firebase aktiviert ist

### Problem: "School ID already exists"
**Lösung:** Wähle eine andere School ID oder lösche die existierende Schule im Mega-Admin

### Problem: Mega-Admin zeigt keine Schulen
**Lösung:**
1. Prüfe Browser-Konsole auf Fehler
2. Stelle sicher, dass Firestore-Regeln deployed sind
3. Prüfe, ob du mit dem richtigen Google-Account angemeldet bist

---

## 📊 Firestore-Struktur

```
schools/
  {schoolId}/                          # z.B. "test-schule"
    - name: "Test Grundschule"
    - address: "Teststraße 1, 12345 Berlin"
    - createdAt: timestamp
    - createdBy: "heidenreich89@gmail.com"
    
    whitelist/                         # Freigeschaltete Emails
      {email}/                         # z.B. "lehrer@schule.de"
        - email: "lehrer@schule.de"
        - name: "Max Mustermann"
        - addedBy: "admin@schule.de"
        - addedAt: timestamp
        - isInitialAdmin: true/false   # true nur für ersten Admin
    
    users/                             # Registrierte User
      {uid}/
        - name: "Max Mustermann"
        - email: "lehrer@schule.de"
        - isAdmin: true/false
        - assignedClassIds: []
        - createdAt: timestamp
    
    classes/                           # Klassen (über Settings)
      {classId}/
        - name: "5a"
        - points: 0
        
    actions/                           # Aktionen (über Settings)
      {actionId}/
        - name: "Hausaufgaben gemacht"
        - points: 5
        - type: "positive"
```

---

## 🎓 Nächste Schritte nach Setup

1. **Klassen anlegen:** Einstellungen → Klassen → Neue Klasse
2. **Aktionen definieren:** Einstellungen → Aktionen → Neue Aktion
3. **Lehrer einladen:** Einstellungen → Benutzerverwaltung → Email hinzufügen
4. **Punkte vergeben:** Schnellvergabe → Aktion wählen → Klasse wählen
5. **Bestenliste teilen:** Öffentliche Ansicht-Link kopieren für Smart Board

---

## 📞 Support

Bei Problemen:
1. Prüfe Browser-Konsole (F12) auf Fehler
2. Prüfe Firebase Console auf Auth/Firestore-Probleme
3. Stelle sicher, dass alle Schritte in dieser Anleitung befolgt wurden
