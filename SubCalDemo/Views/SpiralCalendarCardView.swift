//
//  SpiralCalendarCardView.swift
//  SubCalDemo
//
//  Spiral-bound desk calendar card with 12 metallic rings, directional touch-peel
//  3D paper-curl animation (corners lift at the touch point and fold along the drag vector),
//  and crisp subscription icon grid.
//

import SwiftUI

// MARK: - Spiral Binding Rings Overlay

struct SpiralBindingRingsView: View {
    let ringCount: Int = 12

    var body: some View {
        HStack(spacing: 0) {
            ForEach(0..<ringCount, id: \.self) { index in
                SpiralRingUnit()
                if index < ringCount - 1 {
                    Spacer(minLength: 0)
                }
            }
        }
        .padding(.horizontal, 22)
        .allowsHitTesting(false)
    }
}

private struct SpiralRingUnit: View {
    var body: some View {
        ZStack(alignment: .top) {
            // Punched paper hole underneath the ring
            Circle()
                .fill(
                    RadialGradient(
                        colors: [
                            Color.black.opacity(0.28),
                            Color.black.opacity(0.10),
                            Color(white: 0.90)
                        ],
                        center: .center,
                        startRadius: 0.5,
                        endRadius: 5.5
                    )
                )
                .frame(width: 9, height: 9)
                .offset(y: 12)

            // Subtle cast shadow of the metallic wire on the white card
            Capsule()
                .fill(Color.black.opacity(0.14))
                .frame(width: 6.5, height: 15)
                .blur(radius: 1.5)
                .offset(x: 1.2, y: 2.5)

            // 3D metallic ring wire
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color(white: 0.94),
                            Color(white: 0.62),
                            Color(white: 0.96),
                            Color(white: 0.52),
                            Color(white: 0.78)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    Capsule()
                        .stroke(Color.black.opacity(0.16), lineWidth: 0.5)
                )
                .frame(width: 5.2, height: 18)
        }
        .frame(width: 12, height: 24)
    }
}

// MARK: - Single Calendar Sheet

struct CalendarSheetView: View {
    let page: SubscriptionMonthPage
    let canGoPrevious: Bool
    let canGoNext: Bool
    let onPrevious: () -> Void
    let onNext: () -> Void

    private static let weekdays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)

    var body: some View {
        VStack(spacing: 0) {
            // Month + Year header & chevron controls
            HStack(alignment: .center, spacing: 6) {
                HStack(spacing: 6) {
                    Text(page.monthName)
                        .font(.system(size: 19, weight: .bold))
                        .foregroundStyle(Color(white: 0.08))
                    Text(String(page.year))
                        .font(.system(size: 19, weight: .medium))
                        .foregroundStyle(Color(white: 0.62))
                }

                Spacer()

                HStack(spacing: 4) {
                    Button(action: onPrevious) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(canGoPrevious ? Color(white: 0.42) : Color(white: 0.80))
                            .frame(width: 34, height: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!canGoPrevious)
                    .accessibilityLabel("Previous month")

                    Button(action: onNext) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(canGoNext ? Color(white: 0.42) : Color(white: 0.80))
                            .frame(width: 34, height: 34)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .disabled(!canGoNext)
                    .accessibilityLabel("Next month")
                }
            }
            .padding(.top, 26)
            .padding(.horizontal, 18)

            // Weekday labels
            LazyVGrid(columns: columns, spacing: 0) {
                ForEach(Self.weekdays, id: \.self) { label in
                    Text(label)
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(Color(white: 0.68))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                }
            }
            .padding(.horizontal, 12)

            // Day grid
            LazyVGrid(columns: columns, spacing: 7) {
                ForEach(page.cells) { cell in
                    CalendarDayCellView(cell: cell)
                }
            }
            .padding(.horizontal, 12)
            .padding(.bottom, 18)
        }
        .frame(maxWidth: .infinity, alignment: .top)
        .background(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(Color.white)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .stroke(Color.black.opacity(0.035), lineWidth: 0.8)
        )
    }
}

private struct CalendarDayCellView: View {
    let cell: CalendarDayCell

