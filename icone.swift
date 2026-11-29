// Desenha o ícone do app (o mesmo mostrador do botão do canto: fundo preto e os três anéis do Mac) num .iconset.
// O install.sh roda isto e passa o resultado pro iconutil: o ícone nasce do código, sem arquivo binário no repositório.
// Uso: swift icone.swift <pasta.iconset>
import AppKit

let pasta = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "FleetNotch.iconset"
try? FileManager.default.createDirectory(atPath: pasta, withIntermediateDirectories: true)

func cor(_ hex: String) -> NSColor {
    let v = UInt32(hex.dropFirst(), radix: 16) ?? 0
    return NSColor(srgbRed: CGFloat(v >> 16 & 255) / 255, green: CGFloat(v >> 8 & 255) / 255, blue: CGFloat(v & 255) / 255, alpha: 1)
}

func desenhar(_ px: Int) -> Data? {
    guard let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: px, pixelsHigh: px, bitsPerSample: 8, samplesPerPixel: 4,
                                     hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)
    else { return nil }
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
    let s = CGFloat(px), u = s / 1024  // a grade de ícones do macOS: 1024 com o corpo em 824, cantos de 185
    let corpo = NSRect(x: 100 * u, y: 100 * u, width: 824 * u, height: 824 * u)
    let forma = NSBezierPath(roundedRect: corpo, xRadius: 185 * u, yRadius: 185 * u)
    NSGraphicsContext.current?.saveGraphicsState()
    let sombra = NSShadow()
    sombra.shadowColor = NSColor.black.withAlphaComponent(0.35)
    sombra.shadowBlurRadius = 18 * u
    sombra.shadowOffset = NSSize(width: 0, height: -8 * u)
    sombra.set()
    NSGradient(starting: NSColor(white: 0.17, alpha: 1), ending: NSColor(white: 0.04, alpha: 1))?.draw(in: forma, angle: -90)
    NSGraphicsContext.current?.restoreGraphicsState()
    NSColor.white.withAlphaComponent(0.10).setStroke()
    forma.lineWidth = max(1, 3 * u)
    forma.stroke()
    // o mostrador: os três anéis (CPU, GPU, RAM) com trilho apagado e arcos de tamanhos diferentes, começando ao meio-dia
    let c = NSPoint(x: corpo.midX, y: corpo.midY)
    let aneis: [(String, CGFloat)] = [("#64D2FF", 0.72), ("#A69CFF", 0.48), ("#7DDBB8", 0.86)]
    for (i, (hex, valor)) in aneis.enumerated() {
        let r = (300 - CGFloat(i) * 78) * u, linha = 56 * u
        let trilho = NSBezierPath()
        trilho.appendArc(withCenter: c, radius: r, startAngle: 0, endAngle: 360)
        trilho.lineWidth = linha
        cor(hex).withAlphaComponent(0.2).setStroke()
        trilho.stroke()
        let arco = NSBezierPath()
        arco.appendArc(withCenter: c, radius: r, startAngle: 90, endAngle: 90 - 360 * valor, clockwise: true)
        arco.lineWidth = linha
        arco.lineCapStyle = .round
        cor(hex).setStroke()
        arco.stroke()
    }
    NSGraphicsContext.restoreGraphicsState()
    return rep.representation(using: .png, properties: [:])
}

for base in [16, 32, 128, 256, 512] {
    for escala in [1, 2] {
        let nome = escala == 1 ? "icon_\(base)x\(base).png" : "icon_\(base)x\(base)@2x.png"
        try? desenhar(base * escala)?.write(to: URL(fileURLWithPath: pasta + "/" + nome))
    }
}
