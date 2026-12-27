import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// One destination shown in a LiquidGlassTabBar.
public struct LiquidGlassTabItem<ID: Hashable>: Identifiable {
    public let id: ID
    public let title: String
    /// SF Symbol used when the item is not selected.
    public let icon: String
    /// SF Symbol used when the item is selected.
    public let activeIcon: String

    public init(id: ID, title: String, icon: String, activeIcon: String? = nil) {
        self.id = id
        self.title = title
        self.icon = icon
        self.activeIcon = activeIcon ?? icon
    }
}

/// A floating Liquid Glass tab bar whose selection pill follows a continuous press-and-drag.
///
/// Press anywhere on the bar and slide: the glass pill tracks the finger, and the
/// selection changes as the finger crosses each slot, with a light haptic tick.
/// Releasing the finger springs the pill onto the selected item.
public struct LiquidGlassTabBar<ID: Hashable>: View {
    @Binding private var selection: ID
    private let items: [LiquidGlassTabItem<ID>]
    private let accent: Color
    private let selectedForeground: Color
    private let unselectedForeground: Color

    @State private var dragX: CGFloat?

    private let inset: CGFloat = 6

    public init(
        selection: Binding<ID>,
        items: [LiquidGlassTabItem<ID>],
        accent: Color = LiquidGlassTheme.accent,
        selectedForeground: Color = .black,
        unselectedForeground: Color = LiquidGlassTheme.secondaryText
    ) {
        self._selection = selection
        self.items = items
        self.accent = accent
        self.selectedForeground = selectedForeground
        self.unselectedForeground = unselectedForeground
    }

    public var body: some View {
        GeometryReader { geo in
            let count = max(items.count, 1)
            let innerWidth = max(geo.size.width - inset * 2, 1)
            let slot = innerWidth / CGFloat(count)
            let pillWidth = slot
            let selectedIndex = index(of: selection)
            let restingCenter = inset + slot * (CGFloat(selectedIndex) + 0.5)
            let rawCenter = dragX ?? restingCenter
            let minCenter = inset + pillWidth / 2
            let maxCenter = geo.size.width - inset - pillWidth / 2
            let center = min(max(rawCenter, minCenter), maxCenter)

            ZStack(alignment: .leading) {
                Capsule(style: .continuous)
                    .fill(accent)
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(Color.white.opacity(0.28), lineWidth: 1)
                    )
                    .shadow(color: accent.opacity(0.35), radius: 10, y: 3)
                    .frame(width: pillWidth, height: max(geo.size.height - inset * 2, 1))
                    .scaleEffect(x: dragX == nil ? 1 : 1.08, y: dragX == nil ? 1 : 1.04)
                    .position(x: center, y: geo.size.height / 2)
                    .animation(
                        dragX == nil
                            ? .spring(response: 0.32, dampingFraction: 0.78)
                            : .interactiveSpring(response: 0.18, dampingFraction: 0.86),
                        value: center
                    )
                    .animation(.spring(response: 0.28, dampingFraction: 0.8), value: dragX == nil)

                HStack(spacing: 4) {
                    ForEach(items) { item in
                        let isSelected = selection == item.id
                        VStack(spacing: 4) {
                            Image(systemName: isSelected ? item.activeIcon : item.icon)
                                .font(.system(size: 19, weight: .bold))
                            Text(item.title)
                                .font(.system(size: 10.5, weight: .heavy, design: .rounded))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                                .allowsTightening(true)
                        }
                        .foregroundStyle(isSelected ? selectedForeground : unselectedForeground)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel(item.title)
                        .accessibilityAddTraits(isSelected ? [.isButton, .isSelected] : .isButton)
                        .accessibilityAction {
                            select(item.id, animated: true)
                        }
                    }
                }
                .padding(inset)
            }
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        dragX = value.location.x
                        updateSelection(at: value.location.x, slot: slot)
                    }
                    .onEnded { value in
                        updateSelection(at: value.location.x, slot: slot)
                        withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                            dragX = nil
                        }
                    }
            )
        }
        .frame(height: 62)
        .background(GlassSurface(radius: 999, capsule: true, prominent: true))
        .overlay(alignment: .top) {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            Color.white.opacity(0),
                            Color.white.opacity(0.35),
                            Color.white.opacity(0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(height: 1)
                .padding(.horizontal, 40)
        }
        .shadow(color: Color.black.opacity(0.35), radius: 16, y: 8)
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 4)
        .accessibilityElement(children: .contain)
    }

    private func index(of id: ID) -> Int {
        items.firstIndex(where: { $0.id == id }) ?? 0
    }

    private func tabIndex(for x: CGFloat, slot: CGFloat) -> Int {
        guard slot > 0, !items.isEmpty else { return 0 }
        let raw = Int(((x - inset) / slot).rounded(.down))
        return min(max(raw, 0), items.count - 1)
    }

    private func updateSelection(at x: CGFloat, slot: CGFloat) {
        guard !items.isEmpty else { return }
        let next = items[tabIndex(for: x, slot: slot)].id
        guard next != selection else { return }
        selection = next
        LiquidGlassHaptics.play(.light)
    }

    private func select(_ id: ID, animated: Bool) {
        guard id != selection else { return }
        LiquidGlassHaptics.play(.light)
        if animated {
            withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                selection = id
            }
        } else {
            selection = id
        }
    }
}

enum LiquidGlassHaptics {
    enum Kind { case light, medium, selection }

    static func play(_ kind: Kind) {
        #if canImport(UIKit)
        switch kind {
        case .light:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .medium:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .selection:
            UISelectionFeedbackGenerator().selectionChanged()
        }
        #endif
    }
}
