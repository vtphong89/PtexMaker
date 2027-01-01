const r=new TextEncoder,l=n=>String(n).normalize("NFD").replace(/[\u0300-\u036f]/g,"").replace(/đ/g,"d").replace(/Đ/g,"D").replace(/[^ -~]/g,"?").replace(/[()\\]/g," ");function $(n){for(let t=2;t+9<n.length;){if(n[t]!==255){t++;continue}const e=n[t+1];if(e>=192&&e<208&&![196,200,204].includes(e))return{h:n[t+5]*256+n[t+6],w:n[t+7]*256+n[t+8],kenh:n[t+9]};t+=2+n[t+2]*256+n[t+3]}return null}class u{constructor(){this.doan=[],this.dai=0,this.cho=[],this.trang=[],this.ghi(`%PDF-1.4
`),this.so=2,this.f1=this.vat("<</Type/Font/Subtype/Type1/BaseFont/Helvetica>>"),this.f2=this.vat("<</Type/Font/Subtype/Type1/BaseFont/Helvetica-Bold>>")}ghi(...t){for(const e of t){const o=typeof e=="string"?r.encode(e):e;this.doan.push(o),this.dai+=o.length}}vat(...t){return this.vatSo(++this.so,...t)}vatSo(t,...e){return this.cho[t]=this.dai,this.ghi(`${t} 0 obj
`,...e,`
endobj
`),t}dong(t,e){return this.vat(`<<${t}/Length ${e.length}>>
stream
`,e,`
endstream`)}themTrang(t,{rong:e=595.28,cao:o=null,net:s="",nhan:h=""}={}){const i=$(t);if(!i)return!1;const c=e/i.w,a=o||i.h*c,d=h?24:0,g=this.dong(`/Type/XObject/Subtype/Image/Width ${i.w}/Height ${i.h}/ColorSpace/${i.kenh===1?"DeviceGray":"DeviceRGB"}/BitsPerComponent 8/Filter/DCTDecode`,t),p=this.dong("",r.encode(`${h?`BT /F1 10 Tf 18 ${(a+8).toFixed(1)} Td (${l(h)}) Tj ET
`:""}q ${e} 0 0 ${a.toFixed(2)} 0 0 cm /A Do Q
${s?`q ${c.toFixed(6)} 0 0 ${(-a/i.h).toFixed(6)} 0 ${a.toFixed(2)} cm
${s}Q`:""}`));return this.trang.push(this.vat(`<</Type/Page/Parent 2 0 R/MediaBox[0 0 ${e} ${(a+d).toFixed(2)}]/Resources<</XObject<</A ${g} 0 R>>/Font<</F1 ${this.f1} 0 R/F2 ${this.f2} 0 R>>>>/Contents ${p} 0 R>>`)),!0}ket(t=null){const e=t?this.dong("",r.encode(JSON.stringify(t))):0;this.vatSo(1,`<</Type/Catalog/Pages 2 0 R${e?`/PTexMakerData ${e} 0 R`:""}>>`),this.vatSo(2,`<</Type/Pages/Kids[${this.trang.map(s=>s+" 0 R").join(" ")}]/Count ${this.trang.length}>>`);const o=this.dai;return this.ghi(`xref
0 ${this.so+1}
0000000000 65535 f 
${this.cho.slice(1).map(s=>String(s).padStart(10,"0")+` 00000 n 
`).join("")}trailer
<</Size ${this.so+1}/Root 1 0 R>>
startxref
${o}
%%EOF
`),new Blob(this.doan,{type:"application/pdf"})}}export{u as TepPdf,$ as coJpeg,l as khongDauAscii};
