# 🥐 Bäckerei-Umsatzanalyse mit SQL

Analyse von Kassendaten einer Bäckerei mit drei Filialen in Hannover – von einfachen Kennzahlen bis zu Fensterfunktionen. Das Projekt beantwortet 15 typische Geschäftsfragen: Welche Produkte, Filialen und Zeiten bringen den meisten Umsatz? Wie verändert sich das Zahlungsverhalten? Wie gut sind die Daten?

> ⚠️ **Hinweis:** Alle Daten sind frei erfunden und wurden zu Übungszwecken simuliert. Die Bäckerei „Sonnenkorn“, ihre Filialen, Mitarbeiter und Umsätze existieren nicht.

---

## 🛠️ Werkzeuge

- Microsoft SQL Server 2025 Express
- SQL Server Management Studio (SSMS)
- T-SQL

## 📊 Daten

Zeitraum: Januar 2025 – November 2026

| Tabelle | Inhalt | Zeilen |
|---|---|---|
| `Filialen` | 3 Filialen in Hannover (Linden, List, Südstadt) | 3 |
| `Produkte` | Sortiment mit Preis und Herstellkosten | 24 |
| `Mitarbeiter` | Verkaufspersonal mit Position und Stundenlohn | 12 |
| `Bons` | ein Kassenbon pro Einkauf (Zeitpunkt, Filiale, Zahlungsart) | 181.669 |
| `Bonpositionen` | einzelne Positionen auf jedem Bon (Produkt, Menge, Preis) | 324.529 |

```
Bonpositionen ──BonID──► Bons ──FilialID──► Filialen
      │                   │
  ProduktID          MitarbeiterID
      ▼                   ▼
   Produkte          Mitarbeiter
```

## ❓ Geschäftsfragen

| Bereich | Fragen |
|---|---|
| Überblick | Gesamtumsatz, Anzahl Bons, durchschnittlicher Bonwert · Umsatz pro Filiale und Jahr |
| Produkte | Top-5-Produkte · Umsatz pro Kategorie · Top-Produkt je Kategorie · Rohertrag |
| Zeitmuster | Tageszeit · Wochentag · Monatsvergleich · kumulierter Umsatz · stärkste Tage |
| Kunden & Zahlung | Entwicklung des Baranteils · Bonwert pro Filiale |
| Mitarbeiter | Bons pro Mitarbeiter |
| Datenqualität | Stornos · fehlende Mitarbeiter · leere Bons |

Alle Abfragen stehen in [`Baeckerei_Umsatzanalyse.sql`](Baeckerei_Umsatzanalyse.sql).

## 💡 Wichtigste Erkenntnisse

1. **Brötchen bringen Kunden, Brot bringt Marge.** Brötchen erzielen rund ein Drittel des Umsatzes, Brot den höheren Rohertrag pro Stück.
2. **Kaffee ist das profitabelste Produkt.** Rund 80 % des Kaffeeumsatzes sind Rohertrag. Getränke liegen beim Umsatz auf Platz 2 – noch vor Brot.
3. **Samstag ist der stärkste Tag.** Er bringt rund 50 % mehr Umsatz als ein durchschnittlicher Werktag. Die drei umsatzstärksten Tage sind Samstage im Dezember 2025.
4. **Der Morgen ist pro Stunde die stärkste Zeit.** Vor 9 Uhr wird pro Stunde am meisten verkauft.
5. **Saisonalität ist deutlich.** Größter Anstieg im Dezember (Weihnachtsgeschäft), größter Rückgang im Januar.
6. **Bargeld verliert an Bedeutung.** Der Baranteil sank von 48,0 % (2025) auf 41,8 % (2026).
7. **Die neue Filiale wächst.** Die Südstadt (eröffnet Juni 2025) hat ihren Umsatz 2026 fast verdoppelt und den höchsten durchschnittlichen Bonwert (6,47 €).

## 🧹 Datenqualität

| Prüfung | Ergebnis | Entscheidung |
|---|---|---|
| Stornos (`Menge < 0`) | 549 Zeilen, −1.170 € (ca. 0,1 % des Umsatzes) | bleiben im Umsatz, werden separat ausgewiesen |
| Bons ohne Mitarbeiter | 709 Bons (ca. 0,4 %), gleichmäßig über alle Filialen | als „unbekannt“ gekennzeichnet |
| Bons ohne Positionen | 0 | kein Handlungsbedarf |

## 🧠 Verwendete SQL-Techniken

- `SELECT`, `WHERE`, `ORDER BY`, `TOP`, `DISTINCT`
- Aggregation mit `SUM`, `COUNT`, `AVG`, `GROUP BY`
- `INNER JOIN` und `LEFT JOIN` über bis zu drei Tabellen
- `CASE WHEN` (eigene Kategorien, bedingtes Zählen)
- Unterabfragen
- Datumsfunktionen: `YEAR`, `MONTH`, `DATEPART`, `DATENAME`, `CAST`
- Fensterfunktionen: `ROW_NUMBER`, `LAG`, `SUM() OVER` mit `PARTITION BY`
- `COALESCE` für fehlende Werte

## ▶️ Ausführen

1. SQL Server Express und SSMS installieren (beides kostenlos).
2. `Baeckerei_Datenbank.sql` in SSMS öffnen und mit **F5** ausführen – die Datenbank `Baeckerei` wird angelegt (dauert ca. 1–3 Minuten).
3. `Baeckerei_Umsatzanalyse.sql` öffnen und die Abfragen einzeln ausführen.

---

**Autor:** Alhamzah Al-Sharafi · Wirtschaftsinformatik, Hochschule Hannover
