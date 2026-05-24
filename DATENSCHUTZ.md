# 🔒 Datenschutz & DSGVO-Konformität

## Übersicht

Das School Reward System ist DSGVO-konform konzipiert und sammelt nur die minimal notwendigen Daten.

## Datenminimierung

### Gespeicherte Personendaten

**Lehrer/Pädagogen:**
- Name
- E-Mail-Adresse (für Login)
- Admin-Status (boolean)
- Zugewiesene Klassen (IDs)
- Erstellungsdatum

**Schüler:**
- **KEINE** personenbezogenen Daten werden gespeichert
- Nur Klassennamen (z.B. "5a", "6b")
- Keine Namen, Geburtsdaten oder andere Schülerdaten

**Schulen:**
- Schulname
- Adresse
- Bundesland (für Statistiken)
- Schulform (für Statistiken)
- Logo (optional)

## Datenstruktur für Analysen

### DSGVO-konforme Aggregation

Die Datenstruktur ermöglicht anonymisierte Auswertungen:

```
schools/
  {schoolId}/
    - federalState: "BY"        # Bundesland
    - schoolForm: "grundschule" # Schulform
    - name: "..."
    - address: "..."
    
    classes/
      {classId}/
        - name: "5a"
        - points: 150
        
    transactions/
      {transactionId}/
        - classId: "..."
        - actionId: "..."
        - points: 5
        - timestamp: ...
        - teacherId: "..."        # Nur ID, kein Name
```

### Mögliche Auswertungen (anonymisiert)

**Bundesland-Vergleich:**
- Durchschnittliche Punkte pro Klasse nach Bundesland
- Aktivste Bundesländer
- Beliebteste Aktionen nach Bundesland

**Schulform-Vergleich:**
- Punkteverteilung nach Schulform
- Engagement-Level verschiedener Schulformen
- Klassengröße-Trends

**Klassen-Analysen (schulübergreifend):**
- Durchschnittliche Punkte pro Klassenstufe
- Aktivste Klassenstufen
- Zeitliche Trends

**Regionale Analysen:**
- Schulen in bestimmten Regionen
- Vergleich Stadt vs. Land (über Postleitzahl)

## Rechtsgrundlagen

### Art. 6 Abs. 1 DSGVO

**Verarbeitung basiert auf:**
- **Einwilligung** (Art. 6 Abs. 1 lit. a): Lehrer willigen bei Registrierung ein
- **Vertragliche Notwendigkeit** (Art. 6 Abs. 1 lit. b): Für Nutzung des Systems
- **Berechtigtes Interesse** (Art. 6 Abs. 1 lit. f): Pädagogische Motivation

### Keine Verarbeitung von Kindern-Daten

- System speichert **keine** Schülerdaten
- Nur Klassennamen (anonymisiert)
- Keine Zuordnung Punkte → einzelne Schüler

## Betroffenenrechte

### Implementierte Rechte

**Auskunftsrecht (Art. 15):**
- Lehrer können ihre Daten in den Einstellungen einsehen

**Recht auf Löschung (Art. 17):**
- Mega-Admin kann Schulen löschen
- Admins können Lehrer entfernen
- Automatische Löschung aller Unterdaten

**Recht auf Datenübertragbarkeit (Art. 20):**
- Export-Funktion für Transaktionen (CSV)
- Alle Daten in strukturiertem Format

**Widerspruchsrecht (Art. 21):**
- Lehrer können Account löschen lassen
- Whitelist-Entfernung möglich

## Technische Maßnahmen

### Sicherheit

**Authentifizierung:**
- Firebase Authentication (Google-Standard)
- Email/Passwort mit Mindestlänge
- Whitelist-basierter Zugriff

**Autorisierung:**
- Firestore Security Rules
- Rollenbasierte Zugriffskontrolle (Admin/Lehrer)
- Schulisolierte Datenbanken

**Verschlüsselung:**
- HTTPS für alle Verbindungen
- Firebase verschlüsselt Daten at-rest
- Passwörter gehasht (Firebase Auth)

