# TrackApp

Trainings & Wettkampf-App mit Coach- und Athlet-Rollen, gebaut mit Supabase.

## Setup

### 1. Supabase Datenbank einrichten
1. Geh auf supabase.com → dein TrackAPP-Projekt
2. Klicke im linken Menü auf **SQL Editor**
3. Kopiere den gesamten Inhalt von `schema.sql` und füge ihn ein
4. Klicke **Run**

### 2. API Key einfügen
1. In Supabase: **Settings → API Keys → Legacy anon, service_role API keys**
2. Kopiere den `anon`-Key
3. Öffne `index.html` und ersetze in Zeile ~265:
   ```
   const SUPABASE_KEY = 'DEIN_ANON_KEY_HIER_EINFÜGEN'
   ```
   mit deinem echten Key.

### 3. Auf GitHub pushen
Im Terminal (VS Code → Terminal → New Terminal):
```bash
git add .
git commit -m "TrackApp initial commit"
git push
```

### 4. Auf Netlify deployen
1. Geh auf netlify.com
2. "Import an existing project" → GitHub → Track-App- auswählen
3. Deploy → fertig!

## Features

**Coach:**
- Dashboard mit Team-Übersicht
- Wettkämpfe erstellen, bearbeiten, löschen
- Anmeldungen pro Wettkampf einsehen
- Athleten-Liste
- Team-Statistiken

**Athlet:in:**
- Dashboard mit persönlicher Übersicht
- Training erfassen (Art, Dauer, Intensität, Notizen)
- Wettkämpfe ansehen und anmelden
- Eigene Anmeldungen verwalten
- Persönliche Statistiken mit Charts
