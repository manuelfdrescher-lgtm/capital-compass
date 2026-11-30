// ChatGPT-Bildläufer für The Capital Compass (erprobt am 23.11.2026).
// Nutzung: Diesen ganzen Text per javascript_tool in einen frischen ChatGPT-Chat-Tab geben,
// danach in DEMSELBEN Aufruf anhängen:
//   const X=[["01","<Szene auf Englisch>","pf"], ...];   // Optionen: p = Menschen im Bild, f = keine Flaggen
//   window.__run('<MMTT>', X.map(x=>({nn:x[0],p:B(x[1],x[2])}))); 'gestartet'
// Der Läufer arbeitet allein: tippt, sendet, wartet auf "Copy image", klickt "Skip" bei zwei Varianten,
// lädt jedes Bild als cc-art-<MMTT>-<NN>.png herunter. Stand: window.__cc = {log, running, cur}.
window.__cc={log:[],running:true,cur:null};
window.__run=async(mmtt,items)=>{const S=window.__cc;const sleep=ms=>new Promise(r=>setTimeout(r,ms));
const P=()=>[...document.querySelectorAll('div.whitespace-pre-wrap')].filter(d=>d.innerText.trim().startsWith('New unrelated image'));
const after=(a,b)=>!!(a.compareDocumentPosition(b)&Node.DOCUMENT_POSITION_FOLLOWING);
for(const it of items){S.cur=it.nn;try{
 let btn=null,ed=null;
 for(let i=0;i<120;i++){ed=document.querySelector('div[contenteditable="true"][aria-label="Ask ChatGPT"]')||document.querySelector('div[contenteditable="true"]');if(ed)break;await sleep(1500);}
 const before=P().length;
 ed.focus();document.execCommand('selectAll',false,null);document.execCommand('insertText',false,it.p);await sleep(1000);
 for(let i=0;i<120;i++){btn=document.querySelector('button[aria-label="Send"],button[data-testid="send-button"]');if(btn&&!btn.disabled)break;await sleep(1500);}
 btn.click();
 for(let i=0;i<40&&P().length<=before;i++)await sleep(1000);
 const t0=Date.now();let copy=null;
 while(Date.now()-t0<8*60*1000){await sleep(4000);const ps=P();const last=ps[ps.length-1];if(!last)continue;
  const skip=[...document.querySelectorAll('button')].find(b=>/^Skip$/.test(b.innerText.trim())&&after(last,b));if(skip){skip.click();await sleep(3000);continue;}
  copy=[...document.querySelectorAll('button[aria-label="Copy image"]')].find(b=>after(last,b));if(copy)break;}
 if(!copy){S.log.push({nn:it.nn,st:'TIMEOUT',tail:document.body.innerText.slice(-400)});continue;}
 const last=P().slice(-1)[0];let img=null;
 for(let i=0;i<15;i++){img=[...document.querySelectorAll('img')].filter(x=>/generated image/i.test(x.alt||'')&&after(last,x)&&x.naturalWidth>500).pop();if(img)break;copy.scrollIntoView({block:'center'});await sleep(2000);}
 if(!img){S.log.push({nn:it.nn,st:'NOIMG'});continue;}
 const blob=await(await fetch(img.src)).blob();const a=document.createElement('a');a.href=URL.createObjectURL(blob);a.download='cc-art-'+mmtt+'-'+it.nn+'.png';document.body.appendChild(a);a.click();a.remove();
 S.log.push({nn:it.nn,st:'OK',w:img.naturalWidth,h:img.naturalHeight});await sleep(2500);
}catch(e){S.log.push({nn:it.nn,st:'ERR',e:String(e)})}}
S.running=false;S.cur=null;};
const B=(s,o)=>'New unrelated image. Generate a photorealistic editorial news photograph, 3:2 landscape, for a finance newspaper. '+s+' Cinematic documentary photography, natural light, muted desaturated grade, shallow depth of field, ultra sharp. No legible text, no numbers, no brand logos.'+(o.includes('f')?' No flags.':'')+(o.includes('p')?' Anatomically correct arms, wrists and hands, natural body posture.':'');
