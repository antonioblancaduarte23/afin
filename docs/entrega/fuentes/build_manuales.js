// Afín · Generador de los manuales: convierte un Markdown sencillo en un .docx con portada e índice (formato del PI)
// Autor: Antonio Blanca Duarte
const fs = require('fs'); const path = require('path');
const d = require('docx');
const { Document, Packer, Paragraph, TextRun, HeadingLevel, ImageRun, Table, TableRow, TableCell, WidthType, ShadingType, AlignmentType, TableOfContents, Header, Footer, PageNumber, LevelFormat, BorderStyle, PageBreak, TabStopType } = d;
const [,, mdPath, outPath, docTitle] = process.argv;
const md = fs.readFileSync(mdPath, 'utf8').split('\n');
const FONT = 'Calibri', MONO = 'Consolas';
const W = 9638; // ancho útil A4 con márgenes de 2 cm (11906 - 2*1134)
function pngSize(f){ const b=fs.readFileSync(f); return [b.readUInt32BE(16), b.readUInt32BE(20)]; }
function runs(text, base={}) {
  const out=[]; const re=/(\*\*[^*]+\*\*|`[^`]+`|\*[^*\s][^*]*\*|\[PENDIENTE ANTONIO[^\]]*\])/g; let i=0,m;
  while((m=re.exec(text))){ if(m.index>i) out.push(new TextRun({text:text.slice(i,m.index),...base}));
    const t=m[0];
    if(t.startsWith('**')) out.push(new TextRun({text:t.slice(2,-2),bold:true,...base}));
    else if(t.startsWith('`')) out.push(new TextRun({text:t.slice(1,-1),font:MONO,size:19,...base}));
    else if(t.startsWith('[PENDIENTE')) out.push(new TextRun({text:t,bold:true,highlight:'yellow',...base}));
    else out.push(new TextRun({text:t.slice(1,-1),italics:true,...base}));
    i=m.index+t.length; }
  if(i<text.length) out.push(new TextRun({text:text.slice(i),...base}));
  return out;
}
const body=[]; let k=0; let numG=-1, lastWasNum=false;
const border={style:BorderStyle.SINGLE,size:4,color:'9FB8B6'};
while(k<md.length){
  let l=md[k];
  if(l.startsWith('```')){ const code=[]; k++; while(k<md.length && !md[k].startsWith('```')) code.push(md[k++]); k++;
    code.forEach((c,ci)=>body.push(new Paragraph({children:[new TextRun({text:c||' ',font:MONO,size:17})],shading:{type:ShadingType.CLEAR,fill:'F3F6F6',color:'auto'},spacing:{before:ci?0:80,after:ci==code.length-1?160:0,line:240},indent:{left:113}, keepLines:true, keepNext: ci<code.length-1 && code.length<25}))); continue; }
  if(l.trim()==='[[PB]]'){ body.push(new Paragraph({children:[new PageBreak()]})); k++; continue; }
  let m;
  if((m=l.match(/^(#{1,3}) (.*)/))){ const lv=[HeadingLevel.HEADING_1,HeadingLevel.HEADING_2,HeadingLevel.HEADING_3][m[1].length-1];
    body.push(new Paragraph({heading:lv, children:[new TextRun(m[2])], pageBreakBefore: m[1].length===1 && body.some(x=>x._h1)})); if(m[1].length===1) body[body.length-1]._h1=true; k++; continue; }
  if((m=l.match(/^!\[(.*?)\]\((.*?)\)(?:\{w=([\d.]+)\})?/))){ const f=m[2]; const [pw,ph]=pngSize(f); const wcm=parseFloat(m[3]||'16'); const wpx=wcm/2.54*96; const hpx=wpx*ph/pw;
    body.push(new Paragraph({alignment:AlignmentType.CENTER,keepNext:true,spacing:{before:120,after:60},children:[new ImageRun({type:'png',data:fs.readFileSync(f),transformation:{width:Math.round(wpx),height:Math.round(hpx)}})]}));
    if(m[1]) body.push(new Paragraph({alignment:AlignmentType.CENTER,spacing:{after:200},children:runs(m[1],{italics:true,size:19,color:'44545F'})}));
    k++; continue; }
  if(l.startsWith('|')){ const rows=[]; while(k<md.length && md[k].startsWith('|')){ const cells=md[k].trim().replace(/^\||\|$/g,'').split('|').map(s=>s.trim()); if(!cells.every(c=>/^:?-+:?$/.test(c))) rows.push(cells); k++; }
    const n=rows[0].length; const L=t=>(t||'').replace(/[`*]/g,'').length; let ws=rows[0].map((_,ci)=>Math.max(...rows.map(r=>L(r[ci])))); ws=ws.map((x,ci)=>{const avg=rows.slice(1).reduce((a,r)=>a+Math.min(L(r[ci]),45),0)/Math.max(rows.length-1,1); return Math.max(Math.min(Math.max(x,avg),45),Math.min(L(rows[0][ci])+2,12),Math.min(...rows.map(r=>Math.max(...(r[ci]||'').split(/\s+/).map(w=>L(w))))),7);}); const tot=ws.reduce((a,b)=>a+b,0); let cw=ws.map(x=>Math.round(W*x/tot)); cw[n-1]+=W-cw.reduce((a,b)=>a+b,0);
    body.push(new Table({width:{size:W,type:WidthType.DXA},columnWidths:cw,rows:rows.map((r,ri)=>new TableRow({tableHeader:ri===0,cantSplit:true,children:r.map((c,ci)=>new TableCell({width:{size:cw[ci],type:WidthType.DXA},borders:{top:border,bottom:border,left:border,right:border},shading:ri===0?{type:ShadingType.CLEAR,fill:'0A7C78',color:'auto'}:(ri%2===0?{type:ShadingType.CLEAR,fill:'F3F6F6',color:'auto'}:undefined),margins:{top:50,bottom:50,left:90,right:90},children:[new Paragraph({spacing:{before:0,after:0},children:runs(c,ri===0?{bold:true,color:'FFFFFF',size:19}:{size:19})})]}))}))}));
    body.push(new Paragraph({spacing:{after:120},children:[]})); continue; }
  if((m=l.match(/^(\s*)- (.*)/))){ body.push(new Paragraph({numbering:{reference:'vi',level:m[1].length>=2?1:0},spacing:{after:60},children:runs(m[2])})); k++; continue; }
  if((m=l.match(/^(\d+)\. (.*)/))){ if(!lastWasNum) numG++; lastWasNum=true; body.push(new Paragraph({numbering:{reference:'num'+numG,level:0},spacing:{after:60},children:runs(m[2])})); k++; continue; }
  if(l.trim()!=='') lastWasNum=false;
  if(l.startsWith('> ')){ body.push(new Paragraph({shading:{type:ShadingType.CLEAR,fill:'FBF0D9',color:'auto'},border:{left:{style:BorderStyle.SINGLE,size:18,color:'8A5A00',space:6}},indent:{left:170},spacing:{before:80,after:160},children:runs(l.slice(2))})); k++; continue; }
  if(l.trim()===''){ k++; continue; }
  body.push(new Paragraph({spacing:{after:140,line:300},alignment:AlignmentType.JUSTIFIED,children:runs(l)})); k++;
}
// Portada (formato del PI) e índice
const logo=fs.readFileSync('/tmp/claude-0/diag/logo.png'); const [lw,lh]=pngSize('/tmp/claude-0/diag/logo.png');
const cover=[
 new Paragraph({spacing:{before:1800,after:200},alignment:AlignmentType.CENTER,children:[new TextRun({text:'Proyecto Integrado',size:36,color:'44545F'})]}),
 new Paragraph({alignment:AlignmentType.CENTER,spacing:{after:200},children:[new TextRun({text:docTitle,size:48,bold:true,color:'15202B'})]}),
 new Paragraph({alignment:AlignmentType.CENTER,spacing:{after:600},children:[new TextRun({text:'Afín: app multiplataforma de orientación del voto para el Congreso',size:26,italics:true})]}),
 new Paragraph({alignment:AlignmentType.CENTER,spacing:{after:1800},children:[new ImageRun({type:'png',data:logo,transformation:{width:300,height:Math.round(300*lh/lw)}})]}),
 new Paragraph({alignment:AlignmentType.RIGHT,spacing:{after:80},children:[new TextRun({text:'Autor: Antonio Blanca Duarte',size:26})]}),
 new Paragraph({alignment:AlignmentType.RIGHT,spacing:{after:80},children:[new TextRun({text:'Grupo: 2º DAM',size:26})]}),
 new Paragraph({alignment:AlignmentType.RIGHT,spacing:{after:80},children:[new TextRun({text:'Ciclo: Desarrollo de Aplicaciones Multiplataforma (DAM)',size:26})]}),
 new Paragraph({alignment:AlignmentType.RIGHT,spacing:{after:80},children:[new TextRun({text:'Curso escolar: 2026/2027',size:26})]}),
 new Paragraph({alignment:AlignmentType.RIGHT,children:[new TextRun({text:'I. E. S. Portada Alta · Diciembre de 2026',size:26})]}),
 new Paragraph({children:[new PageBreak()]}),
 new Paragraph({heading:undefined,spacing:{after:240},children:[new TextRun({text:'ÍNDICE',bold:true,size:32,font:FONT,color:'0A7C78'})]}),
 new TableOfContents('Índice',{hyperlink:true,headingStyleRange:'1-2'}),
];
const hdr=new Header({children:[new Paragraph({tabStops:[{type:TabStopType.RIGHT,position:W}],border:{bottom:{style:BorderStyle.SINGLE,size:4,color:'9FB8B6',space:4}},children:[new TextRun({text:docTitle+' · Afín',size:17,color:'44545F'}),new TextRun({text:'\tI. E. S. Portada Alta',size:17,color:'44545F'})]})]});
const ftr=new Footer({children:[new Paragraph({alignment:AlignmentType.CENTER,children:[new TextRun({children:[PageNumber.CURRENT],size:18})]})]});
const H=(sz,bf,af,col)=>({run:{font:FONT,size:sz,bold:true,color:col},paragraph:{spacing:{before:bf,after:af},keepNext:true}});
const doc=new Document({creator:'Antonio Blanca Duarte',title:docTitle+' · Afín',
 styles:{default:{document:{run:{font:FONT,size:22}}},paragraphStyles:[
  {id:'Heading1',name:'Heading 1',basedOn:'Normal',next:'Normal',quickFormat:true,...H(34,0,240,'0A7C78'),paragraph:{spacing:{before:0,after:240},keepNext:true,outlineLevel:0}},
  {id:'Heading2',name:'Heading 2',basedOn:'Normal',next:'Normal',quickFormat:true,...H(27,280,140,'15202B'),paragraph:{spacing:{before:280,after:140},keepNext:true,outlineLevel:1}},
  {id:'Heading3',name:'Heading 3',basedOn:'Normal',next:'Normal',quickFormat:true,...H(23,200,100,'0A7C78'),paragraph:{spacing:{before:200,after:100},keepNext:true,outlineLevel:2}},
 {id:'TOC1',name:'toc 1',basedOn:'Normal',next:'Normal',run:{size:20,bold:true},paragraph:{spacing:{before:60,after:0}}},
  {id:'TOC2',name:'toc 2',basedOn:'Normal',next:'Normal',run:{size:19},paragraph:{spacing:{before:0,after:0},indent:{left:300}}},
 ]},
 numbering:{config:[{reference:'vi',levels:[{level:0,format:LevelFormat.BULLET,text:'•',alignment:AlignmentType.LEFT,style:{paragraph:{indent:{left:540,hanging:270}}}},{level:1,format:LevelFormat.BULLET,text:'–',alignment:AlignmentType.LEFT,style:{paragraph:{indent:{left:1000,hanging:270}}}}]},
  ...Array.from({length:numG+1},(_,i)=>({reference:'num'+i,levels:[{level:0,format:LevelFormat.DECIMAL,text:'%1.',alignment:AlignmentType.LEFT,style:{paragraph:{indent:{left:540,hanging:300}}}}]}))]},
 features:{updateFields:true},
 sections:[
  {properties:{page:{margin:{top:1134,bottom:1134,left:1134,right:1134}},titlePage:true},headers:{default:hdr,first:new Header({children:[new Paragraph({alignment:AlignmentType.RIGHT,children:[new TextRun({text:'I. E. S. Portada Alta',size:18,color:'44545F'})]})]})},footers:{default:ftr,first:new Footer({children:[]})},children:cover},{properties:{type:d.SectionType.NEXT_PAGE,page:{margin:{top:1134,bottom:1134,left:1134,right:1134}}},headers:{default:hdr},footers:{default:ftr},children:body}]});
Packer.toBuffer(doc).then(b=>{fs.writeFileSync(outPath,b);console.log('ok',outPath);});
