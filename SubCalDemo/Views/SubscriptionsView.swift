//
//  SubscriptionsView.swift
//  SubCalDemo
//
//  Main Subscriptions calendar experience faithfully recreating the reference animation,
//  with full iPhone Duo adaptive layout compliance.
//

import SwiftUI

struct SubscriptionsView: View {
    @Environment(\.adaptiveLayoutContext) private var adaptiveLayout

    private let months = SubscriptionCalendarData.months

    @State private var currentIndex: Int = SubscriptionCalendarData.initialIndex
    @State private var curlProgress: CGFloat = 0
    @State private var curlAngle: CGFloat = 0
    @State private var curlingTopIndex: Int? = nil
    @State private var revealedBottomIndex: Int? = nil
    @State private var isAnimatingTurn: Bool = false

    @State private var sortOrder: SubscriptionSortOrder = .byDate
    @State private var scrollTargetID: String? = nil
    @State private var showingInfoSheet: Bool = false
    @State private var demoTask: Task<Void, Never>? = nil

    private var activePage: SubscriptionMonthPage {
        months[currentIndex]
    }

    var body: some View {
        ZStack {
            // Pure background layer allowed to ignore all safe areas
            Color(red: 0.968, green: 0.969, blue: 0.974)
                .ignoresSafeArea()

            // Main interactive container: strictly preserves lateral safe areas on iPhone Duo
            VStack(spacing: 0) {
                topNavigationBar

                // Centered layout column capped nicely for expanded Duo/iPad canvases
                VStack(spacing: 0) {
                    summaryHeader
                        .padding(.top, 10)
                        .padding(.bottom, 16)

                    SpiralCalendarDeckView(
                        months: months,
                        currentIndex: $currentIndex,
                        curlProgress: $curlProgress,
                        curlAngle: $curlAngle,
                        curlingTopIndex: $curlingTopIndex,
                        revealedBottomIndex: $revealedBottomIndex,
                        onRequestStep: { delta in
                            stepMonth(by: delta)
                        }
                    )
                    .padding(.bottom, 20)

                    UpcomingListView(
                        page: activePage,
                        sortOrder: $sortOrder,
                        scrollTargetID: scrollTargetID,
                        bottomPadding: adaptiveLayout.bottomSafePadding
                    )
                    .id(activePage.id)
                    .transition(.opacity.combined(with: .offset(y: 6)))
                }
                .frame(maxWidth: 420)
                .padding(.horizontal, AdaptiveLayoutContext.cardHorizontalPadding)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            }
            .ignoresSafeArea(edges: adaptiveLayout.topSafeAreaIgnoredEdges)
        }
        .sheet(isPresented: $showingInfoSheet) {
            DemoInfoSheetView(
                onReplayDemo: {
                    showingInfoSheet = false
                    replayReferenceSequence()
                },
                onResetToDecember: {
                    showingInfoSheet = false
                    resetToDecember()
                }
            )
            .presentationDetents([.medium])
            .presentationDragIndicator(.visible)
        }
        .onDisappear {
            demoTask?.cancel()
        }
    }

    // MARK: - Top Navigation Bar (Duo Compliant)

    private var topNavigationBar: some View {
        ZStack {
            Text("Subscriptions")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Color(white: 0.08))

            HStack(spacing: 0) {
                Button {
                    replayReferenceSequence()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: AdaptiveLayoutContext.navButtonIconSize, weight: .medium))
                        .foregroundStyle(Color(white: 0.56))
                        .frame(
                            minWidth: AdaptiveLayoutContext.minimumHitTargetSize,
                            minHeight: AdaptiveLayoutContext.minimumHitTargetSize
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Replay animation sequence")

                Spacer()

                Button {
                    showingInfoSheet = true
                } label: {
                    Image(systemName: "info.circle")
                        .font(.system(size: 18, weight: .regular))
                        .foregroundStyle(Color(white: 0.56))
                        .frame(
                            minWidth: AdaptiveLayoutContext.minimumHitTargetSize,
                            minHeight: AdaptiveLayoutContext.minimumHitTargetSize
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.trailing, adaptiveLayout.topTrailingStatusClearance)
                .accessibilityLabel("Animation details and controls")
            }
        }
        .frame(height: AdaptiveLayoutContext.navButtonSize)
        .padding(.horizontal, AdaptiveLayoutContext.headerHorizontalPadding - 6)
        .padding(.top, adaptiveLayout.headerTopPadding(forBarHeight: AdaptiveLayoutContext.navButtonSize))
        .padding(.bottom, 4)
    }

    // MARK: - Rolling Numeric Counter & Subtitle

