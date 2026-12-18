import AppKit
import ImageIO
// fit.swift src outdir : writes raw 8-bit gray files  WxH.gray
let s=CGImageSourceCreateWithURL(URL(fileURLWithPath:CommandLine.arguments[1]) as CFURL,nil)!
let img=CGImageSourceCreateImageAtIndex(s,0,nil)!
func go(_ W:Int,_ H:Int,_ crop:CGRect?,_ dst:CGRect,_ n:String){
  let i=crop==nil ? img : img.cropping(to:crop!)!
  let c=CGContext(data:nil,width:W,height:H,bitsPerComponent:8,bytesPerRow:W,space:CGColorSpace(name:CGColorSpace.genericGrayGamma2_2)!,bitmapInfo:CGImageAlphaInfo.none.rawValue)!
  c.setFillColor(gray:0,alpha:1);c.fill(CGRect(x:0,y:0,width:W,height:H));c.interpolationQuality = .high;c.draw(i,in:dst)
  try! Data(bytes:c.data!,count:W*H).write(to:URL(fileURLWithPath:CommandLine.arguments[2]+"/"+n+".gray"))
}
print(img.width,img.height)
go(1024,480,nil,CGRect(x:0,y:0,width:1024,height:480),"1024x480")
go(1280,480,nil,CGRect(x:0,y:0,width:1280,height:480),"preview-1280x480")
let cr=CGRect(x:304,y:0,width:1013,height:608)
go(800,480,cr,CGRect(x:0,y:0,width:800,height:480),"800x480")
go(768,884,cr,CGRect(x:0,y:211,width:768,height:461),"768x884")
