//
//  ServiceIconView.swift
//  SubCalDemo
//
//  Crisp vector brand marks matching the subscription calendar icons (Notion, Google One,
//  Spotify, Figma, Dropbox, Netflix) with zero external bitmap dependencies.
//

import SwiftUI

struct ServiceIconView: View {
    let service: SubscriptionService
    let size: CGFloat
    var isPaidMuted: Bool = false

    private var cornerRadius: CGFloat {
        size * 0.24
    }

    var body: some View {
        ZStack {
            switch service {
            case .notion:
                notionIcon
            case .googleOne:
                googleOneIcon
            case .spotify:
                spotifyIcon
            case .figma:
                figmaIcon
            case .dropbox:
                dropboxIcon
            case .netflix:
                netflixIcon
            }
        }
        .frame(width: size, height: size)
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
        .opacity(isPaidMuted ? 0.58 : 1.0)
        .saturation(isPaidMuted ? 0.72 : 1.0)
    }

    // MARK: - Notion

    private var notionIcon: some View {
        ZStack {
            Color.white
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Color.black.opacity(0.08), lineWidth: 0.75)

            Canvas { ctx, sz in
                let w = sz.width
                let h = sz.height
                // Minimalist Notion cube + serif N
                var cube = Path()
                cube.move(to: CGPoint(x: w * 0.20, y: h * 0.23))
                cube.addLine(to: CGPoint(x: w * 0.72, y: h * 0.19))
                cube.addLine(to: CGPoint(x: w * 0.82, y: h * 0.26))
                cube.addLine(to: CGPoint(x: w * 0.82, y: h * 0.78))
                cube.addLine(to: CGPoint(x: w * 0.30, y: h * 0.82))
                cube.addLine(to: CGPoint(x: w * 0.20, y: h * 0.73))
                cube.closeSubpath()
                ctx.fill(cube, with: .color(.white))
                ctx.stroke(cube, with: .color(Color(white: 0.12)), style: StrokeStyle(lineWidth: w * 0.065, lineJoin: .round))

                // Letter N
                var nPath = Path()
                nPath.move(to: CGPoint(x: w * 0.39, y: h * 0.67))
                nPath.addLine(to: CGPoint(x: w * 0.39, y: h * 0.37))
                nPath.addLine(to: CGPoint(x: w * 0.65, y: h * 0.67))
                nPath.addLine(to: CGPoint(x: w * 0.65, y: h * 0.35))
                ctx.stroke(nPath, with: .color(Color(white: 0.10)), style: StrokeStyle(lineWidth: w * 0.085, lineCap: .round, lineJoin: .round))
            }
        }
    }

    // MARK: - Google One

    private var googleOneIcon: some View {
        ZStack {
            Color.white
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Color.black.opacity(0.06), lineWidth: 0.75)

            Canvas { ctx, sz in
                let w = sz.width
                let h = sz.height
                let strokeW = w * 0.16

                // Top slanted red-to-yellow bar
                var topBar = Path()
                topBar.move(to: CGPoint(x: w * 0.33, y: h * 0.39))
                topBar.addLine(to: CGPoint(x: w * 0.55, y: h * 0.23))
                ctx.stroke(topBar, with: .color(Color(red: 0.92, green: 0.26, blue: 0.21)), style: StrokeStyle(lineWidth: strokeW, lineCap: .round))

                // Yellow upper stem accent
                var midAccent = Path()
                midAccent.move(to: CGPoint(x: w * 0.55, y: h * 0.23))
                midAccent.addLine(to: CGPoint(x: w * 0.55, y: h * 0.44))
                ctx.stroke(midAccent, with: .color(Color(red: 0.98, green: 0.74, blue: 0.02)), style: StrokeStyle(lineWidth: strokeW, lineCap: .round))

                // Green mid stem
                var greenStem = Path()
                greenStem.move(to: CGPoint(x: w * 0.55, y: h * 0.43))
                greenStem.addLine(to: CGPoint(x: w * 0.55, y: h * 0.62))
                ctx.stroke(greenStem, with: .color(Color(red: 0.20, green: 0.66, blue: 0.33)), style: StrokeStyle(lineWidth: strokeW, lineCap: .round))

                // Blue lower stem
                var blueStem = Path()
                blueStem.move(to: CGPoint(x: w * 0.55, y: h * 0.60))
                blueStem.addLine(to: CGPoint(x: w * 0.55, y: h * 0.78))
                ctx.stroke(blueStem, with: .color(Color(red: 0.26, green: 0.52, blue: 0.96)), style: StrokeStyle(lineWidth: strokeW, lineCap: .round))
            }
        }
    }

    // MARK: - Spotify

    private var spotifyIcon: some View {
        ZStack {
            Color(red: 0.08, green: 0.09, blue: 0.09)
            Circle()
                .fill(Color(red: 0.11, green: 0.84, blue: 0.38))
                .padding(size * 0.12)

            Canvas { ctx, sz in
                let w = sz.width
                let h = sz.height
                let arcs: [(y: CGFloat, span: CGFloat, lift: CGFloat, lw: CGFloat)] = [
                    (0.41, 0.23, 0.05, 0.072),
                    (0.53, 0.19, 0.04, 0.062),
                    (0.64, 0.15, 0.032, 0.054)
                ]
                for arc in arcs {
                    var p = Path()
                    p.move(to: CGPoint(x: w * (0.5 - arc.span), y: h * arc.y))
                    p.addQuadCurve(
                        to: CGPoint(x: w * (0.5 + arc.span), y: h * (arc.y + 0.025)),
                        control: CGPoint(x: w * 0.51, y: h * (arc.y - arc.lift))
                    )
                    ctx.stroke(p, with: .color(Color(red: 0.06, green: 0.07, blue: 0.07)), style: StrokeStyle(lineWidth: w * arc.lw, lineCap: .round))
                }
            }
        }
    }

    // MARK: - Figma

    private var figmaIcon: some View {
        ZStack {
            Color(red: 0.11, green: 0.11, blue: 0.13)
            Canvas { ctx, sz in
                let u = sz.width * 0.205
                let cx = sz.width * 0.5
                let cy = sz.height * 0.5
                let leftX = cx - u
                let topY = cy - u * 1.5

                func pill(x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat, r: CGFloat, color: Color) {
                    let rect = CGRect(x: x, y: y, width: w, height: h)
                    ctx.fill(Path(roundedRect: rect, cornerRadius: r), with: .color(color))
                }

                // Top-left red
                pill(x: leftX, y: topY, w: u, h: u, r: u * 0.5, color: Color(red: 0.95, green: 0.31, blue: 0.12))
                // Top-right coral
                pill(x: cx, y: topY, w: u, h: u, r: u * 0.5, color: Color(red: 1.0, green: 0.45, blue: 0.38))
                // Mid-left purple
                pill(x: leftX, y: topY + u, w: u, h: u, r: u * 0.5, color: Color(red: 0.64, green: 0.35, blue: 1.0))
                // Mid-right cyan circle
                pill(x: cx, y: topY + u, w: u, h: u, r: u * 0.5, color: Color(red: 0.10, green: 0.74, blue: 1.0))
                // Bottom-left green
                pill(x: leftX, y: topY + u * 2, w: u, h: u, r: u * 0.5, color: Color(red: 0.04, green: 0.81, blue: 0.51))
            }
        }
    }

    // MARK: - Dropbox

    private var dropboxIcon: some View {
        ZStack {
            Color(red: 0.0, green: 0.38, blue: 1.0)
            Canvas { ctx, sz in
                let w = sz.width
                let h = sz.height

                func diamond(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat) {
                    var p = Path()
                    p.move(to: CGPoint(x: cx, y: cy - ry))
                    p.addLine(to: CGPoint(x: cx + rx, y: cy))
                    p.addLine(to: CGPoint(x: cx, y: cy + ry))
                    p.addLine(to: CGPoint(x: cx - rx, y: cy))
                    p.closeSubpath()
                    ctx.fill(p, with: .color(.white))
                }

                let rx = w * 0.175
                let ry = h * 0.115
                diamond(cx: w * 0.33, cy: h * 0.34, rx: rx, ry: ry)
                diamond(cx: w * 0.67, cy: h * 0.34, rx: rx, ry: ry)
                diamond(cx: w * 0.33, cy: h * 0.56, rx: rx, ry: ry)
                diamond(cx: w * 0.67, cy: h * 0.56, rx: rx, ry: ry)
                diamond(cx: w * 0.50, cy: h * 0.70, rx: rx, ry: ry)
            }
        }
    }

    // MARK: - Netflix

    private var netflixIcon: some View {
        ZStack {
            Color(red: 0.07, green: 0.07, blue: 0.08)
            Canvas { ctx, sz in
                let w = sz.width
                let h = sz.height
                let barW = w * 0.17

                // Left vertical leg (darker red)
                ctx.fill(
                    Path(CGRect(x: w * 0.25, y: h * 0.19, width: barW, height: h * 0.62)),
                    with: .color(Color(red: 0.70, green: 0.03, blue: 0.06))
                )
                // Right vertical leg (darker red)
                ctx.fill(
                    Path(CGRect(x: w * 0.58, y: h * 0.19, width: barW, height: h * 0.62)),
                    with: .color(Color(red: 0.70, green: 0.03, blue: 0.06))
                )
                // Diagonal bright Netflix red ribbon
                var diag = Path()
                diag.move(to: CGPoint(x: w * 0.25, y: h * 0.19))
                diag.addLine(to: CGPoint(x: w * 0.25 + barW, y: h * 0.19))
                diag.addLine(to: CGPoint(x: w * 0.58 + barW, y: h * 0.81))
                diag.addLine(to: CGPoint(x: w * 0.58, y: h * 0.81))
                diag.closeSubpath()
                ctx.fill(diag, with: .color(Color(red: 0.90, green: 0.04, blue: 0.08)))
            }
        }
    }
}
