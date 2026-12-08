// Csak a kódot tároljuk; a százalékot mindig a szerver adja.
const CozyKupon = (() => {
    const key = "cozyCoupon";
    const read = () => sessionStorage.getItem(key);
    const clear = () => sessionStorage.removeItem(key);
    async function validate(code) {
        if (!/^[A-Za-z]{1,50}$/.test(code)) throw new Error("A kuponkód kizárólag betűkből állhat.");
        const r = await fetch("/api/coupons/" + encodeURIComponent(code), {cache:"no-store"});
        if (!r.ok) throw new Error(r.status === 400 ? "Érvénytelen kuponkód." : "A kupon ellenőrzése nem sikerült.");
        const data = await r.json();
        if (!data.code || !Number.isInteger(data.percent)) throw new Error("A kupon ellenőrzése nem sikerült.");
        return data;
    }
    function save(code) { sessionStorage.setItem(key, code); }
    function discount(subtotal, coupon) { return coupon ? Math.round(subtotal * coupon.percent / 100) : 0; }
    return {read, clear, validate, save, discount};
})();
