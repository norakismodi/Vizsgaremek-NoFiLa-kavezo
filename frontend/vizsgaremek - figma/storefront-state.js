// Authenticated cart and favorites live in the database; localStorage is guest-only.
const CozyState = (() => {
    const products = new Map(Object.values(CozyTermekek).flat().map(t => [t.id,t]));
    const keys = {cart:"cozyKosar",favorites:"cozyKedvencek"};
    let logged=false, available=true, account={cart:[],favorites:[]};
    function cleanCart(items) {
        const result=new Map();
        for (const t of Array.isArray(items)?items:[]) {
            const id=Number(t?.id), quantity=Number(t?.quantity ?? t?.mennyiseg);
            if(products.has(id)&&Number.isSafeInteger(quantity)&&quantity>0)
                result.set(id,Math.min(99,(result.get(id)||0)+quantity));
        }
        return [...result].map(([id,quantity])=>({id,quantity}));
    }
    const cleanFavorites = ids => [...new Set((Array.isArray(ids)?ids:[]).filter(id=>Number.isInteger(id)&&products.has(id)))];
    function guest(kind) {
        try {
            const data=JSON.parse(localStorage.getItem(keys[kind]));
            return kind==="cart"?cleanCart(data):cleanFavorites(data);
        } catch {return [];}
    }
    function banner(msg) {
        let p=document.getElementById("cozy-api-error");
        if(!p){p=document.createElement("p");p.id="cozy-api-error";p.className="fiok-hiba";p.setAttribute("role","alert");document.body.prepend(p);}
        p.textContent=msg;
    }
    async function put(kind,data) {
        const r=await fetch("/api/storefront/"+kind,{method:"PUT",credentials:"same-origin",keepalive:true,headers:{"Content-Type":"application/json"},body:JSON.stringify(kind==="cart"?{items:data}:{ids:data})});
        const d=await r.json().catch(()=>null);
        if(!r.ok||!Array.isArray(d?.[kind]))throw new Error(d?.error||d?.message||"Nem sikerült menteni az adatokat.");
        return kind==="cart"?cleanCart(d.cart):cleanFavorites(d.favorites);
    }
    async function load(merge=false) {
        if(!["http:","https:"].includes(location.protocol)){logged=false;return;}
        try {
            const r=await fetch("/api/storefront/state",{credentials:"same-origin",cache:"no-store"});
            if(r.status===401){logged=false;account={cart:[],favorites:[]};available=true;return;}
            if(!r.ok)throw new Error("A fiókadatok nem elérhetők.");
            const d=await r.json();
            logged=true;available=true;
            account={cart:cleanCart(d.cart),favorites:cleanFavorites(d.favorites)};
            if(merge)for(const kind of ["cart","favorites"]){
                const local=guest(kind);
                if(local.length){
                    const combined=kind==="cart"?cleanCart([...account.cart,...local]):cleanFavorites([...account.favorites,...local]);
                    account[kind]=await put(kind,combined);
                    localStorage.removeItem(keys[kind]);
                }
            }
        } catch(e){available=false;banner(e.message+" Nyisd meg újra a weboldalt a Spring Boot kiszolgálón.");}
    }
    function read(kind) {return logged ? structuredClone(account[kind]) : guest(kind);}
    async function save(kind,data){
        if(!available)throw new Error("A kiszolgáló nem elérhető.");
        const cleaned=kind==="cart"?cleanCart(data):cleanFavorites(data);
        if(logged){account[kind]=await put(kind,cleaned);}
        else localStorage.setItem(keys[kind],JSON.stringify(cleaned));
    }
    const ready=load(true);
    return {ready,read,save,reload:()=>load(false),isLogged:()=>logged,products};
})();