**Datentrennung:**
- Jede Schule = eigene Firestore-Collection
- Keine schulübergreifenden Zugriffe für Lehrer
- Nur Mega-Admin sieht alle Schulen

## Datenverarbeitung

### Zweckbindung

**Primärer Zweck:**
- Pädagogische Motivation durch Punktesystem
- Klassenwettbewerb zur Förderung positiven Verhaltens

**Sekundäre Zwecke:**
- Anonymisierte Statistiken für Schulvergleiche
- Verbesserung des Systems

### Speicherdauer

**Aktive Nutzung:**
- Daten werden gespeichert solange Schule aktiv ist

**Nach Schuljahresende:**
- Empfehlung: Punkte zurücksetzen
- Transaktionshistorie kann archiviert werden

**Löschung:**
- Auf Anfrage sofortige Löschung möglich
- Mega-Admin kann Schulen komplett löschen

## Datenweitergabe

### Keine Weitergabe an Dritte

- Daten bleiben in Firebase (Google Cloud, EU-Region)
- Keine Weitergabe an Werbepartner
- Keine Verkauf von Daten

### Auftragsverarbeiter

**Google Firebase:**
- Standort: europe-west3 (Frankfurt)
- AVV (Auftragsverarbeitungsvertrag) durch Google bereitgestellt
- DSGVO-konform

## Datenschutzerklärung (Vorlage)

Schulen sollten folgende Punkte in ihre Datenschutzerklärung aufnehmen:

```
Nutzung des School Reward Systems

Zweck: Pädagogische Motivation durch klassenbasiertes Punktesystem

Gespeicherte Daten:
- Lehrerdaten: Name, E-Mail, Zugewiesene Klassen
- Klassendaten: Klassenname, Punktestand
- Keine Schülerdaten

Rechtsgrundlage: Einwilligung (Art. 6 Abs. 1 lit. a DSGVO)

Speicherdauer: Während der aktiven Nutzung

Ihre Rechte: Auskunft, Löschung, Widerspruch

Kontakt: [Schuladministrator]
```

## Anonymisierte Statistiken

### Aggregationsebenen

**Ebene 1: Schule**
- Nur eigene Schuldaten sichtbar
- Keine Vergleiche mit anderen Schulen

**Ebene 2: Bundesland (Mega-Admin)**
- Aggregierte Daten nach Bundesland
- Keine Zuordnung zu einzelnen Schulen
- Mindestanzahl 5 Schulen für Statistik

**Ebene 3: Schulform (Mega-Admin)**
- Vergleich verschiedener Schulformen
- Anonymisiert, keine Schulnamen

**Ebene 4: Klassenstufe (Mega-Admin)**
- Schulübergreifende Klassenstufen-Trends
- Keine Zuordnung zu Schulen

### Beispiel-Queries (DSGVO-konform)

```javascript
// Durchschnittliche Punkte nach Bundesland
db.collection('schools')
  .where('federalState', '==', 'BY')
  .get()
  .then(schools => {
    // Aggregiere Punkte ohne Schulnamen
    const avgPoints = calculateAverage(schools);
  });

// Schulform-Vergleich
db.collection('schools')
  .where('schoolForm', '==', 'grundschule')
  .get()
  .then(schools => {
    // Nur aggregierte Zahlen, keine Details
  });
```

## Checkliste für Schulen

- [ ] Datenschutzerklärung anpassen
- [ ] Lehrer über Datenverarbeitung informieren
- [ ] Einwilligung der Lehrer einholen
- [ ] Keine Schülerdaten eingeben
- [ ] Regelmäßige Überprüfung der Zugriffsrechte
- [ ] Alte Accounts löschen (ausgeschiedene Lehrer)
- [ ] Jährliche Datenschutz-Schulung

## Kontakt Datenschutz

Bei Fragen zum Datenschutz:
- Mega-Admin: heidenreich89@gmail.com
- Schuladministrator: [In Schule hinterlegen]

## Änderungshistorie

- **2026-05-22**: Initiale Datenschutzdokumentation erstellt
- Bundesland und Schulform für Statistiken hinzugefügt
- DSGVO-konforme Datenstruktur definiert
