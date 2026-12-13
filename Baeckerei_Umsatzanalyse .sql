/* =====================================================================
   Bäckerei-Umsatzanalyse
   ---------------------------------------------------------------------
   Autor:      Alhamzah Al-Sharafi
   Werkzeuge:  Microsoft SQL Server 2025 Express, SSMS
   Daten:      Simulierte Kassendaten einer Bäckerei mit 3 Filialen
               in Hannover (Jan 2025 – Nov 2026),
               ca. 180.000 Bons und 320.000 Bonpositionen
   Tabellen:   Filialen, Produkte, Mitarbeiter, Bons, Bonpositionen

   Ziel: Geschäftsfragen einer Bäckerei mit SQL beantworten –
   Umsatztreiber, Produkte, Zeitmuster, Zahlungsverhalten
   und Datenqualität.
   ===================================================================== */

USE Baeckerei;
SET LANGUAGE Deutsch;
GO


/* =====================================================================
   TEIL 1: ÜBERBLICK
   ===================================================================== */

-- Frage 1: Wie hoch sind Gesamtumsatz, Anzahl der Bons und
--          durchschnittlicher Bonwert?
-- Ergebnis: 1.148.457 € Umsatz, 181.669 Bons, Ø 6,32 € pro Bon
SELECT SUM(Menge * Einzelpreis)                          AS Gesamtumsatz,
       COUNT(DISTINCT BonID)                             AS AnzahlBons,
       SUM(Menge * Einzelpreis) / COUNT(DISTINCT BonID)  AS DurchschnittBonwert
FROM Bonpositionen;


-- Frage 2: Wie viel Umsatz macht jede Filiale pro Jahr?
-- Ergebnis: Die Filiale Südstadt (eröffnet Juni 2025) hat ihren Umsatz
--           2026 fast verdoppelt; Linden und List bleiben stabil.
SELECT YEAR(b.Zeitpunkt)                AS Jahr,
       f.Name                           AS Filiale,
       SUM(bp.Menge * bp.Einzelpreis)   AS Umsatz
FROM Bonpositionen bp
JOIN Bons b     ON bp.BonID = b.BonID
JOIN Filialen f ON b.FilialID = f.FilialID
GROUP BY YEAR(b.Zeitpunkt), f.Name
ORDER BY Jahr, Umsatz DESC;



/* =====================================================================
   TEIL 2: PRODUKTE
   ===================================================================== */

-- Frage 3: Welche 5 Produkte bringen den meisten Umsatz?
-- Ergebnis: Weizenbrötchen, Körnerbrötchen, Kaffee, Cappuccino,
--           Dinkelvollkornbrot
SELECT TOP 5 p.Name                     AS Produkt,
       SUM(bp.Menge * bp.Einzelpreis)   AS Umsatz
FROM Bonpositionen bp
JOIN Produkte p ON bp.ProduktID = p.ProduktID
GROUP BY p.Name
ORDER BY Umsatz DESC;


-- Frage 4: Wie verteilt sich der Umsatz auf die Kategorien?
-- Ergebnis: Brötchen bringen ca. ein Drittel des Umsatzes,
--           Getränke liegen auf Platz 2 – noch vor Brot.
SELECT p.Kategorie,
       SUM(bp.Menge * bp.Einzelpreis)   AS Umsatz
FROM Bonpositionen bp
JOIN Produkte p ON bp.ProduktID = p.ProduktID
GROUP BY p.Kategorie
ORDER BY Umsatz DESC;


-- Frage 5: Welches Produkt ist in jeder Kategorie das umsatzstärkste?
-- Ergebnis: z. B. Weizenbrötchen (Brötchen), Kaffee (Getränke),
--           Dinkelvollkornbrot (Brot)
SELECT Kategorie, Name, Umsatz
FROM (
    SELECT p.Kategorie, p.Name,
           SUM(bp.Menge * bp.Einzelpreis) AS Umsatz,
           ROW_NUMBER() OVER (PARTITION BY p.Kategorie
                              ORDER BY SUM(bp.Menge * bp.Einzelpreis) DESC) AS Platz
    FROM Bonpositionen bp
    JOIN Produkte p ON bp.ProduktID = p.ProduktID
    GROUP BY p.Kategorie, p.Name
) AS x
WHERE Platz = 1
ORDER BY Umsatz DESC;