    private var summaryHeader: some View {
        VStack(spacing: 4) {
            Text(activePage.totalAmount, format: .currency(code: "USD"))
                .font(.system(size: 42, weight: .bold, design: .default))
                .monospacedDigit()
                .tracking(-1.0)
                .foregroundStyle(Color(white: 0.07))
                .contentTransition(.numericText(value: activePage.totalAmount))

            Text(activePage.subtitle)
                .font(.system(size: 13.5, weight: .medium))
                .foregroundStyle(Color(white: 0.58))
                .id(activePage.subtitle)
                .transition(.opacity.combined(with: .scale(scale: 0.96)))
        }
        .animation(.snappy(duration: 0.48, extraBounce: 0.0), value: activePage.id)
    }

    // MARK: - Month Page Turn Animation

    private func stepMonth(by delta: Int) {
        guard !isAnimatingTurn else { return }
        let targetIndex = currentIndex + delta
        guard months.indices.contains(targetIndex) else { return }

        demoTask?.cancel()
        isAnimatingTurn = true
        scrollTargetID = nil
        UIImpactFeedbackGenerator(style: .light).impactOccurred()

        if delta > 0 {
            // Forward turn: natural organic peel starting from bottom-right corner toward top-left
            curlingTopIndex = currentIndex
            revealedBottomIndex = targetIndex
            curlProgress = 0.0
            curlAngle = -0.34

            withAnimation(.timingCurve(0.28, 0.06, 0.18, 1.0, duration: 0.72)) {
                curlProgress = 1.0
                curlAngle = -0.14
            }

            // Trigger odometer total & subtitle roll just as the page settles past the rings
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.52) {
                withAnimation(.snappy(duration: 0.50, extraBounce: 0.0)) {
                    currentIndex = targetIndex
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.76) {
                withAnimation(.snappy(duration: 0.28, extraBounce: 0.0)) {
                    curlingTopIndex = nil
                    revealedBottomIndex = nil
                }
                curlProgress = 0.0
                curlAngle = 0.0
                isAnimatingTurn = false
            }
        } else {
            // Backward turn: sheet unfurls diagonally down from top-left toward bottom-right
            curlingTopIndex = targetIndex
            revealedBottomIndex = currentIndex
            curlProgress = 1.0
            curlAngle = 0.28

            withAnimation(.timingCurve(0.24, 0.08, 0.22, 1.0, duration: 0.68)) {
                curlProgress = 0.0
                curlAngle = 0.12
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.48) {
                withAnimation(.snappy(duration: 0.48, extraBounce: 0.0)) {
                    currentIndex = targetIndex
                }
            }

            DispatchQueue.main.asyncAfter(deadline: .now() + 0.72) {
                withAnimation(.snappy(duration: 0.28, extraBounce: 0.0)) {
                    curlingTopIndex = nil
                    revealedBottomIndex = nil
                }
                curlProgress = 0.0
                curlAngle = 0.0
                isAnimatingTurn = false
            }
        }
    }

    private func resetToDecember() {
        demoTask?.cancel()
        isAnimatingTurn = false
        curlingTopIndex = nil
        revealedBottomIndex = nil
        curlProgress = 0
        scrollTargetID = nil
        withAnimation(.snappy(duration: 0.35)) {
            currentIndex = SubscriptionCalendarData.initialIndex
            sortOrder = .byDate
        }
    }

    /// Replays the exact reference video beat-for-beat:
    /// Dec 2026 ($58.97) -> Metal paper-curl flip to Jan 2027 -> odometer roll to $73.96 -> smooth list scroll.
    private func replayReferenceSequence() {
        demoTask?.cancel()
        demoTask = Task { @MainActor in
            isAnimatingTurn = false
            curlingTopIndex = nil
            revealedBottomIndex = nil
            curlProgress = 0
            scrollTargetID = nil
            sortOrder = .byDate
            currentIndex = SubscriptionCalendarData.initialIndex

            try? await Task.sleep(for: .milliseconds(550))
            guard !Task.isCancelled else { return }

            stepMonth(by: 1)

            try? await Task.sleep(for: .milliseconds(1350))
            guard !Task.isCancelled else { return }

            if let lastID = months[currentIndex].sortedUpcoming(by: .byDate).last?.id {
                scrollTargetID = lastID
            }
        }
    }
}

// MARK: - Info & Demo Control Sheet

private struct DemoInfoSheetView: View {
    let onReplayDemo: () -> Void
    let onResetToDecember: () -> Void

    var body: some View {
        NavigationStack {
            List {
                Section("Interaction Guide") {
                    Label("Tap < or > on the calendar to flip months", systemImage: "hand.tap")
                    Label("Drag from any corner or edge to lift and peel along your finger", systemImage: "hand.draw")
                    Label("Tap the top-left < chevron anytime to replay the reference demo", systemImage: "play.circle")
                }

                Section("Demo Actions") {
                    Button(action: onReplayDemo) {
                        Label("Replay Dec → Jan Sequence", systemImage: "sparkles")
                    }
                    Button(action: onResetToDecember) {
                        Label("Reset to December 2026", systemImage: "arrow.counterclockwise")
                    }
                }
            }
            .navigationTitle("Subscription Calendar")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}
