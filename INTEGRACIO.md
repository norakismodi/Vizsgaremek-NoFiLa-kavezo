# Cozy Cup – frontend / backend integráció

A külön `integration/cozy-cup` ágon a frontend és a `backend_nora` (e7bbd6e) Spring Boot backend közös alkalmazásként fut. Az eredeti ágakat nem módosítottuk.

## Helyi indítás (Linux)

Szükséges: Java 21, MariaDB szerver és kliens, Python 3, curl, internetkapcsolat az első Maven-feloldáshoz. A projekt gyökeréből:

```bash
./start-cozy.sh
```

Böngésző: http://127.0.0.1:8080/home.html

Leállítás: `./stop-cozy.sh`. A tesztadatok megmaradnak. Módosítások érvényesítéséhez állítsd le és indítsd újra. Ne indítsd a Python-demót az integrált változat helyett.

A külön MariaDB-példány helye: `~/.local/share/cozy-cup-integration`, port 3307, csak helyi elérés. A webalkalmazás portja 8080. Az első indítás új adatbázist hoz létre, 80 termékkel és termékenként 25 darab tesztkészlettel, valódi felhasználói adatok nélkül. A jelszó helyi fájlban marad, nem kerül Gitbe. A korábbi SQL-exportot nem importáljuk rá semmilyen meglévő adatbázisra. A naplók ugyanebben a helyi könyvtárban találhatók.

## API

| Módszer | Végpont | Szerep |
| --- | --- | --- |
| GET | /api/products | Terméklista |
| GET | /termekek.js | SQL-katalógus a meglévő UI formátumában |
| POST | /api/auth/register | Regisztráció |
| POST | /api/auth/login | Bejelentkezés, HTTP-only munkamenetsüti |
| GET | /api/auth/me | Aktuális fiók |
| POST | /api/auth/logout | Kijelentkezés |
| GET | /api/storefront/state | Saját kosár és kedvencek |
| PUT | /api/storefront/cart | Kosár mentése |
| PUT | /api/storefront/favorites | Kedvencek mentése |
| GET | /api/coupons/{code} | Kupon ellenőrzése és kedvezményszázalék |
| POST | /api/orders | Tesztrendelés, szerveroldali ár, készletcsökkentés |
| GET | /api/orders | Saját rendelési előzmények |

A vendég kosara és kedvencei a böngészőben maradnak; belépés után átkerülnek a fiókba. A rendeléshez belépés szükséges. A rendelés egyetlen tranzakcióban rögzíti a tételeket és csökkenti a készletet, a megismételt kérés azonos rendelést ad vissza. A kedvencekhez új kapcsolótábla, a rendeléshez szállítási és demófizetési mezők kerültek az integrációs sémába.

## Kuponok

Tesztkódok: COZY (10%), MATCHA (15%), COFFEE (20%). Csak angol ábécébeli betűk, kis- és nagybetű egyaránt elfogadott. Egyszerre egy kód használható, többször beváltható. A kosárban beváltott kód az aktuális böngészőlap munkamenetében megmarad. A pénztár a coupon_code mezőt küldi; a szerver az adatbázis áraiból, egész forintra kerekítve számítja a kedvezményt, a szállítási díj nem változik. A 15 000 Ft-os ingyenes szállítási határ a kedvezmény előtti részösszegre vonatkozik. A kód a rendelésben mentésre kerül. A kódlista a CouponService osztályban módosítható.

## Ellenőrzés

```bash
python3 tests/integration_smoke.py
```

Kizárólag tesztadatbázison futtasd: két kitalált fiókot és egy tesztrendelést hoz létre, illetve csökkenti egy termék készletét. A 2026-12-05-i futás sikeres volt: katalógus, regisztráció, hibás jelszó, munkamenet, kosár, kedvencek, rendelés, szállítás, készlet, idempotencia, jogosultság és kijelentkezés.

Böngészőben ellenőrizd a termékkártyákat, vendégkosarat, regisztrációt, belépést, kosár és kedvencek újratöltését, pénztárat, rendelési előzményeket és kilépést. A teljes automatikus böngészőteszt nem futott le.

## Határok

Helyi vizsgademó, nem éles webshop. Google OAuth, valódi bankkártyás fizetés, valódi kiszállítás, admin UI és éles HTTPS/üzemeltetési konfiguráció nincs kész. A tesztadatbázis nem tartalmaz valódi vásárlókat. A csapatnak át kell néznie és jóvá kell hagynia az adatmodell és az API módosításait, mielőtt az integráció a közös távoli ágakra kerül.
