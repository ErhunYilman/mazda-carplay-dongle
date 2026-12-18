import AppKit
import ImageIO
// fit.swift SRC OUTDIR : scales SRC to each splash size, writes raw 8-bit RGBX files WxH.rgbx
// Any image macOS can read works. The whole design stays visible; a different shape gets black edges.
let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:CommandLine.arguments[1]) as CFURL,nil)!
let img=CGImageSourceCreateImageAtIndex(s,0,nil)!
// W,H = file size; view = width on screen (the car stretches the 1024 file to 1280)
func go(_ W:Int,_ H:Int,_ view:CGFloat,_ n:String){
  let c=CGContext(data:nil,width:W,height:H,bitsPerComponent:8,bytesPerRow:W*4,space:CGColorSpace(name:CGColorSpace.sRGB)!,bitmapInfo:CGImageAlphaInfo.noneSkipLast.rawValue)!
  c.setFillColor(red:0,green:0,blue:0,alpha:1);c.fill(CGRect(x:0,y:0,width:W,height:H));c.interpolationQuality = .high
  let k=min(view/CGFloat(img.width),CGFloat(H)/CGFloat(img.height)),w=CGFloat(img.width)*k,h=(CGFloat(img.height)*k).rounded(),q=CGFloat(W)/view
  c.draw(img,in:CGRect(x:(view-w)/2*q,y:((CGFloat(H)-h)/2).rounded(),width:w*q,height:h))
  try! Data(bytes:c.data!,count:W*H*4).write(to:URL(fileURLWithPath:CommandLine.arguments[2]+"/"+n+".rgbx"))
}
go(1024,480,1280,"1024x480"); go(1280,480,1280,"preview-1280x480"); go(800,480,800,"800x480"); go(768,884,768,"768x884")
