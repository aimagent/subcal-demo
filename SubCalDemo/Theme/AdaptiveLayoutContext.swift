//
//  AdaptiveLayoutContext.swift
//  SubCalDemo
//
//  基于 SwiftUI Environment 与 GeometryProxy 的纯原生自适应布局上下文（遵循 iPhone Duo 统一规范）。
//

import SwiftUI

public struct AdaptiveLayoutContext: Equatable, Sendable {
    public var isExpandedCanvas: Bool = false
    public var isVerticalSplitCanvas: Bool = false
    public var isHorizontalSplitCanvas: Bool {
        isExpandedCanvas && !isVerticalSplitCanvas
    }
    public var requiresEdgeCornerClearance: Bool = false
    public var cornerSafeTopInset: CGFloat = Self.duoCornerTopInset
    public var safeAreaTopInset: CGFloat = 0
    public var safeAreaBottomInset: CGFloat = Self.defaultSafeAreaBottomInset
    public var topTrailingStatusClearance: CGFloat = 0

    // MARK: - 共通设计常量

    public static let duoCornerTopInset: CGFloat = 28
    public static let duoStatusBarCenterY: CGFloat = 47.5
    public static let mainHeaderBarHeight: CGFloat = 44
    public static let defaultSafeAreaBottomInset: CGFloat = 34
    public static let verticalSplitStatusOcclusionRatio: CGFloat = 0.1913

    public static let headerHorizontalPadding: CGFloat = 16
    public static let cardHorizontalPadding: CGFloat = 20
    public static let compactHeaderTopPadding: CGFloat = 8
    public static let compactTopBarPadding: CGFloat = 8
    public static let compactBottomSafePadding: CGFloat = 12

    public static let minimumHitTargetSize: CGFloat = 44
    public static let navButtonSize: CGFloat = 40
    public static let navButtonIconSize: CGFloat = 16

    // MARK: - 语义化布局派生属性

    public var headerTopPadding: CGFloat {
        headerTopPadding(forBarHeight: Self.mainHeaderBarHeight)
    }

    public func headerTopPadding(forBarHeight barHeight: CGFloat) -> CGFloat {
        if isVerticalSplitCanvas {
            return max(0, (Self.duoStatusBarCenterY - barHeight / 2.0).rounded())
        }
        return requiresEdgeCornerClearance ? cornerSafeTopInset : Self.compactHeaderTopPadding
    }

    public var topBarPadding: CGFloat {
        (requiresEdgeCornerClearance || isExpandedCanvas) ? cornerSafeTopInset : Self.compactTopBarPadding
    }

    public var bottomSafePadding: CGFloat {
        requiresEdgeCornerClearance ? safeAreaBottomInset : Self.compactBottomSafePadding
    }

    public var topSafeAreaIgnoredEdges: Edge.Set {
        isExpandedCanvas ? .top : []
    }
}

private struct AdaptiveLayoutContextKey: EnvironmentKey {
    static let defaultValue = AdaptiveLayoutContext()
}

extension EnvironmentValues {
    public var adaptiveLayoutContext: AdaptiveLayoutContext {
        get { self[AdaptiveLayoutContextKey.self] }
        set { self[AdaptiveLayoutContextKey.self] = newValue }
    }
}

private struct ContainerGeometrySnapshot: Equatable, Sendable {
    var size: CGSize = .zero
    var safeAreaTop: CGFloat = 0
    var safeAreaBottom: CGFloat = 0
    var safeAreaLeading: CGFloat = 0
    var safeAreaTrailing: CGFloat = 0
    var cornerTopHeight: CGFloat = 0
    var hasDivisionRegion: Bool = false
    var isHorizontalDivision: Bool = false
    var topTrailingOcclusionWidth: CGFloat = 0

    var fullWidth: CGFloat { size.width + safeAreaLeading + safeAreaTrailing }
    var fullHeight: CGFloat { size.height + safeAreaTop + safeAreaBottom }
}

