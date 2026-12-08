// Rendelési előzmények a bejelentkezett felhasználó saját rendeléseiből.
(() => {
    const $ = id => document.getElementById(id);
    const lista = $("rendeles-lista");
    const allapot = $("rendeles-allapot");
    const penz = n => new Intl.NumberFormat("hu-HU").format(n) + " Ft";
    const datum = n => new Intl.DateTimeFormat("hu-HU", {dateStyle:"long", timeStyle:"short"}).format(new Date(n * 1000));
    const katalogus = Object.values(CozyTermekek).flat();
    const elem = (tag, szoveg, osztaly) => {
        const e = document.createElement(tag);
        if (szoveg !== undefined) e.textContent = szoveg;
        if (osztaly) e.className = osztaly;
        return e;
    };
    function sor(cim, ertek) {
        const e = elem("div", undefined, "osszesito-sor");
        e.append(elem("span", cim), elem("strong", ertek));
        return e;
    }
    function kartya(o) {
        const card = elem("article", undefined, "penztar-doboz");
        const fej = elem("div", undefined, "rendeles-fej");
        const cim = elem("div");
        cim.append(elem("h2", o.number), elem("p", datum(o.created_at), "rendeles-datum"));
        const statusz = {demo_received:"Tesztrendelés rögzítve", pending:"Feldolgozás alatt", shipped:"Kiszállítás alatt", delivered:"Kézbesítve", cancelled:"Törölve"};
        fej.append(cim, elem("span", statusz[o.status] || o.status || "Ismeretlen állapot", "rendeles-statusz"));
        const info = elem("div", undefined, "rendeles-osszegzes");
        info.append(elem("p", "Fizetés: " + ({cod:"Utánvét (demó)",card_demo:"Bankkártya (demó)"}[o.payment] || "Ismeretlen")), elem("p", "Végösszeg: " + penz(o.total)));
        const resz = elem("details", undefined, "rendeles-reszletek");
        resz.append(elem("summary", "Rendelés részletei (" + o.items.reduce((s,t) => s+t.quantity,0) + " db termék)"));
        for (const t of o.items) {
            const row = elem("div", undefined, "penztar-termek");
            const img = elem("img");
            img.src = katalogus.find(x => x.id === t.id)?.kep || "termekkep-hianyzik.svg";
            img.alt = "";
            row.append(img, elem("span", t.name + " · " + t.quantity + " db × " + penz(t.price)), elem("strong", penz(t.price*t.quantity)));
            resz.append(row);
        }
        resz.append(sor("Részösszeg", penz(o.subtotal)));
        if (o.coupon_code && o.discount > 0) resz.append(sor("Kupon: " + o.coupon_code, "−" + penz(o.discount)));
        resz.append(sor("Szállítás", o.shipping ? penz(o.shipping) : "Ingyenes"), sor("Végösszeg", penz(o.total)));
        card.append(fej, info, resz);
        return card;
    }
    async function betolt() {
        lista.replaceChildren();
        $("rendeles-vendeg").hidden = true;
        $("rendeles-ures").hidden = true;
        $("rendeles-ujra").hidden = true;
        allapot.hidden = false;
        allapot.classList.remove("fiok-hiba");
        allapot.textContent = "Rendelések betöltése…";
        try {
            if (!["http:","https:"].includes(location.protocol)) throw new Error("Indítsd el a Spring Boot kiszolgálót, és nyisd meg a http://127.0.0.1:8080 címet.");
            const r = await fetch("/api/orders", {credentials:"same-origin",cache:"no-store"});
            if (r.status === 401) {
                allapot.hidden = true;
                $("rendeles-vendeg").hidden = false;
                return;
            }
            const d = await r.json().catch(() => null);
            if (!r.ok || !Array.isArray(d?.orders)) throw new Error(d?.error || d?.message || "A rendelési API nem elérhető. Ellenőrizd a helyi kiszolgálót.");
            const cards = d.orders.map(kartya);
            lista.replaceChildren(...cards);
            allapot.hidden = true;
            $("rendeles-ures").hidden = cards.length !== 0;
        } catch (e) {
            allapot.textContent = e.message || "Nem sikerült betölteni a rendeléseket.";
            allapot.classList.add("fiok-hiba");
            $("rendeles-ujra").hidden = false;
        }
    }
    $("rendeles-ujra").addEventListener("click", betolt);
    betolt();
    window.addEventListener("pageshow", e => { if (e.persisted) betolt(); });
})();
