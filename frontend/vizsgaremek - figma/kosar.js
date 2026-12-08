let kosar = CozyKosar.beolvas();

const kosarLista = document.getElementById("kosar-lista");
const reszosszegElem = document.getElementById("reszosszeg");
const vegosszegElem = document.getElementById("vegosszeg");
const kosarSzamElem = document.getElementById("kosar-szam");

function penzFormazas(osszeg) {
    return osszeg.toLocaleString("hu-HU") + " Ft";

}

let kupon = null, kuponEllenorzes = false;
const kuponInput = document.getElementById("kuponkod");
const kuponUzenet = document.getElementById("kupon-uzenet");
async function kuponBevaltasa(code, visszaallitas = false) {
    kuponEllenorzes = true;
    kosarMegjelenitese();
    try {
        kupon = await CozyKupon.validate(code);
        CozyKupon.save(kupon.code);
        kuponInput.value = kupon.code;
        kuponUzenet.textContent = kupon.code + " – " + kupon.percent + "% kedvezmény.";
        kuponUzenet.classList.remove("kupon-hiba");
    } catch (e) {
        if (visszaallitas) { CozyKupon.clear(); kuponInput.value = ""; }
        kuponUzenet.textContent = e.message || "A kupon ellenőrzése nem sikerült.";
        kuponUzenet.classList.add("kupon-hiba");
    } finally {
        kuponEllenorzes = false;
        kosarMegjelenitese();
    }
}
let mentesFolyamatban=false;
async function kosarMentese() {
    mentesFolyamatban=true;
    document.querySelectorAll("#kosar-lista button,.penztar-gomb").forEach(b=>b.disabled=true);
    await CozyKosar.ment(kosar);
    kosar=CozyKosar.beolvas();
    mentesFolyamatban=false;
    kosarMegjelenitese();

}

function mennyisegModositas(id, valtozas) {
    if(mentesFolyamatban)return;
    const termek = kosar.find(
        elem => String(elem.id) === String(id)
    );

    if (!termek) {
        return;
    }

    termek.mennyiseg += valtozas;

    if (termek.mennyiseg <= 0) {

        kosar = kosar.filter(
            elem => String(elem.id) !== String(id)
        );

    }
    kosarMentese();

}


function termekTorles(id) {
    if(mentesFolyamatban)return;

    kosar = kosar.filter(
        elem => String(elem.id) !== String(id)
    );

    kosarMentese();

}

function kosarMegjelenitese() {

    kosarLista.innerHTML = "";

    if (kosar.length === 0) {

        kosarLista.innerHTML = `
            <div class="ures-kosar">
                <h3>A kosarad jelenleg üres ☕</h3>
                <p>
                    Fedezd fel termékeinket,
                    és találd meg a kedvencedet!
                </p>
            </div>
        `;

    }

    kosar.forEach(termek => {

        const teljesAr = termek.ar * termek.mennyiseg;
        const kartya = document.createElement("div");

        kartya.className = "kosar-termek";

        kartya.innerHTML = `
            <img src="termekkep-hianyzik.svg" alt="">

            <div class="kosar-termek-adatok">

                <h3></h3>

                <p>
                    ${penzFormazas(termek.ar)} / db
                </p>

                <div class="mennyiseg-vezerlo">

                    <button class="csokkentes"
                            type="button">−</button>

                    <span>${termek.mennyiseg}</span>

                    <button class="noveles"
                            type="button">+</button>

                </div>

            </div>

            <div class="kosar-termek-jobb">

                <span class="kosar-termek-ar">
                    ${penzFormazas(teljesAr)}
                </span>

                <button class="torles-gomb"
                        type="button">
                    Törlés
                </button>

            </div>
        `;

        kartya.querySelector("img").src = termek.kep;
        kartya.querySelector("img").alt = termek.nev;
        const nevCim = kartya.querySelector("h3");
        const termekUrl = CozyTermekOldal.url(termek);
        if (termekUrl) {
            const link = document.createElement("a");
            link.href = termekUrl;
            link.className = "kosar-termek-nev-link";
            link.textContent = termek.nev;
            nevCim.append(link);
        } else nevCim.textContent = termek.nev;

        kartya.querySelector(".csokkentes")
            .addEventListener("click", () => {

                mennyisegModositas(termek.id, -1);

            });

        kartya.querySelector(".noveles")
            .addEventListener("click", () => {

                mennyisegModositas(termek.id, 1);

            });

        kartya.querySelector(".torles-gomb")
            .addEventListener("click", () => {

                termekTorles(termek.id);

            });

        kosarLista.appendChild(kartya);

    });

    const osszeg = kosar.reduce(
        (total, termek) => {

            return total + termek.ar * termek.mennyiseg;

        }, 0
    );

    reszosszegElem.textContent = penzFormazas(osszeg);

    const kedvezmeny = CozyKupon.discount(osszeg, kupon);
    document.getElementById("kupon-sor").hidden = !kupon;
    document.getElementById("kupon-kedvezmeny").textContent = "−" + penzFormazas(kedvezmeny);
    document.getElementById("kupon-torles").hidden = !kupon;
    document.getElementById("kupon-torles").disabled = kuponEllenorzes;
    document.getElementById("kupon-bevaltas").disabled = kuponEllenorzes || !kosar.length;
    kuponInput.disabled = kuponEllenorzes || !kosar.length;
    vegosszegElem.textContent = penzFormazas(osszeg-kedvezmeny+(kosar.length&&osszeg<15000?1490:0));
    const penztarGomb = document.querySelector(".penztar-gomb");
    penztarGomb.disabled = !kosar.length || kuponEllenorzes || mentesFolyamatban;
    const szallitas = document.getElementById("kosar-szallitas");
    const info = document.getElementById("kosar-szallitas-info");
    szallitas.textContent = !kosar.length ? "–" : osszeg >= 15000 ? "Ingyenes" : penzFormazas(1490);
    info.textContent = osszeg >= 15000 ? "Elérted az ingyenes szállítást!" : "Még " + penzFormazas(15000-osszeg) + " az ingyenes szállításig." ;

    const darab = kosar.reduce(
        (total, termek) => {

            return total + termek.mennyiseg;

        }, 0
    );
 
    kosarSzamElem.textContent = darab;

}

kosarMegjelenitese();
document.getElementById("kupon-urlap").addEventListener("submit", e => {
    e.preventDefault();
    if (!kuponEllenorzes && kosar.length) kuponBevaltasa(kuponInput.value);
});
document.getElementById("kupon-torles").addEventListener("click", () => {
    kupon = null; CozyKupon.clear(); kuponInput.value = "";
    kuponUzenet.textContent = ""; kosarMegjelenitese();
});
if (CozyKupon.read() && kosar.length) {
    kuponBevaltasa(CozyKupon.read(), true);
}
window.addEventListener("pageshow", e => { if (e.persisted) location.reload(); });

document.querySelector(".penztar-gomb").addEventListener("click", () => { if (!mentesFolyamatban && kosar.length) location.href = "penztar.html"; });
