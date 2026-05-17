import SwiftUI

// MARK: - Public API

@available(iOS 18.0, *)
public struct StepItem: Identifiable, Equatable {
    public let id: UUID
    public let title: String
    public let subtitle: String?

    public init(id: UUID = UUID(), title: String, subtitle: String? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
    }
}

@available(iOS 18.0, *)
public enum StepperStyle: CaseIterable {
    case flat
    case filled
    case outlined
    case glass
    case pill
}

@available(iOS 18.0, *)
public enum StepperAnimation {
    case spring
    case ease
    case bouncy

    /// Resolve into a SwiftUI Animation. Duration tuned for pleasant step transitions.
    func resolve() -> Animation {
        switch self {
        case .spring:
            return .spring(duration: 0.5, bounce: 0.3)
        case .ease:
            return .easeInOut(duration: 0.45)
        case .bouncy:
            return .bouncy(duration: 0.6, extraBounce: 0.25)
        }
    }
}

// MARK: - Stepper View

@available(iOS 18.0, *)
public struct StepperView: View {
    public let steps: [StepItem]
    @Binding public var currentIndex: Int
    public var style: StepperStyle = .flat
    public var showsLabels: Bool = true
    public var animation: StepperAnimation = .spring

    public init(
        steps: [StepItem],
        currentIndex: Binding<Int>,
        style: StepperStyle = .flat,
        showsLabels: Bool = true,
        animation: StepperAnimation = .spring
    ) {
        self.steps = steps
        self._currentIndex = currentIndex
        self.style = style
        self.showsLabels = showsLabels
        self.animation = animation
    }

    public var body: some View {
        VStack(spacing: 8) {
            StepperTrack(
                steps: steps,
                currentIndex: $currentIndex,
                style: style,
                animation: animation
            )
            if showsLabels {
                labelsRow
            }
        }
        .accessibilityElement(children: .contain)
    }

    @ViewBuilder
    private var labelsRow: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(steps.indices, id: \.self) { index in
                let step = steps[index]
                let isCurrent = index == currentIndex
                let isCompleted = index < currentIndex
                VStack(spacing: 2) {
                    Text(step.title)
                        .font(.footnote.weight(isCurrent ? .semibold : .regular))
                        .foregroundStyle(labelColor(isCompleted: isCompleted, isCurrent: isCurrent))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .frame(maxWidth: .infinity)
                    if let subtitle = step.subtitle, !subtitle.isEmpty {
                        Text(subtitle)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .frame(maxWidth: .infinity)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
    }

    private func labelColor(isCompleted: Bool, isCurrent: Bool) -> some ShapeStyle {
        if isCurrent { return AnyShapeStyle(.primary) }
        if isCompleted { return AnyShapeStyle(.secondary) }
        return AnyShapeStyle(.tertiary)
    }
}

// MARK: - Track + Steps

@available(iOS 18.0, *)
private struct StepperTrack: View {
    let steps: [StepItem]
    @Binding var currentIndex: Int
    let style: StepperStyle
    let animation: StepperAnimation

    var body: some View {
        HStack(alignment: .center, spacing: 0) {
            ForEach(steps.indices, id: \.self) { index in
                let step = steps[index]
                let isCurrent = index == currentIndex
                let isCompleted = index < currentIndex
                let isUpcoming = index > currentIndex

                HStack(spacing: 0) {
                    if index != 0 {
                        connector(isActive: isCompleted)
                    }

                    stepNode(index: index,
                             isCompleted: isCompleted,
                             isCurrent: isCurrent,
                             isUpcoming: isUpcoming)
                        .frame(maxWidth: .infinity)

                    if index != steps.count - 1 {
                        connector(isActive: index < currentIndex)
                    }
                }
                .accessibilityLabel(accessibilityLabel(for: step, index: index))
                .accessibilityAddTraits(isCurrent ? .isSelected : [])
            }
        }
        .animation(animation.resolve(), value: currentIndex)
    }

    @ViewBuilder
    private func connector(isActive: Bool) -> some View {
        Rectangle()
            .fill(isActive ? Color.accentColor : Color.secondary.opacity(0.3))
            .frame(height: 2)
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 8)
            .opacity(0.9)
    }

    @ViewBuilder
    private func stepNode(index: Int, isCompleted: Bool, isCurrent: Bool, isUpcoming: Bool) -> some View {
        switch style {
        case .flat:
            FlatNode(index: index, isCompleted: isCompleted, isCurrent: isCurrent)
        case .filled:
            FilledNode(index: index, isCompleted: isCompleted, isCurrent: isCurrent)
        case .outlined:
            OutlinedNode(index: index, isCompleted: isCompleted, isCurrent: isCurrent)
        case .glass:
            GlassNode(index: index, isCompleted: isCompleted, isCurrent: isCurrent)
        case .pill:
            PillNode(step: steps[index], index: index, isCompleted: isCompleted, isCurrent: isCurrent)
        }
    }

    private func accessibilityLabel(for step: StepItem, index: Int) -> String {
        let position = index + 1
        let total = steps.count
        var parts: [String] = ["Step \(position) of \(total): \(step.title)"]
        if index == currentIndex { parts.append("current") }
        else if index < currentIndex { parts.append("completed") }
        return parts.joined(separator: " — ")
    }
}

// MARK: - Node Styles

@available(iOS 18.0, *)
private struct FlatNode: View {
    let index: Int
    let isCompleted: Bool
    let isCurrent: Bool

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isCurrent ? Color.accentColor : Color.secondary.opacity(0.5), lineWidth: isCurrent ? 3 : 1)
                .frame(width: 28, height: 28)
            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Color.accentColor)
            } else {
                Text("\(index + 1)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(isCurrent ? Color.accentColor : .secondary)
            }
        }
    }
}