    var body: some View {
        ZStack {
            if let charge = cell.charge {
                ZStack(alignment: .bottomTrailing) {
                    ServiceIconView(
                        service: charge.service,
                        size: 30,
                        isPaidMuted: charge.isPaid
                    )
                    .shadow(color: Color.black.opacity(charge.isPaid ? 0.04 : 0.08), radius: 2, y: 1)

                    // Tiny day number badge at bottom-right matching the reference design
                    Text("\(cell.day)")
                        .font(.system(size: 8.5, weight: .bold))
                        .monospacedDigit()
                        .foregroundStyle(charge.isPaid ? Color(white: 0.48) : Color(white: 0.16))
                        .padding(.horizontal, 3)
                        .padding(.vertical, 0.8)
                        .background(
                            Capsule()
                                .fill(Color.white.opacity(0.95))
                                .shadow(color: Color.black.opacity(0.08), radius: 1, y: 0.5)
                        )
                        .offset(x: 4, y: 3)
                }
            } else if cell.isToday {
                ZStack {
                    Circle()
                        .fill(Color(white: 0.09))
                        .frame(width: 30, height: 30)
                    Text("\(cell.day)")
                        .font(.system(size: 13.5, weight: .semibold))
                        .monospacedDigit()
                        .foregroundStyle(Color.white)
                }
            } else {
                Text("\(cell.day)")
                    .font(.system(size: 13.5, weight: .medium))
                    .monospacedDigit()
                    .foregroundStyle(cell.isInCurrentMonth ? Color(white: 0.14) : Color(white: 0.78))
            }
        }
        .frame(height: 36)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Animatable Directional 3D Paper-Curl View

/// Renders an outgoing calendar sheet peeling away along an arbitrary 2D direction vector
/// (`curlAngle` in radians: 0 = straight up, negative = bottom-right toward top-left,
/// positive = bottom-left toward top-right).
///
/// The peeled paper backside is masked to the exact mirrored rounded-card silhouette across
/// the moving crease line, so touching a corner lifts a realistic curved paper corner with
/// cylindrical shading and live cast shadows onto the month underneath.
struct PaperCurlSheetView<SheetContent: View>: View, @preconcurrency Animatable {
    var progress: CGFloat
    var curlAngle: CGFloat
    let cornerRadius: CGFloat
    @ViewBuilder let sheetContent: () -> SheetContent

    var animatableData: AnimatablePair<CGFloat, CGFloat> {
        get { AnimatablePair(progress, curlAngle) }
        set {
            progress = newValue.first
            curlAngle = newValue.second
        }
    }

    var body: some View {
        let p = min(max(progress, 0), 1)
        let angle = curlAngle

        ZStack(alignment: .top) {
            // Layer A: Outgoing sheet cleanly clipped along the angled moving crease line
            sheetContent()
                .mask {
                    GeometryReader { geo in
                        let w = geo.size.width
                        let h = geo.size.height
                        let diag = hypot(w, h) + 80
                        let halfSpan = (w * 0.5) * abs(sin(angle)) + (h * 0.5) * abs(cos(angle))
                        let peelOffset = halfSpan * (1.0 - p * 2.18)
                        let visibleH = p <= 0.002 ? diag : max(0, diag * 0.5 + peelOffset)

                        ZStack(alignment: .top) {
                            Color.clear
                            Rectangle()
                                .frame(width: diag, height: visibleH)
                        }
                        .frame(width: diag, height: diag, alignment: .top)
                        .rotationEffect(.radians(angle), anchor: .center)
                        .position(x: w * 0.5, y: h * 0.5)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))

            // Layer B: Soft cast shadow projected onto the revealed month sheet behind the crease
            if p > 0.002 && p < 0.998 {
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let diag = hypot(w, h) + 80
                    let halfSpan = (w * 0.5) * abs(sin(angle)) + (h * 0.5) * abs(cos(angle))
                    let peelOffset = halfSpan * (1.0 - p * 2.18)

                    let liftEnv = smoothstep(0.0, 0.12, p)
                    let endEnv = 1.0 - smoothstep(0.84, 1.0, p)
                    let visibility = liftEnv * endEnv
                    let shadowDepth = max(24, min(h * 0.24, 28 + p * 64))

                    ZStack(alignment: .top) {
                        Color.clear
                        LinearGradient(
                            stops: [
                                .init(color: Color.black.opacity(0.24 * visibility), location: 0.0),
                                .init(color: Color.black.opacity(0.10 * visibility), location: 0.36),
                                .init(color: Color.clear, location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(width: diag, height: shadowDepth)
                        .offset(y: diag * 0.5 + peelOffset - 1)
                    }
                    .frame(width: diag, height: diag, alignment: .top)
                    .rotationEffect(.radians(angle), anchor: .center)
                    .position(x: w * 0.5, y: h * 0.5)
                }
                .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
                .allowsHitTesting(false)
            }

            // Layer C: Mirrored 3D curled paper backside (lifts organically at the touched corner/edge)
            if p > 0.002 && p < 0.998 {
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let diag = hypot(w, h) + 80
                    let halfSpan = (w * 0.5) * abs(sin(angle)) + (h * 0.5) * abs(cos(angle))
                    let peelOffset = halfSpan * (1.0 - p * 2.18)

                    let liftEnv = smoothstep(0.0, 0.12, p)
                    let endEnv = 1.0 - smoothstep(0.86, 1.0, p)
                    let visibility = liftEnv * endEnv
                    // Depth of the cylindrical shading band along the fold
                    let shadeBand = max(36, min(h * 0.34, 34 + p * h * 0.42))

                    // Cylindrical white paper backside gradient perpendicular to the crease line
                    ZStack(alignment: .bottom) {
                        Color(red: 0.976, green: 0.978, blue: 0.985)

                        LinearGradient(
                            stops: [
                                .init(color: Color(red: 0.976, green: 0.978, blue: 0.985), location: 0.0),
                                .init(color: Color(red: 0.996, green: 0.997, blue: 1.0), location: 0.24),
                                .init(color: Color(red: 0.962, green: 0.965, blue: 0.973), location: 0.58),
                                .init(color: Color(red: 0.895, green: 0.902, blue: 0.916), location: 0.84),
                                .init(color: Color(red: 0.822, green: 0.830, blue: 0.848), location: 0.95),
                                .init(color: Color(red: 0.925, green: 0.930, blue: 0.940), location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: shadeBand)
                        .overlay(
                            // Specular crest along the curved cylinder ridge
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.0),
                                    Color.white.opacity(0.62),
                                    Color.white.opacity(0.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                            .frame(height: shadeBand * 0.32)
                            .offset(y: -shadeBand * 0.14)
                        )
                    }
                    .frame(width: diag, height: max(1, diag * 0.5 + peelOffset), alignment: .bottom)
                    .frame(width: diag, height: diag, alignment: .top)
                    .mask {
                        // Exact mirrored silhouette of the peeled portion of the rounded card across y = peelOffset
                        ZStack {
                            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                                .frame(width: w, height: h)
                                .rotationEffect(.radians(-angle), anchor: .center)
                                // Reflect across horizontal line y = peelOffset (slightly foreshortened for curl)
                                .offset(y: -peelOffset)
                                .scaleEffect(x: 1.0, y: -0.92, anchor: .center)
                                .offset(y: peelOffset)
                        }
                        .frame(width: diag, height: diag)
                        .mask {
                            // Keep only the folded-over side (y <= peelOffset)
                            ZStack(alignment: .top) {
                                Color.clear
                                Rectangle()
                                    .frame(width: diag, height: max(0, diag * 0.5 + peelOffset))
                            }
                            .frame(width: diag, height: diag, alignment: .top)
                        }
                    }
                    .shadow(color: Color.black.opacity(0.14 * visibility), radius: 10, x: 0, y: 4)
                    .shadow(color: Color.black.opacity(0.07 * visibility), radius: 4, x: 0, y: -2)
                    .rotationEffect(.radians(angle), anchor: .center)
                    .position(x: w * 0.5, y: h * 0.5)
                }
                .allowsHitTesting(false)
            }
        }
        .opacity(p >= 0.998 ? 0 : 1)
    }

    private func smoothstep(_ edge0: CGFloat, _ edge1: CGFloat, _ x: CGFloat) -> CGFloat {
        let t = min(max((x - edge0) / (edge1 - edge0), 0), 1)
        return t * t * (3 - 2 * t)
    }
}

// MARK: - Interactive Spiral Calendar Deck

struct SpiralCalendarDeckView: View {
    let months: [SubscriptionMonthPage]
    @Binding var currentIndex: Int
    @Binding var curlProgress: CGFloat
    @Binding var curlAngle: CGFloat
    @Binding var curlingTopIndex: Int?
    @Binding var revealedBottomIndex: Int?

    let onRequestStep: (Int) -> Void

    @State private var dragDirection: Int = 0
    @State private var isDragging: Bool = false
    @State private var cardSize: CGSize = CGSize(width: 340, height: 300)
    @State private var initialCornerAngle: CGFloat = 0

    private let cardCornerRadius: CGFloat = 26

    var body: some View {
        ZStack(alignment: .top) {
            // Sheet layers strictly top-aligned so 5-week and 6-week months share the exact
            // same top anchor under the spiral rings (preventing vertical jump on page settle).
            ZStack(alignment: .top) {
                if let bottomIdx = revealedBottomIndex,
                   let topIdx = curlingTopIndex,
                   months.indices.contains(bottomIdx),
                   months.indices.contains(topIdx) {
                    // Underneath sheet (newly revealed next month, or previous month being covered)
                    CalendarSheetView(
                        page: months[bottomIdx],
                        canGoPrevious: bottomIdx > 0,
                        canGoNext: bottomIdx < months.count - 1,
                        onPrevious: { onRequestStep(-1) },
                        onNext: { onRequestStep(1) }
                    )

                    // Top curling sheet with directional 3D corner-lift & cast shadow
                    PaperCurlSheetView(
                        progress: curlProgress,
                        curlAngle: curlAngle,
                        cornerRadius: cardCornerRadius
                    ) {
                        CalendarSheetView(
                            page: months[topIdx],
                            canGoPrevious: topIdx > 0,
                            canGoNext: topIdx < months.count - 1,
                            onPrevious: { onRequestStep(-1) },
                            onNext: { onRequestStep(1) }
                        )
                    }
                } else if months.indices.contains(currentIndex) {
                    CalendarSheetView(
                        page: months[currentIndex],
                        canGoPrevious: currentIndex > 0,
                        canGoNext: currentIndex < months.count - 1,
                        onPrevious: { onRequestStep(-1) },
                        onNext: { onRequestStep(1) }
                    )
                }
            }
            .background(
                // Subtle paper-stack base plate giving realistic physical desk calendar depth
                RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.075), radius: 18, x: 0, y: 10)
                    .shadow(color: Color.black.opacity(0.03), radius: 3, x: 0, y: 1)
            )
            .onGeometryChange(for: CGSize.self) { proxy in
                proxy.size
            } action: { newSize in
                if newSize.width > 0 && newSize.height > 0 {
                    cardSize = newSize
                }
            }
            .padding(.top, 9)
            .contentShape(RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous))
            .gesture(interactiveCurlGesture)

            // 12 metallic spiral rings anchored on top of the calendar sheets
            SpiralBindingRingsView()
                .offset(y: 0)
        }
    }

    /// Computes a natural starting peel angle from the touch point on the card:
    /// - Touching bottom-right lifts the bottom-right corner toward top-left (negative angle).
    /// - Touching bottom-left lifts the bottom-left corner toward top-right (positive angle).
    /// - Touching bottom-center peels nearly straight upward (~0 rad).
    private func cornerAngle(for point: CGPoint, direction: Int) -> CGFloat {
        let w = max(cardSize.width, 1)
        let h = max(cardSize.height, 1)
        let nx = (point.x / w) * 2.0 - 1.0 // -1 (left) ... +1 (right)
        let ny = (point.y / h) * 2.0 - 1.0 // -1 (top) ... +1 (bottom)

        if direction == 1 {
            // Closer to side edges yields a steeper diagonal peel; center stays vertical
            let edgeFactor = max(0.35, 1.0 - max(0, ny) * 0.25)
            return clamp(-nx * 0.72 * edgeFactor, min: -0.95, max: 0.95)
        } else {
            return clamp(nx * 0.55, min: -0.75, max: 0.75)
        }
    }

    private var interactiveCurlGesture: some Gesture {
        DragGesture(minimumDistance: 4, coordinateSpace: .local)
            .onChanged { value in
                let dx = value.translation.width
                let dy = value.translation.height
                let distance = hypot(dx, dy)

                if !isDragging {
                    // Decide whether user is peeling forward (next month) or pulling back (previous month)
                    let wantsNext = (dy < -2) || (abs(dy) <= 10 && dx < -4 && value.startLocation.x > cardSize.width * 0.35)
                    let wantsPrev = (dy > 4) || (abs(dy) <= 10 && dx > 4 && value.startLocation.x < cardSize.width * 0.65)

                    if wantsNext, currentIndex < months.count - 1 {
                        isDragging = true
                        dragDirection = 1
                        initialCornerAngle = cornerAngle(for: value.startLocation, direction: 1)
                        curlingTopIndex = currentIndex
                        revealedBottomIndex = currentIndex + 1
                        curlAngle = initialCornerAngle
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
                        // Immediately lift the touched corner so the page reacts under the finger
                        withAnimation(.interactiveSpring(response: 0.20, dampingFraction: 0.85)) {
                            curlProgress = 0.065
                        }
                    } else if wantsPrev, currentIndex > 0 {
                        isDragging = true
                        dragDirection = -1
                        initialCornerAngle = cornerAngle(for: value.startLocation, direction: -1)
                        curlingTopIndex = currentIndex - 1
                        revealedBottomIndex = currentIndex
                        curlAngle = initialCornerAngle
                        UIImpactFeedbackGenerator(style: .soft).impactOccurred(intensity: 0.6)
                        withAnimation(.interactiveSpring(response: 0.20, dampingFraction: 0.85)) {
                            curlProgress = 0.935
                        }
                    }
                }

                guard isDragging else { return }

                let w = max(cardSize.width, 1)
                let h = max(cardSize.height, 1)

                if dragDirection == 1 {
                    // Blend smoothly from the touch-point corner angle into the live drag vector direction
                    let rawDragAngle = atan2(dx, max(-dy, 18))
                    let blend = clamp((distance - 6) / 48.0, min: 0, max: 1)
                    let targetAngle = clamp(
                        initialCornerAngle * (1.0 - blend) + rawDragAngle * blend,
                        min: -1.12,
                        max: 1.12
                    )
                    curlAngle = targetAngle

                    // Project drag vector onto the active curl direction (sin(a), -cos(a))
                    let dirX = sin(targetAngle)
                    let dirY = -cos(targetAngle)
                    let projected = dx * dirX + dy * dirY
                    let totalSpan = (w * abs(dirX) + h * abs(dirY)) * 0.78
                    let touchLift: CGFloat = 0.055
                    curlProgress = clamp(touchLift + projected / max(totalSpan, 140), min: 0.02, max: 1.0)
                } else if dragDirection == -1 {
                    // Pulling previous month back down along the reverse drag vector
                    let rawDragAngle = atan2(-dx, max(dy, 18))
                    let blend = clamp((distance - 6) / 48.0, min: 0, max: 1)
                    let targetAngle = clamp(
                        initialCornerAngle * (1.0 - blend) + rawDragAngle * blend,
                        min: -0.95,
                        max: 0.95
                    )
                    curlAngle = targetAngle

                    let dirX = -sin(targetAngle)
                    let dirY = cos(targetAngle)
                    let projected = dx * dirX + dy * dirY
                    let totalSpan = (w * abs(dirX) + h * abs(dirY)) * 0.78
                    curlProgress = clamp(0.945 - projected / max(totalSpan, 140), min: 0.0, max: 0.98)
                }
            }
            .onEnded { value in
                guard isDragging else { return }
                let vx = value.predictedEndTranslation.width - value.translation.width
                let vy = value.predictedEndTranslation.height - value.translation.height
                let direction = dragDirection
                let activeAngle = curlAngle
                isDragging = false
                dragDirection = 0

                if direction == 1 {
                    let projectedVel = vx * sin(activeAngle) + vy * (-cos(activeAngle))
                    let shouldComplete = curlProgress > 0.30 || projectedVel > 130
                    if shouldComplete, let nextIdx = revealedBottomIndex {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.timingCurve(0.22, 0.08, 0.18, 1.0, duration: 0.42)) {
                            curlProgress = 1.0
                            // Gently relax extreme horizontal angles slightly as the sheet finishes peeling past the rings
                            curlAngle = activeAngle * 0.85
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                            withAnimation(.snappy(duration: 0.45, extraBounce: 0.0)) {
                                currentIndex = nextIdx
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.44) {
                            withAnimation(.snappy(duration: 0.28, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                            curlProgress = 0
                            curlAngle = 0
                        }
                    } else {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                            curlProgress = 0.0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
                            withAnimation(.snappy(duration: 0.25, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                            curlAngle = 0
                        }
                    }
                } else if direction == -1 {
                    let projectedVel = vx * (-sin(activeAngle)) + vy * cos(activeAngle)
                    let shouldComplete = curlProgress < 0.70 || projectedVel > 130
                    if shouldComplete, let prevIdx = curlingTopIndex {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.timingCurve(0.22, 0.08, 0.18, 1.0, duration: 0.42)) {
                            curlProgress = 0.0
                            curlAngle = activeAngle * 0.85
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.26) {
                            withAnimation(.snappy(duration: 0.45, extraBounce: 0.0)) {
                                currentIndex = prevIdx
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.44) {
                            withAnimation(.snappy(duration: 0.28, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                            curlProgress = 0
                            curlAngle = 0
                        }
                    } else {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.84)) {
                            curlProgress = 1.0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
                            withAnimation(.snappy(duration: 0.25, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                            curlProgress = 0
                            curlAngle = 0
                        }
                    }
                }
            }
    }

    private func clamp(_ value: CGFloat, min minVal: CGFloat, max maxVal: CGFloat) -> CGFloat {
        Swift.min(Swift.max(value, minVal), maxVal)
    }
}
