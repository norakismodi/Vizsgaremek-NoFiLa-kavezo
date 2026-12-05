// A Google hivatalos gombja; a Google ID tokent csak a szerver hitelesítheti.
(() => {
    const target = document.getElementById("google-gomb");
    const status = document.getElementById("google-allapot");
    if (!target || !status) return;
    const message = (s) => { status.textContent = s; status.hidden = !s; };
    const load = () => new Promise((resolve,reject) => {
        const script = document.createElement("script");
        script.src = "https://accounts.google.com/gsi/client";
        script.async = true;
        script.onload = resolve;
        script.onerror = () => reject(new Error("A Google bejelentkezési szolgáltatása nem elérhető."));
        document.head.append(script);
    });
    async function login(response) {
        if (!response?.credential) return;
        message("Google-bejelentkezés ellenőrzése…");
        try {
            const r = await fetch("/api/auth/google", {
                method:"POST", credentials:"same-origin",
                headers:{"Content-Type":"application/json"},
                body:JSON.stringify({credential:response.credential})
            });
            const d = await r.json().catch(()=>null);
            if (!r.ok || !d?.user) throw new Error(d?.error || "A bejelentkezés nem sikerült.");
            location.replace("fiok.html");
        } catch(e) { message(e.message + " Szükség esetén frissítsd az oldalt."); }
    }
    async function init() {
        try {
            if (!["http:","https:"].includes(location.protocol)) throw new Error("A Google-belépéshez indítsd el a helyi kiszolgálót.");
            const r = await fetch("/api/auth/google/config", {credentials:"same-origin",cache:"no-store"});
            const d = await r.json().catch(()=>null);
            if (!r.ok || !d) throw new Error("A Google-bejelentkezés konfigurációja nem elérhető.");
            if (!d.enabled) { message("A Google-bejelentkezés ebben az integrált változatban még nem érhető el."); return; }
            await load();
            google.accounts.id.initialize({client_id:d.client_id, nonce:d.nonce, callback:login, auto_select:false});
            const width = Math.min(400, Math.max(200, Math.floor(target.getBoundingClientRect().width || 300)));
            google.accounts.id.renderButton(target,{theme:"outline",size:"large",text:"continue_with",shape:"rectangular",locale:"hu",width});
            message("");
        } catch(e) { message(e.message || "A Google-bejelentkezés nem elérhető."); }
    }
    init();
})();
