# Cozy Cup – fiók frontend és helyi demó

## Indítás
A frontend mappában futtasd: `python3 fiok_demo.py`
Nyisd meg: http://127.0.0.1:8765
A dupla kattintással megnyitott HTML (file://) esetén a fiók API nem működik.
Csak kitalált tesztadatokat használj. A demó kizárólag a saját gépen hallgat.
A demó adatbázisa a projektmappán kívül van: ~/.local/share/cozy-cup-demo/users.sqlite3
A két helyi projektpéldány ugyanazt a demó-adatbázist használja. A szerver Ctrl+C-vel állítható le.

## API-szerződés a későbbi backendhez
A fiok.js azonos eredetű /api/auth végpontokat használ.
- POST /api/auth/register: {username, firstname, lastname, email, password}; 201 {ok:true}
- POST /api/auth/login: {email, password}; 200 {user:{id,username,firstname,lastname,email}}, HttpOnly munkamenet-süti
- GET /api/auth/me: 200 {user:...} vagy {user:null}
- POST /api/auth/logout: {}; 200 {user:null}, munkamenet törlése
- Hiba: megfelelő HTTP státusz, {error:"magyar hibaüzenet"}.
A meglévő Spring Boot backend_nora ág regisztrációs végpontja ettől eltér, és a megtekintett változatban nincs jelszóhash-elés vagy login. Éles összekötés előtt a backend csapattal egyeztetni kell az API-t, szerveroldali jogosultságokat, jelszóhash-elést, HTTPS/Secure sütit, CSRF-védelmet, e-mail-ellenőrzést, jelszó-visszaállítást és éles naplózást. A Python demó nem éles telepítésre való.

## Pénztár – kizárólag helyi demó
- POST /api/orders: request_id (UUID), lastname, firstname, email, phone, zip, city, street, note, payment (cod/card_demo), demo_ack (true), items [{id, quantity}].
- 201 (vagy azonos kérés ismétlésekor 200): {order:{number,total,payment}}.
- Az árakat a szerver a termekek.js katalógusból állapítja meg. A szállítás demóára 1490 Ft, 15000 Ft-tól 0 Ft.
- A rendelés a demo_orders táblába kerül; vendégként és belépve is leadható, utóbbi esetben a user_id a munkamenetből származik.
- Csak kitalált tesztadatok használhatók. Nincs valódi fizetés, kiszállítás vagy e-mail küldés.
- A végleges Spring Boot integrációhoz külön rendelési végpont, hitelesített felhasználói jogosultságok és adatbázis-tranzakciós készletkezelés szükséges.
- A backend módosítása után indítsd újra a helyi Python demókiszolgálót.

## Rendelési előzmények
- GET /api/orders: hitelesített munkamenet szükséges, nélküle 401.
- 200: {orders:[{number,created_at,items:[{id,name,quantity,price}],subtotal,shipping,total,payment,status}]}.
- A created_at Unix-időbélyeg másodpercben; a lista legújabb rendeléssel kezdődik.
- A szerver kizárólag a munkamenet felhasználójához tartozó rendeléseket adja vissza; vendégrendelés és kapcsolattartási adatok nem jelennek meg.
- Elérés: Fiókom → Rendeléseim. A sikeres tesztrendelés után is elérhető bejelentkezett vásárlónak.
- A végleges backendnek ezt a szerződést vagy a hozzá egyeztetett frontend-adaptert kell biztosítania.

## Google-fiókos bejelentkezés (helyi demó)
A Google Identity Services hivatalos gombja ID tokent ad; a szerver a Google Auth könyvtárral ellenőrzi az aláírást, a kibocsátót, a közönséget és lejáratot, valamint az egyszer használható nonce-ot és az ellenőrzött e-mailt. A Google sub azonosítóhoz külön fiókkapcsolat tartozik; meglévő jelszavas fiókot nem kapcsolunk össze automatikusan e-mail alapján. Nem tárolunk Google ID tokent vagy Google jelszót.
1. Google Cloud Console → Google Auth Platform → Clients → Create client → Web application.
2. Authorized JavaScript origins: http://127.0.0.1:8765 (opcionálisan http://localhost:8765). A felugró ID-token callbackhez nem szükséges redirect URI.
3. A nyilvános OAuth Client ID-t állítsd be a szerver indításakor (a Client Secret nem szükséges):
   COZY_GOOGLE_CLIENT_ID='SAJAT_CLIENT_ID.apps.googleusercontent.com' python3 fiok_demo.py
4. Ha szükséges, külön Python virtuális környezetben telepítsd: pip install google-auth requests. Konfiguráld a Google Auth Platform Branding/Audience beállításait; az alkalmazás és a fiók szabályai szerint engedélyezett tesztfelhasználóval próbáld ki.
5. Nyisd meg a fiókoldalt HTTP-n. A Google-gomb csak érvényes konfiguráció esetén jelenik meg.
- GET /api/auth/google/config: {enabled,client_id,nonce} (ha konfigurált).
- POST /api/auth/google: {credential}; siker esetén a meglévő {user:...} válasz és HttpOnly Cozy Cup munkamenet.
- A Spring Boot végleges backendhez ugyanezt a token-ellenőrzést és fiókazonosítást kell implementálni. A helyi demó nem éles szerver.
