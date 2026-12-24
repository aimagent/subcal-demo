//
//  UpcomingListView.swift
//  SubCalDemo
//
//  Upcoming subscription renewals list with sort pill and soft top-edge fade scroll mask.
//

import SwiftUI

struct UpcomingListView: View {
    let page: SubscriptionMonthPage
    @Binding var sortOrder: SubscriptionSortOrder
    let scrollTargetID: String?
    let bottomPadding: CGFloat

    private var items: [SubscriptionCharge] {
        page.sortedUpcoming(by: sortOrder)
    }

    var body: some View {
        VStack(spacing: 10) {
            // Section header: Upcoming + By date pill
            HStack(alignment: .center) {
                Text("Upcoming")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color(white: 0.08))

                Spacer()

                Menu {
                    ForEach(SubscriptionSortOrder.allCases, id: \.self) { order in
                        Button {
                            withAnimation(.snappy(duration: 0.3)) {
                                sortOrder = order
                            }
                        } label: {
                            Label(
                                order.rawValue,
                                systemImage: sortOrder == order ? "checkmark" : "arrow.up.arrow.down"
                            )
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Text(sortOrder.rawValue)
                            .font(.system(size: 12.5, weight: .medium))
                        Image(systemName: "chevron.down")
                            .font(.system(size: 9.5, weight: .semibold))
                    }
                    .foregroundStyle(Color(white: 0.46))
                    .padding(.horizontal, 11)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color(white: 0.935))
                    )
                }
                .accessibilityLabel("Sort upcoming subscriptions")
            }

            // Scrollable subscription rows with soft top fade mask
            ScrollViewReader { proxy in
                ScrollView(.vertical, showsIndicators: false) {
                    if items.isEmpty {
                        VStack(spacing: 6) {
                            Text("All subscriptions paid")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color(white: 0.35))
                            Text("No remaining charges for \(page.monthName).")
                                .font(.system(size: 12.5))
                                .foregroundStyle(Color(white: 0.58))
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 28)
                    } else {
                        LazyVStack(spacing: 14) {
                            ForEach(items) { charge in
                                SubscriptionRowView(charge: charge)
                                    .id(charge.id)
                            }
                        }
                        .padding(.top, 10)
                        .padding(.bottom, max(bottomPadding, 18))
                    }
                }
                .mask(
                    VStack(spacing: 0) {
                        LinearGradient(
                            colors: [.clear, .black],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 14)

                        Rectangle().fill(Color.black)

                        LinearGradient(
                            colors: [.black, .clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                        .frame(height: 16)
                    }
                )
                .onChange(of: scrollTargetID) { _, targetID in
                    guard let targetID else { return }
                    withAnimation(.easeInOut(duration: 1.05)) {
                        proxy.scrollTo(targetID, anchor: .bottom)
                    }
                }
            }
        }
    }
}

private struct SubscriptionRowView: View {
    let charge: SubscriptionCharge

    var body: some View {
        HStack(spacing: 12) {
            ServiceIconView(service: charge.service, size: 36)
                .shadow(color: Color.black.opacity(0.06), radius: 2, y: 1)

            VStack(alignment: .leading, spacing: 2) {
                Text(charge.service.displayName)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(Color(white: 0.08))

                Text(charge.subtitle)
                    .font(.system(size: 12.5, weight: .regular))
                    .foregroundStyle(Color(white: 0.56))
            }

            Spacer(minLength: 8)

            Text(String(format: "$%.2f", charge.price))
                .font(.system(size: 15, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(Color(white: 0.08))
        }
        .contentShape(Rectangle())
    }
}