@available(iOS 18.0, *)
private struct FilledNode: View {
    let index: Int
    let isCompleted: Bool
    let isCurrent: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(isCompleted || isCurrent ? Color.accentColor : Color.secondary.opacity(0.15))
                .frame(width: 30, height: 30)
            Circle()
                .strokeBorder(.white.opacity(isCompleted || isCurrent ? 0.6 : 0.2), lineWidth: 1)
                .blendMode(.overlay)
            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Color.white)
            } else {
                Text("\(index + 1)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(isCurrent ? Color.white : .secondary)
            }
        }
    }
}

@available(iOS 18.0, *)
private struct OutlinedNode: View {
    let index: Int
    let isCompleted: Bool
    let isCurrent: Bool

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(Color.secondary.opacity(0.5), lineWidth: 1)
                .frame(width: 30, height: 30)
            if isCurrent {
                Circle()
                    .strokeBorder(Color.accentColor, lineWidth: 3)
                    .blur(radius: 0.2)
            }
            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Color.accentColor)
            } else {
                Text("\(index + 1)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(isCurrent ? Color.accentColor : .secondary)
            }
        }
    }
}

@available(iOS 18.0, *)
private struct GlassNode: View {
    let index: Int
    let isCompleted: Bool
    let isCurrent: Bool

    var body: some View {
        let baseSize: CGFloat = 34
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .frame(width: baseSize, height: baseSize)
                .background(
                    Circle().fill(.ultraThinMaterial)
                )
                .overlay(
                    Circle()
                        .stroke(
                            LinearGradient(colors: [Color.white.opacity(0.7), Color.white.opacity(0.05)],
                                           startPoint: .topLeading,
                                           endPoint: .bottomTrailing),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
                .innerShadow(shape: Circle(), radius: 1.6, opacity: 0.25)

            if isCompleted {
                Image(systemName: "checkmark")
                    .font(.footnote.weight(.bold))
                    .foregroundStyle(Color.accentColor)
            } else {
                Text("\(index + 1)")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(isCurrent ? Color.accentColor : .secondary)
            }
        }
    }
}

@available(iOS 18.0, *)
private struct PillNode: View {
    let step: StepItem
    let index: Int
    let isCompleted: Bool
    let isCurrent: Bool

    var body: some View {
        HStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(isCompleted || isCurrent ? Color.accentColor : Color.secondary.opacity(0.15))
                    .frame(width: 24, height: 24)
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption2.weight(.bold))
                        .foregroundStyle(.white)
                } else {
                    Text("\(index + 1)")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(isCurrent ? .white : .secondary)
                }
            }
            if step.title.isEmpty == false {
                Text(step.title)
                    .font(.caption.weight(isCurrent ? .semibold : .regular))
                    .foregroundStyle(isCurrent || isCompleted ? Color.white : .primary)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isCompleted || isCurrent ? Color.accentColor.opacity(0.95) : Color.secondary.opacity(0.12))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(isCurrent ? Color.accentColor.opacity(0.9) : Color.secondary.opacity(0.25),
                        lineWidth: isCurrent ? 2 : 1)
        )
    }
}

// MARK: - Inner Shadow helper

@available(iOS 18.0, *)
private extension View {
    func innerShadow<S: Shape>(shape: S, radius: CGFloat, opacity: CGFloat) -> some View {
        self.overlay(
            shape
                .stroke(.black.opacity(opacity), lineWidth: radius)
                .blur(radius: radius)
                .mask(shape)
        )
    }
}

// MARK: - Previews

@available(iOS 18.0, *)
private struct StepperPreviewHarness: View {
    let style: StepperStyle
    let showsLabels: Bool
    let animation: StepperAnimation
    let steps: [StepItem]

    @State private var index: Int = 0

    var body: some View {
        VStack(spacing: 24) {
            StepperView(steps: steps, currentIndex: $index, style: style, showsLabels: showsLabels, animation: animation)
        }
        .padding()
        .task {
            // Cycle every 1.5 seconds
            for await _ in Timer.publish(every: 1.5, on: .main, in: .common).autoconnect().values {
                index = (index + 1) % steps.count
            }
        }
    }
}

@available(iOS 18.0, *)
private let fourSteps: [StepItem] = [
    StepItem(title: "Upload Video"),
    StepItem(title: "Configure"),
    StepItem(title: "Generate"),
    StepItem(title: "Results")
]

@available(iOS 18.0, *)
#Preview("Flat + spring") {
    StepperPreviewHarness(style: .flat, showsLabels: true, animation: .spring, steps: fourSteps)
}

@available(iOS 18.0, *)
#Preview("Filled + ease") {
    StepperPreviewHarness(style: .filled, showsLabels: true, animation: .ease, steps: fourSteps)
}

@available(iOS 18.0, *)
#Preview("Outlined + bouncy") {
    StepperPreviewHarness(style: .outlined, showsLabels: true, animation: .bouncy, steps: fourSteps)
}

@available(iOS 18.0, *)
#Preview("Glass + spring") {
    StepperPreviewHarness(style: .glass, showsLabels: true, animation: .spring, steps: fourSteps)
}

@available(iOS 18.0, *)
#Preview("Pill + ease (labels inside)") {
    StepperPreviewHarness(style: .pill, showsLabels: false, animation: .ease, steps: fourSteps)
}
