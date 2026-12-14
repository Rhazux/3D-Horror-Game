// Offline state checks for this project's own atlas. No third-party modules.
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");
const check = require("node:assert/strict");
const dir = process.argv[2] || path.join(__dirname, "../../../docs/atlas-0.18");
const read = f => fs.readFileSync(path.join(dir, f), "utf8");
const doc = read("index.html");
const photos = JSON.parse(read("data/index.json"));
class Widget {
  constructor() {
    this.value = this.textContent = "";
    this.hidden = this.checked = this.open = false;
    this.children = [];
    this.style = {setProperty: (key, val) => {this.style[key]=val;}};
    this.classList = {
      toggle: (k, yes) => {this[k]=yes ?? !this[k];return this[k];},
      remove: k => {this[k]=false;}
    };
  }
  appendChild(x) {this.children.push(x);}
  append(...args) {this.children.push(...args);}
  replaceChildren(...args) {this.children = args; this.value=""; this.textContent="";}
  setAttribute(k,v) {this[k]=v;}
  showModal() {this.open=true;}
  close() {this.open=false;this.onclose?.();}
  pause() {}
  play() {return Promise.resolve();}
}
const fields = Object.fromEntries([...doc.matchAll(/\bid="([^"]+)"/g)].map(m=>[m[1],new Widget()]));
const sandbox = vm.createContext({document: {
  getElementById: k => fields[k], createElement: k => new Widget()
}, Option: class extends Widget {constructor(label,v){super();this.textContent=label;this.value=v;}},Image: Widget});
vm.runInContext(read("entries.js")+"\n"+read("atlas.js"),sandbox);
const $=id=>fields[id];
const select=s=>$("kinds").children.find(w=>w.textContent===s).onclick();
const all=()=>{while(!$("more").hidden)$("more").onclick();return $("list").children;};
check.equal($("film").hidden,true);
$("film").onclick();check.equal($("cinema").open,false);
select("Vše");
const safe=photos.filter(r=>!r[7]);
check.deepEqual(all().map(card=>card.children[0].src),safe.map(r=>r[2]));
select("Místnosti");
$("where").value="Nemocnice";$("where").oninput();
$("search").value="104";$("search").oninput();
check.ok(all().length>=2);
$("list").children[0].onclick();
check.ok($("photo").open);
$("older").onclick();check.equal($("compare").style["--pos"],"100%");
$("newer").onclick();check.equal($("compare").style["--pos"],"0%");
$("leave").onclick();
$("clear").onclick();$("spoilers").checked=true;$("spoilers").onchange();
select("Vše");
check.equal(all().length,photos.length);
$("pair").onclick();check.equal(all().length,photos.filter(x=>x[3]).length);
$("film").onclick();check.equal($("movie").src,"pripad04.mp4");
$("stop").onclick();$("spoilers").checked=false;$("spoilers").onchange();
check.equal($("film").hidden,true);
$("pair").onclick();
$("clear").onclick();
select("Modely");
const trays=all();
check.equal(trays.length,378);
const films=new Set();
for(const tray of trays) {
 tray.onclick();
 check.equal($("spin").hidden,false);
 $("spin").onclick();
 check.equal($("movie").loop,true);
 const film=$("movie").src;
 check.ok(fs.statSync(path.join(dir,film)).size>500);
 films.add(film);
 $("stop").onclick();
 $("leave").onclick();
}
check.equal(films.size,189);
$("familySite").value="Kaple";$("familySite").oninput();
check.equal(all().length,photos.filter(x=>x[0]==="Modely"&&x[9].includes("Kaple")).length);
$("clear").onclick();$("familyState").value="přesměrováno na Workshop";$("familyState").oninput();
check.equal(all().length,24);
$("clear").onclick();

$("reel").onclick();check.equal($("movie").loop,false);$("stop").onclick();
select("Služebna");all()[0].onclick();check.equal($("spin").hidden,true);$("leave").onclick();
select("Kontroly");check.equal($("results").hidden,false);
check.match(doc,/id="bench"[^>]*><table>/);
console.log("Atlas controls PASS",photos.length,safe.length);
