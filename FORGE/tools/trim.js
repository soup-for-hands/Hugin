// Procedural portrait trim and vertical opacity mask. Run from FORGE.
function texture(name,w,h,pixel){
 const b=Buffer.alloc(18+w*h*4);b[2]=2;b.writeUInt16LE(w,12);b.writeUInt16LE(h,14);b[16]=32;b[17]=8
 for(let y=0;y<h;y++)for(let x=0;x<w;x++){
  const [r,g,blue,a]=pixel((x+.5)/w,(y+.5)/h)
  b.set([blue,g,r,a],18+4*(y*w+x))
 }
 require('fs').writeFileSync('Art/'+name+'.tga',b)
}
texture('Horizon',32,256,(x,y)=>{
 const t=Math.min(1,y/.36)
 return [255,255,255,Math.round(255*t*t*(3-2*t))]
})
texture('PortraitTrim',256,256,(x,y)=>{
 const d=Math.hypot(x-.5,y-.5)*88
 const l=.65+.35*y-.16*x
 if(d<37.8 || d>43.7)return [0,0,0,0]
 if(d<39.4)return [27,17,9,Math.min(255,(d-37.8)*200)]
 if(d<40)return [228*l,175*l,92*l,255]
 if(d<41.6)return [167*l,114*l,57*l,255]
 if(d<42.3)return [255*l,210*l,137*l,255]
 return [25,14,6,Math.min(255,(43.7-d)*250)]
})
