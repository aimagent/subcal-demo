//
//  SpiralCalendarCardView.swift
//  SubCalDemo
//
//  Spiral-bound desk calendar card with 12 metallic rings, interactive & animated
//  3D cylindrical paper-curl page turn, and crisp subscription icon grid.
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

// MARK: - Animatable Physical Paper-Curl Overlay

/// Renders the outgoing sheet peeling upward toward the spiral rings with a cylindrical
/// shaded white paper roll and a live cast shadow over the newly revealed sheet below.
struct PaperCurlSheetView<SheetContent: View>: View, @preconcurrency Animatable {
    var progress: CGFloat
    let cornerRadius: CGFloat
    @ViewBuilder let sheetContent: () -> SheetContent

    var animatableData: CGFloat {
        get { progress }
        set { progress = newValue }
    }

    var body: some View {
        let p = min(max(progress, 0), 1)

        ZStack(alignment: .top) {
            // Layer A: Outgoing sheet cleanly clipped right at the moving peel line (revealing next month below)
            sheetContent()
                .mask {
                    GeometryReader { geo in
                        let w = geo.size.width
                        let h = geo.size.height
                        let peelY = h * (1.0 - p * 1.18)
                        let tiltDeg = -1.65 * sin(p * .pi)
                        let visibleHeight = p <= 0.002 ? h + 40 : max(0, peelY)

                        Rectangle()
                            .frame(width: w + 80, height: visibleHeight)
                            .rotationEffect(.degrees(tiltDeg), anchor: .bottom)
                            .frame(width: w, height: h, alignment: .top)
                    }
                }

            // Layer B & C: Cast shadow below the peel line + 3D cylindrical curled paper roll above it
            if p > 0.002 && p < 0.998 {
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height

                    let liftEnvelope = smoothstep(0.0, 0.16, p)
                    let endEnvelope = 1.0 - smoothstep(0.84, 1.0, p)
                    let visibility = liftEnvelope * endEnvelope
                    let rollHeight = max(2, h * 0.27 * liftEnvelope * (1.0 - 0.32 * smoothstep(0.76, 1.0, p)))
                    let peelY = h * (1.0 - p * 1.18)
                    let tiltDeg = -1.65 * sin(p * .pi)
                    let shadowHeight = max(24, rollHeight * 0.78)

                    ZStack(alignment: .top) {
                        // Soft cast shadow projected directly onto the revealed next-month sheet below
                        LinearGradient(
                            stops: [
                                .init(color: Color.black.opacity(0.22 * visibility), location: 0.0),
                                .init(color: Color.black.opacity(0.09 * visibility), location: 0.38),
                                .init(color: Color.clear, location: 1.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(width: w + 40, height: shadowHeight)
                        .rotationEffect(.degrees(tiltDeg), anchor: .top)
                        .offset(y: peelY - 2)

                        // Curled cylindrical paper backside rolling upward
                        RoundedRectangle(cornerRadius: min(14, rollHeight * 0.24), style: .continuous)
                            .fill(
                                LinearGradient(
                                    stops: [
                                        .init(color: Color(red: 0.955, green: 0.958, blue: 0.965), location: 0.0),
                                        .init(color: Color(red: 0.994, green: 0.995, blue: 0.998), location: 0.18),
                                        .init(color: Color(red: 0.972, green: 0.974, blue: 0.980), location: 0.50),
                                        .init(color: Color(red: 0.912, green: 0.918, blue: 0.928), location: 0.80),
                                        .init(color: Color(red: 0.838, green: 0.846, blue: 0.860), location: 0.94),
                                        .init(color: Color(red: 0.930, green: 0.935, blue: 0.944), location: 1.0)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .overlay(
                                LinearGradient(
                                    colors: [
                                        Color.white.opacity(0.0),
                                        Color.white.opacity(0.58),
                                        Color.white.opacity(0.0)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(height: rollHeight * 0.34)
                                .offset(y: -rollHeight * 0.16)
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: min(14, rollHeight * 0.24), style: .continuous)
                                    .stroke(Color.black.opacity(0.05), lineWidth: 0.6)
                            )
                            .frame(width: w + 24, height: rollHeight)
                            .shadow(color: Color.black.opacity(0.09 * visibility), radius: 7, x: 0, y: -3)
                            .shadow(color: Color.black.opacity(0.15 * visibility), radius: 10, x: 0, y: 6)
                            .rotationEffect(.degrees(tiltDeg), anchor: .bottom)
                            .offset(y: peelY - rollHeight)
                    }
                    .frame(width: w, height: h, alignment: .top)
                }
                .allowsHitTesting(false)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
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
    @Binding var curlingTopIndex: Int?
    @Binding var revealedBottomIndex: Int?

    let onRequestStep: (Int) -> Void

    @State private var dragDirection: Int = 0
    @State private var isDragging: Bool = false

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

                    // Top curling sheet with 3D cylindrical paper roll + cast shadow
                    PaperCurlSheetView(
                        progress: curlProgress,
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
            .padding(.top, 9)
            .contentShape(RoundedRectangle(cornerRadius: cardCornerRadius, style: .continuous))
            .gesture(interactiveCurlGesture)

            // 12 metallic spiral rings anchored on top of the calendar sheets
            SpiralBindingRingsView()
                .offset(y: 0)
        }
    }

    private var interactiveCurlGesture: some Gesture {
        DragGesture(minimumDistance: 12, coordinateSpace: .local)
            .onChanged { value in
                let dy = value.translation.height
                if !isDragging {
                    if dy < -8, currentIndex < months.count - 1 {
                        isDragging = true
                        dragDirection = 1
                        curlingTopIndex = currentIndex
                        revealedBottomIndex = currentIndex + 1
                        curlProgress = 0
                    } else if dy > 8, currentIndex > 0 {
                        isDragging = true
                        dragDirection = -1
                        curlingTopIndex = currentIndex - 1
                        revealedBottomIndex = currentIndex
                        curlProgress = 1
                    }
                }

                guard isDragging else { return }
                let span: CGFloat = 280
                if dragDirection == 1 {
                    curlProgress = min(max(-dy / span, 0), 1)
                } else if dragDirection == -1 {
                    curlProgress = min(max(1.0 - (dy / span), 0), 1)
                }
            }
            .onEnded { value in
                guard isDragging else { return }
                let velocityY = value.predictedEndTranslation.height - value.translation.height
                let direction = dragDirection
                isDragging = false
                dragDirection = 0

                if direction == 1 {
                    let shouldComplete = curlProgress > 0.34 || velocityY < -140
                    if shouldComplete, let nextIdx = revealedBottomIndex {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.timingCurve(0.22, 0.08, 0.18, 1.0, duration: 0.42)) {
                            curlProgress = 1.0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.30) {
                            withAnimation(.snappy(duration: 0.45, extraBounce: 0.0)) {
                                currentIndex = nextIdx
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                            withAnimation(.snappy(duration: 0.28, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                            curlProgress = 0
                        }
                    } else {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
                            curlProgress = 0.0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
                            withAnimation(.snappy(duration: 0.25, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                        }
                    }
                } else if direction == -1 {
                    let shouldComplete = curlProgress < 0.66 || velocityY > 140
                    if shouldComplete, let prevIdx = curlingTopIndex {
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                        withAnimation(.timingCurve(0.22, 0.08, 0.18, 1.0, duration: 0.42)) {
                            curlProgress = 0.0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.28) {
                            withAnimation(.snappy(duration: 0.45, extraBounce: 0.0)) {
                                currentIndex = prevIdx
                            }
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.45) {
                            withAnimation(.snappy(duration: 0.28, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                            curlProgress = 0
                        }
                    } else {
                        withAnimation(.spring(response: 0.36, dampingFraction: 0.86)) {
                            curlProgress = 1.0
                        }
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.38) {
                            withAnimation(.snappy(duration: 0.25, extraBounce: 0.0)) {
                                curlingTopIndex = nil
                                revealedBottomIndex = nil
                            }
                            curlProgress = 0
                        }
                    }
                }
            }
    }
}
