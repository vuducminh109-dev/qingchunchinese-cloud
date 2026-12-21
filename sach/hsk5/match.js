/* drag-to-connect matching exercise */
function matchHTML(l,e){const groups=[];e.items.forEach(it=>{const k=JSON.stringify(it.o);let g=groups[groups.length-1];if(!g||g.k!==k){g={k,o:it.o,L:[],P:[]};groups.push(g)}const name=it.s.replace(/^（\d+）\s*/,'').replace(/\s*[——-]+\s*＿＿.*$/,'');g.L.push(name);it.a.forEach(a=>g.P.push(g.L.length-1+'>'+a))});
 return groups.map((g,gi)=>{const id=l.id+':'+e.id+':m'+gi;const R=g.o.map((o,i)=>[o,(i*5+2)%g.o.length]).sort((a,b)=>a[1]-b[1]).map(x=>x[0]);
  return `<div class="mtw"><div class="mt zh" data-id="${id}" data-p='${JSON.stringify(g.P)}'><div class="col">${g.L.map((x,i)=>`<div class="mn l" data-s="l" data-v="${i}">${x}</div>`).join('')}</div><div class="col">${R.map(x=>`<div class="mn r" data-s="r" data-v="${x}">${x}</div>`).join('')}</div><svg></svg></div><div class="mtb"><button class="go mck">Kiểm tra</button><button class="go msh">Xem đáp án</button><button class="go mrs">Làm lại</button><span class="sc"></span><span class="note">Kéo từ chấm bên trái sang chấm bên phải (hoặc bấm lần lượt hai từ). Bấm lại để xoá nối.</span></div></div>`}).join('')}
(function(){
const NS='http://www.w3.org/2000/svg';
const get=m=>{try{return JSON.parse(S.opt[m.dataset.id]||'[]')}catch(e){return[]}};
const put=(m,a)=>{S.opt[m.dataset.id]=JSON.stringify(a);save()};
const node=(m,s,v)=>[...m.querySelectorAll('.mn.'+s)].find(n=>n.dataset.v==v);
function line(m,a,b,cls){const svg=m.querySelector('svg'),r=m.getBoundingClientRect(),ra=a.getBoundingClientRect(),rb=b.getBoundingClientRect();const l=document.createElementNS(NS,'line');l.setAttribute('x1',ra.right-r.left);l.setAttribute('y1',ra.top+ra.height/2-r.top);l.setAttribute('x2',rb.left-r.left);l.setAttribute('y2',rb.top+rb.height/2-r.top);if(cls)l.setAttribute('class',cls);svg.appendChild(l);return l}
function draw(m,marks){const svg=m.querySelector('svg');svg.innerHTML='';const c=get(m);m.querySelectorAll('.mn').forEach(n=>n.classList.remove('has'));
 c.forEach(p=>{const [i,o]=p.split('>');const a=node(m,'l',i),b=node(m,'r',o);if(a&&b){a.classList.add('has');b.classList.add('has');line(m,a,b,marks?(JSON.parse(m.dataset.p).includes(p)?'ok':'no'):'')}});
 if(marks){JSON.parse(m.dataset.p).forEach(p=>{if(!c.includes(p)){const [i,o]=p.split('>');const a=node(m,'l',i),b=node(m,'r',o);if(a&&b)line(m,a,b,'miss')}})}}
function toggle(m,a,b){const l=a.dataset.s=='l'?a:b,r=a.dataset.s=='l'?b:a;const p=l.dataset.v+'>'+r.dataset.v;let c=get(m);c=c.includes(p)?c.filter(x=>x!=p):c.concat(p);put(m,c);m.parentNode.querySelector('.sc').textContent='';draw(m)}
let drag=null,sel=null;
document.addEventListener('pointerdown',e=>{const n=e.target.closest('.mn');if(!n||!n.closest('.mt'))return;const m=n.closest('.mt');e.preventDefault();drag={m,n,moved:false,tmp:null};});
document.addEventListener('pointermove',e=>{if(!drag)return;const {m,n}=drag;const d=Math.hypot(e.movementX,e.movementY);if(!drag.moved&&d<1)return;drag.moved=true;const svg=m.querySelector('svg'),r=m.getBoundingClientRect(),rn=n.getBoundingClientRect();if(!drag.tmp){drag.tmp=document.createElementNS(NS,'line');drag.tmp.setAttribute('class','tmp');svg.appendChild(drag.tmp)}
 const left=n.dataset.s=='l';drag.tmp.setAttribute('x1',(left?rn.right:rn.left)-r.left);drag.tmp.setAttribute('y1',rn.top+rn.height/2-r.top);drag.tmp.setAttribute('x2',e.clientX-r.left);drag.tmp.setAttribute('y2',e.clientY-r.top)});
document.addEventListener('pointerup',e=>{if(!drag)return;const {m,n,moved,tmp}=drag;drag=null;if(tmp)tmp.remove();
 const t=document.elementFromPoint(e.clientX,e.clientY),to=t&&t.closest('.mn');
 if(moved&&to&&to!==n&&to.closest('.mt')===m&&to.dataset.s!==n.dataset.s){toggle(m,n,to);if(sel){sel.classList.remove('sel');sel=null}return}
 if(!moved||to===n){if(sel&&sel!==n&&sel.closest('.mt')===m&&sel.dataset.s!==n.dataset.s){toggle(m,sel,n);sel.classList.remove('sel');sel=null}else{if(sel)sel.classList.remove('sel');sel=(sel===n)?null:n;if(sel)sel.classList.add('sel')}}});
document.addEventListener('click',e=>{const t=e.target;const w=t.closest('.mtw');if(!w)return;const m=w.querySelector('.mt'),sc=w.querySelector('.sc');
 if(t.classList.contains('mck')){const need=JSON.parse(m.dataset.p),c=get(m);const ok=c.filter(p=>need.includes(p)).length;sc.textContent=ok+'/'+need.length+' đúng'+(c.length>ok?' · có '+(c.length-ok)+' nối sai':'');draw(m,true)}
 else if(t.classList.contains('msh')){put(m,JSON.parse(m.dataset.p));sc.textContent='';draw(m,true)}
 else if(t.classList.contains('mrs')){put(m,[]);sc.textContent='';draw(m)}});
window.mtInit=function(){requestAnimationFrame(()=>document.querySelectorAll('.mt').forEach(m=>draw(m)))};
window.mtShow=function(){document.querySelectorAll('.mt').forEach(m=>{put(m,JSON.parse(m.dataset.p));draw(m,true)})};
addEventListener('resize',()=>document.querySelectorAll('.mt').forEach(m=>draw(m)));
})();
