import SwiftUI

struct Glyph: View {
    let kind: String
    var body: some View {
        Path { p in
            func line(_ x: CGFloat, _ y: CGFloat, _ a: CGFloat, _ b: CGFloat) {
                p.move(to: CGPoint(x: x,y: y))
                p.addLine(to: CGPoint(x: a,y: b))
            }
            switch kind {
            case "plus":
                line(12,3,12,19); line(4,11,20,11)
            case "search":
                p.addEllipse(in: CGRect(x: 3,y: 3,width: 14,height: 14))
                line(15,15,21,21)
            case "filters":
                line(2,6,7,6); line(12,6,20,6)
                line(2,15,11,15); line(16,15,20,15)
                p.addEllipse(in: CGRect(x: 7,y: 3.5,width: 5,height: 5))
                p.addEllipse(in: CGRect(x: 11,y: 12.5,width: 5,height: 5))
            case "building":
                p.addRect(CGRect(x: 4,y: 2,width: 11,height: 18))
                p.addRect(CGRect(x: 15,y: 8,width: 5,height: 12))
                line(8,6,11,6); line(8,10,11,10); line(9.5,16,9.5,20)
                line(2,20,22,20)
            default:
                line(1,4,1,19); line(23,11,23,19); line(1,15,23,15)
                p.addEllipse(in: CGRect(x: 4,y: 7,width: 5,height: 5))
                line(12,12,12,8)
                p.addLine(to: CGPoint(x: 19,y: 8))
                p.addQuadCurve(to: CGPoint(x: 23,y: 12), control: CGPoint(x: 23,y: 8))
                p.closeSubpath()
            }
        }.stroke(style: StrokeStyle(lineWidth: kind == "plus" ? 2.5 : 2, lineCap: .round, lineJoin: .round))
    }
}

struct Skyline: View {
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
            ZStack(alignment: .topLeading) {
                Color.clear.frame(width: 150, height: 108)
                Circle().fill(Color.white.opacity(0.18)).frame(width: 120,height: 120).offset(x: 28,y: 15)
                Circle().fill(Color(red: 1, green: 0.89, blue: 0.59)).frame(width: 22,height: 22).offset(x: 30,y: 20)
                Path { p in
                    for (x,y) in [(9,51),(16,15),(62,11),(122,19),(137,43),(114,35)] {
                        p.addEllipse(in: CGRect(x: x,y: y,width: 2,height: 2))
                    }
                }.fill(Color.white)
                block(4, 6, 2, Color.white.opacity(0.24))
                block(110, 3, 4, Color.white.opacity(0.27))
                block(51, 4, 6, Color(red: 0.26, green: 0.24, blue: 0.72))
                block(19, 3, 3, Color(red: 0.18, green: 0.16, blue: 0.55))
                block(89, 4, 3, Color(red: 0.21, green: 0.19, blue: 0.61))
            }.frame(width: 150, height: 108)
        }.allowsHitTesting(false).accessibilityHidden(true)
    }

    func block(_ x: Int, _ cols: Int, _ rows: Int, _ wall: Color) -> some View {
        let w = CGFloat(cols * 11 + 6)
        let h = CGFloat(rows * 12 + 9)
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(wall).frame(width: w, height: h)
            Rectangle().fill(wall).frame(width: w * 0.48, height: 6).offset(x: 6, y: -6)
            Rectangle().fill(Color.white.opacity(0.28)).frame(width: w, height: 3)
            windows(cols, rows, true).fill(Color(red: 1, green: 0.87, blue: 0.56))
            windows(cols, rows, false).fill(Color.white.opacity(0.34))
        }.frame(width: w, height: h).offset(x: CGFloat(x), y: 108 - h)
    }

    func windows(_ cols: Int, _ rows: Int, _ on: Bool) -> Path {
        Path { p in
            for i in 0..<cols {
                for j in 0..<rows {
                    if ((i * 3 + j * 7 + i * j) % 5 < 2) == on {
                        p.addRect(CGRect(x: 6 + i * 11,y: 8 + j * 12,width: 5,height: 7))
                    }
                }
            }
        }
    }
}
