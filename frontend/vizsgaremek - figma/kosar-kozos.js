const CozyKosar = (() => {
    function beolvas(){
        return CozyState.read("cart").map(({id,quantity})=>({...CozyState.products.get(id),mennyiseg:quantity})).filter(t=>t.nev);
    }
    async function ment(kosar){
        try {
            if(kosar.some(t=>!Number.isSafeInteger(t.mennyiseg)||t.mennyiseg<1||t.mennyiseg>99))throw new Error("Legfeljebb 99 db termék tehető a kosárba.");
            await CozyState.save("cart",kosar);
            return true;
        }catch(e){alert(e.message||"A kosár mentése nem sikerült.");return false;}
    }
    return {beolvas,ment};
})();