private struct AdaptiveSceneContainerModifier: ViewModifier {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.adaptiveVerticalToolbarCheck) private var hasVerticalToolbar
    @Environment(\.adaptiveLayoutContext) private var parentContext
    @State private var snapshot = ContainerGeometrySnapshot()

    let isModalPresentation: Bool

    private var resolvedContext: AdaptiveLayoutContext {
        let isExpanded = (horizontalSizeClass == .regular)
            || snapshot.hasDivisionRegion
            || (isModalPresentation && parentContext.isExpandedCanvas)

        let isPortraitGeometry: Bool = {
            if snapshot.hasDivisionRegion {
                return snapshot.isHorizontalDivision
            }
            if snapshot.fullWidth > 0 && snapshot.fullHeight > 0 {
                return snapshot.fullWidth < snapshot.fullHeight
            }
            return parentContext.isVerticalSplitCanvas
        }()

        let isVerticalSplit = isExpanded && isPortraitGeometry
        let hasLateralSystemBar = hasVerticalToolbar || snapshot.safeAreaTrailing > 0 || snapshot.safeAreaLeading > 0
        let lacksTopNotchWithRoundedCorners = (snapshot.safeAreaTop == 0) && (snapshot.cornerTopHeight > 0 || hasLateralSystemBar)
        let requiresCornerClearance = isExpanded
            || hasVerticalToolbar
            || lacksTopNotchWithRoundedCorners
            || (isModalPresentation && parentContext.requiresEdgeCornerClearance)

        let derivedSafeTop = snapshot.safeAreaTop > 0 ? snapshot.safeAreaTop.rounded() : parentContext.safeAreaTopInset
        let derivedSafeBottom = snapshot.safeAreaBottom > 0 ? snapshot.safeAreaBottom.rounded() : parentContext.safeAreaBottomInset

        let derivedTrailingOcclusion: CGFloat = {
            guard isVerticalSplit else { return 0 }
            if snapshot.topTrailingOcclusionWidth > 0 {
                return snapshot.topTrailingOcclusionWidth.rounded()
            }
            let referenceWidth = snapshot.fullWidth > 0 ? min(snapshot.fullWidth, snapshot.fullHeight) : 0
            if referenceWidth > 0 {
                return (referenceWidth * AdaptiveLayoutContext.verticalSplitStatusOcclusionRatio).rounded()
            }
            return parentContext.topTrailingStatusClearance
        }()

        return AdaptiveLayoutContext(
            isExpandedCanvas: isExpanded,
            isVerticalSplitCanvas: isVerticalSplit,
            requiresEdgeCornerClearance: requiresCornerClearance,
            cornerSafeTopInset: parentContext.cornerSafeTopInset,
            safeAreaTopInset: derivedSafeTop,
            safeAreaBottomInset: derivedSafeBottom,
            topTrailingStatusClearance: derivedTrailingOcclusion
        )
    }

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: ContainerGeometrySnapshot.self) { proxy in
                var cornerTop: CGFloat = 0
                if #available(iOS 26.0, *) {
                    cornerTop = max(
                        proxy.containerCornerInsets.topLeading.height,
                        proxy.containerCornerInsets.topTrailing.height
                    )
                }

                var hasDivision = false
                var isHorizDivision = false
                var occlusionWidth: CGFloat = 0

                if #available(iOS 27.1, *) {
                    let divisions = proxy.reservedRegions(kind: .division, options: .includeInactive)
                    if let fold = divisions.first, fold.frame.width > 0 || fold.frame.height > 0 {
                        hasDivision = true
                        isHorizDivision = fold.frame.width > fold.frame.height
                    }

                    let occlusions = proxy.reservedRegions(kind: .occlusion, options: .includeInactive)
                    for region in occlusions where region.isActive {
                        if region.frame.minY < 100 && region.frame.maxX > proxy.size.width * 0.5 {
                            let widthFromTrailing = proxy.size.width - region.frame.minX
                            if widthFromTrailing > occlusionWidth {
                                occlusionWidth = widthFromTrailing
                            }
                        }
                    }
                }

                return ContainerGeometrySnapshot(
                    size: proxy.size,
                    safeAreaTop: proxy.safeAreaInsets.top,
                    safeAreaBottom: proxy.safeAreaInsets.bottom,
                    safeAreaLeading: proxy.safeAreaInsets.leading,
                    safeAreaTrailing: proxy.safeAreaInsets.trailing,
                    cornerTopHeight: cornerTop,
                    hasDivisionRegion: hasDivision,
                    isHorizontalDivision: isHorizDivision,
                    topTrailingOcclusionWidth: occlusionWidth
                )
            } action: { newSnapshot in
                if snapshot != newSnapshot {
                    snapshot = newSnapshot
                }
            }
            .environment(\.adaptiveLayoutContext, resolvedContext)
    }
}

extension EnvironmentValues {
    fileprivate var adaptiveVerticalToolbarCheck: Bool {
        if #available(iOS 27.1, *) {
            return self.toolbarVerticalEdge != nil
        }
        return false
    }
}

extension View {
    public func adaptiveSceneContainer(isModal: Bool = false) -> some View {
        modifier(AdaptiveSceneContainerModifier(isModalPresentation: isModal))
    }
}
