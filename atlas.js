"use strict";
const el=id=>document.getElementById(id);
let scope="Služebna",paired=false,filtered=[],index=0,loaded=0;
const coll=new Intl.Collator("cs",{numeric:true});
const norm=s=>s.toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g,"");
const assign=(e,s)=>el(e).textContent=s;
function options(id,values,first,reset){
 const old=el(id).value;
 el(id).replaceChildren(new Option(first,""),...Array.from(new Set(values.filter(Boolean))).sort(coll.compare).map(x=>new Option(x,x)));
 if(!reset&&values.includes(old))el(id).value=old;
}
function tabs(){
 const all=["Vše",...new Set(photos.filter(r=>!r[7]||el("spoilers").checked).map(r=>r[0])),"Kontroly"];
 if(!all.includes(scope))scope="Vše";
 el("kinds").replaceChildren(...all.map(name=>{
  const btn=document.createElement("button");btn.textContent=name;btn.setAttribute("aria-pressed",name===scope);
  if(name===scope)btn.className="current";
  btn.onclick=()=>{scope=name;el("search").value="";tabs();update(true)};return btn;
 }));
}
function update(reset){
 const res=scope==="Kontroly";
 el("bar").hidden=res;el("results").hidden=!res;
 el("film").hidden=!el("spoilers").checked;
 const data=photos.filter(r=>(scope==="Vše"||scope===r[0])&&(!r[7]||el("spoilers").checked)&&(!paired||r[3]));
 options("where",data.map(r=>r[4]),"Všechny oblasti",reset);
 let a=data.filter(r=>!el("where").value||r[4]===el("where").value);
 options("topics",a.map(r=>r[5]),"Všechny detaily",reset);
 const modelScope=scope==="Modely";
 el("familySite").hidden=el("familyState").hidden=!modelScope;
 if(modelScope){
  options("familySite",a.flatMap(r=>r[9]),"Všechny mapy",reset);
  options("familyState",a.map(r=>r[10]),"Všechny stavy",reset);
  a=a.filter(r=>(!el("familySite").value||r[9].includes(el("familySite").value))
     &&(!el("familyState").value||r[10]===el("familyState").value));
 }
 const words=norm(el("search").value).split(/\s+/).filter(Boolean);
 filtered=a.filter(r=>!el("topics").value||r[5]===el("topics").value).filter(r=>words.every(w=>norm(r.join(" ")).includes(w)));
 el("list").replaceChildren();loaded=0;
 assign("position",res?"":filtered.length+" záběrů  /  "+filtered.filter(r=>r[3]).length+" dvojic");
 if(!filtered.length&&!res)assign("list","Pro tento výběr nejsou snímky. Zkuste jiný filtr.");
 more();
}
function more(){
 const max=Math.min(loaded+24,filtered.length);
 for(;loaded<max;loaded++){
  const i=loaded,r=filtered[i],card=document.createElement("button"),img=new Image(),st=document.createElement("strong"),n=document.createElement("small");
  img.alt=r[1];img.loading="lazy";img.src=r[2];card.className="item";card.onclick=()=>show(i);
  st.textContent=r[1];n.textContent=[r[4],r[2].startsWith("images/panels03/")?(r[3]?"02 ↔ 03":"03"):(r[3]?"I ↔ 02":"02"),r[7]?"řešení":r[0]==="Modely"?"↻ 360°":""].filter(Boolean).join("  /  ");
  card.append(img,n,st);el("list").appendChild(card);
 }
 el("more").hidden=max>=filtered.length;
}
function range(x){
 const num=Number(x);el("slide").value=num;
 el("compare").style.setProperty("--pos",num+"%");
 el("line").hidden=!num||num===100;
 el("compare").classList.remove("large");
 if(filtered[index])el("top").src=filtered[index][2];
}
function orbitName(row){
 const m=/^images\/modelsZ\/(\d{3})-[01]\.jpg$/.exec(row[2]);
 return m?"turn/"+m[1]+".mp4":"";
}
el("spin").onclick=()=>{
 const r=filtered[index],file=orbitName(r);
 if(!file)return;
 assign("filmname",r[1].split(" • ")[0]+"  ·  360°  /  Ledger 02");
 el("movie").src=file;
 el("movie").loop=true;
 el("cinema").showModal();
 el("movie").play().catch(()=>{});
};
function show(i){
 index=(i+filtered.length)%filtered.length;
 const r=filtered[index];
 el("spin").hidden=!orbitName(r);
 assign("number",[index+1+" / "+filtered.length,r[4]].join("  ·  "));
 assign("title",r[1]);assign("note",r[8]||r[6]);
 const currentDesk=r[2].startsWith("images/panels03/");
 assign("older",currentDesk?"Ledger 02":"0.17 I");
 assign("newer",currentDesk?"Ledger 03":"Ledger 02");
 el("bottom").alt=currentDesk?"Ledger 02":"0.17 I";
 el("top").alt=currentDesk?"Ledger 03":"Ledger 02";
 el("bottom").src=el("open1").href=r[3]||r[2];el("open2").href=r[2];
 for(const x of ["open1","older","slide"])el(x).hidden=!r[3];
 range(r[3]?50:0);
 if(!el("photo").open)el("photo").showModal();
}
el("slide").oninput=e=>range(e.target.value);
el("prev").onclick=()=>show(index-1);el("next").onclick=()=>show(index+1);
el("older").onclick=()=>range(100);el("newer").onclick=()=>range(0);
el("leave").onclick=()=>el("photo").close();
el("photo").onkeydown=e=>{
 if(e.target.id==="slide")return;
 if(e.key==="ArrowLeft")show(index-1);
 if(e.key==="ArrowRight")show(index+1);
};
el("compare").onclick=()=>{
 const full=el("compare").classList.toggle("large");
 if(full){
  const before=el("slide").value>=50&&filtered[index][3];el("top").src=before||filtered[index][2];el("compare").style.setProperty("--pos","0%");
 }else range(el("slide").value);
};
el("more").onclick=more;
for(const k of ["where","topics","familySite","familyState","search"])el(k).oninput=()=>update(false);
el("spoilers").onchange=()=>{tabs();update(true)};
el("pair").onclick=()=>{paired=!paired;el("pair").classList.toggle("current",paired);update(false)};
el("clear").onclick=()=>{el("search").value="";paired=false;el("pair").classList.remove("current");update(true)};
function play(isFull){
 el("movie").loop=false;
 if(isFull&&!el("spoilers").checked)return;
 assign("filmname",isFull?"Postup s řešením":"Čtyři adresy");
 el("movie").src=isFull?"pripad04.mp4":"adresy04.mp4";el("cinema").showModal();el("movie").play().catch(()=>{});
}
el("reel").onclick=()=>play(false);el("film").onclick=()=>play(true);
el("stop").onclick=()=>el("cinema").close();el("cinema").onclose=()=>el("movie").pause();
tabs();update(true);