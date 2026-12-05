// Load dependent classic scripts in their original order after the account state is available.
(() => {
    const names=document.currentScript.dataset.scripts.split(" ");
    CozyState.ready.then(async()=>{
        for(const name of names) await new Promise((resolve,reject)=>{
            const s=document.createElement("script");s.src=name;s.async=false;
            s.onload=resolve;s.onerror=()=>reject(new Error("Nem sikerült betölteni: "+name));
            document.body.append(s);
        });
    }).catch(err=>{const p=document.createElement("p");p.setAttribute("role","alert");p.textContent=err.message;document.body.prepend(p);});
})();