-- Frage 6: Welche 5 Produkte bringen den meisten Rohertrag
--          (Umsatz minus Herstellkosten)?
-- Ergebnis: Kaffee hat mit ca. 80 % den höchsten Rohertragsanteil
--           am eigenen Umsatz.
-- Hinweis:  Kosten = aktuelle Herstellkosten pro Stück (Vereinfachung)
SELECT TOP 5 p.Name                                AS Produkt,
       SUM(bp.Menge * (bp.Einzelpreis - p.Kosten)) AS Rohertrag
FROM Bonpositionen bp
JOIN Produkte p ON bp.ProduktID = p.ProduktID
GROUP BY p.Name
ORDER BY Rohertrag DESC;



/* =====================================================================
   TEIL 3: ZEITMUSTER
   ===================================================================== */

-- Frage 7: Zu welcher Tageszeit wird der meiste Umsatz gemacht?
-- Zeitfenster: morgen < 9 Uhr, vormittag 9–12, nachmittag 12–17, abend ab 17 Uhr
-- Ergebnis: Pro Stunde ist der Morgen die umsatzstärkste Zeit.
SELECT CASE
           WHEN DATEPART(HOUR, b.Zeitpunkt) < 9  THEN N'morgen'
           WHEN DATEPART(HOUR, b.Zeitpunkt) < 12 THEN N'vormittag'
           WHEN DATEPART(HOUR, b.Zeitpunkt) < 17 THEN N'nachmittag'
           ELSE N'abend'
       END                              AS Tageszeit,
       SUM(bp.Menge * bp.Einzelpreis)   AS Umsatz
FROM Bonpositionen bp
JOIN Bons b ON bp.BonID = b.BonID
GROUP BY CASE
             WHEN DATEPART(HOUR, b.Zeitpunkt) < 9  THEN N'morgen'
             WHEN DATEPART(HOUR, b.Zeitpunkt) < 12 THEN N'vormittag'
             WHEN DATEPART(HOUR, b.Zeitpunkt) < 17 THEN N'nachmittag'
             ELSE N'abend'
         END
ORDER BY Umsatz DESC;


-- Frage 8: Welcher Wochentag ist der umsatzstärkste?
-- Ergebnis: Samstag bringt ca. 50 % mehr Umsatz als ein durchschnittlicher
--           Werktag (Mo–Fr).
SELECT DATENAME(WEEKDAY, b.Zeitpunkt)   AS Wochentag,
       SUM(bp.Menge * bp.Einzelpreis)   AS Umsatz
FROM Bonpositionen bp
JOIN Bons b ON bp.BonID = b.BonID
GROUP BY DATENAME(WEEKDAY, b.Zeitpunkt)
ORDER BY Umsatz DESC;


-- Frage 9: Wie entwickelt sich der Umsatz von Monat zu Monat?
-- Ergebnis: Stärkster Anstieg im Dezember 2025 (Weihnachtsgeschäft),
--           stärkster Rückgang im Januar 2026 (saisonal normal).
SELECT Jahr, Monat, Umsatz,
       LAG(Umsatz) OVER (ORDER BY Jahr, Monat)           AS Vormonat,
       Umsatz - LAG(Umsatz) OVER (ORDER BY Jahr, Monat)  AS Veraenderung
FROM (
    SELECT YEAR(b.Zeitpunkt)              AS Jahr,
           MONTH(b.Zeitpunkt)             AS Monat,
           SUM(bp.Menge * bp.Einzelpreis) AS Umsatz
    FROM Bonpositionen bp
    JOIN Bons b ON bp.BonID = b.BonID
    GROUP BY YEAR(b.Zeitpunkt), MONTH(b.Zeitpunkt)
) AS x
ORDER BY Jahr, Monat;


-- Frage 10: Wie hoch ist der kumulierte Umsatz im Jahresverlauf?
-- Ergebnis: 2026 liegt bereits nach 11 Monaten über dem Gesamtjahr 2025.
SELECT Jahr, Monat, Umsatz,
       SUM(Umsatz) OVER (PARTITION BY Jahr ORDER BY Monat) AS KumulierterUmsatz
FROM (
    SELECT YEAR(b.Zeitpunkt)              AS Jahr,
           MONTH(b.Zeitpunkt)             AS Monat,
           SUM(bp.Menge * bp.Einzelpreis) AS Umsatz
    FROM Bonpositionen bp
    JOIN Bons b ON bp.BonID = b.BonID
    GROUP BY YEAR(b.Zeitpunkt), MONTH(b.Zeitpunkt)
) AS x
ORDER BY Jahr, Monat;


-- Frage 11: Welche 3 Tage hatten den höchsten Umsatz?
-- Ergebnis: Alle drei sind Samstage im Dezember 2025.
SELECT TOP 3 CAST(b.Zeitpunkt AS DATE)  AS Tag,
       SUM(bp.Menge * bp.Einzelpreis)   AS Umsatz
FROM Bonpositionen bp
JOIN Bons b ON bp.BonID = b.BonID
GROUP BY CAST(b.Zeitpunkt AS DATE)
ORDER BY Umsatz DESC;



/* =====================================================================
   TEIL 4: KUNDEN UND ZAHLUNG
   ===================================================================== */

-- Frage 12: Wie verändert sich der Baranteil von 2025 zu 2026?
-- Ergebnis: Der Baranteil sank von 48,0 % (2025) auf 41,8 % (2026).
SELECT YEAR(Zeitpunkt)                                         AS Jahr,
       COUNT(*)                                                AS AlleBons,
       SUM(CASE WHEN Zahlungsart = N'Bar' THEN 1 ELSE 0 END)   AS BarBons,
       SUM(CASE WHEN Zahlungsart = N'Bar' THEN 1 ELSE 0 END)
           * 100.0 / COUNT(*)                                  AS BarAnteilProzent
FROM Bons
GROUP BY YEAR(Zeitpunkt)
ORDER BY Jahr;


-- Frage 13: Wie hoch ist der durchschnittliche Bonwert pro Filiale?
-- Ergebnis: Die Südstadt hat die wenigsten Kunden, aber den höchsten
--           durchschnittlichen Bonwert (6,47 €).
SELECT f.Name                AS Filiale,
       AVG(x.Bonwert)        AS DurchschnittBonwert
FROM (
    SELECT bp.BonID, b.FilialID,
           SUM(bp.Menge * bp.Einzelpreis) AS Bonwert
    FROM Bonpositionen bp
    JOIN Bons b ON bp.BonID = b.BonID
    GROUP BY bp.BonID, b.FilialID
) AS x
JOIN Filialen f ON x.FilialID = f.FilialID
GROUP BY f.Name
ORDER BY DurchschnittBonwert DESC;



/* =====================================================================
   TEIL 5: MITARBEITER
   ===================================================================== */

-- Frage 14: Wie viele Bons hat jeder Mitarbeiter kassiert
--           (inkl. Bons ohne Mitarbeiter)?
-- Ergebnis: 709 Bons ohne Mitarbeiter werden als „unbekannt“ ausgewiesen.
SELECT COALESCE(m.Vorname + N' ' + m.Nachname, N'unbekannt') AS Mitarbeiter,
       COUNT(*)                                             AS AnzahlBons
FROM Bons b
LEFT JOIN Mitarbeiter m ON b.MitarbeiterID = m.MitarbeiterID
GROUP BY COALESCE(m.Vorname + N' ' + m.Nachname, N'unbekannt')
ORDER BY AnzahlBons DESC;



/* =====================================================================
   TEIL 6: DATENQUALITÄT
   ===================================================================== */

-- Frage 15a: Wie viele Stornozeilen gibt es, und wie hoch ist der Betrag?
-- Ergebnis: 549 Stornozeilen, -1.170,05 € (ca. 0,1 % des Umsatzes)
-- Entscheidung: Stornos bleiben im Umsatz (Geld ging an den Kunden zurück).
SELECT COUNT(*)                   AS Stornozeilen,
       SUM(Menge * Einzelpreis)   AS StornoBetrag
FROM Bonpositionen
WHERE Menge < 0;


-- Frage 15b: Wie viele Bons haben keinen Mitarbeiter – pro Filiale?
-- Ergebnis: 709 Bons (ca. 0,4 %), gleichmäßig über alle Filialen verteilt
--           → allgemeiner Kassenfehler, kein Problem einer einzelnen Filiale.
SELECT f.Name     AS Filiale,
       COUNT(*)   AS BonsOhneMitarbeiter
FROM Bons b
JOIN Filialen f ON b.FilialID = f.FilialID
WHERE b.MitarbeiterID IS NULL
GROUP BY f.Name
ORDER BY BonsOhneMitarbeiter DESC;


-- Frage 15c: Gibt es Bons ohne Bonpositionen?
-- Ergebnis: 0 – keine leeren Bons gefunden.
SELECT COUNT(*) AS LeereBons
FROM Bons b
LEFT JOIN Bonpositionen bp ON b.BonID = bp.BonID
WHERE bp.BonID IS NULL;
