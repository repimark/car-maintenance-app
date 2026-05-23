import SwiftUI

// MARK: - CarbonLabel (mono uppercase eyebrow text)
struct CarbonLabel: View {
    let text: String
    var color: Color = CarbonTheme.textDim

    init(_ text: String, color: Color = CarbonTheme.textDim) {
        self.text = text
        self.color = color
    }

    var body: some View {
        Text(text.uppercased())
            .font(CarbonTheme.mono(9, .medium))
            .tracking(0.3)
            .foregroundStyle(color)
    }
}

// MARK: - CarbonChip
enum ChipTone { case overdue, soon, planned, ok, accent, neutral }

struct CarbonChip: View {
    let text: String
    let tone: ChipTone

    init(_ text: String, tone: ChipTone = .neutral) {
        self.text = text
        self.tone = tone
    }

    private var palette: (fg: Color, bd: Color) {
        switch tone {
        case .overdue: return (CarbonTheme.red, CarbonTheme.red)
        case .soon:    return (CarbonTheme.amber, CarbonTheme.amber)
        case .planned: return (CarbonTheme.textDim, CarbonTheme.lineHi)
        case .ok:      return (CarbonTheme.green, CarbonTheme.green)
        case .accent:  return (CarbonTheme.amber, CarbonTheme.amber)
        case .neutral: return (CarbonTheme.textDim, CarbonTheme.lineHi)
        }
    }

    var body: some View {
        Text(text.uppercased())
            .font(CarbonTheme.mono(8.5, .semibold))
            .tracking(0.22)
            .foregroundStyle(palette.fg)
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .overlay(Rectangle().stroke(palette.bd, lineWidth: 1))
            .fixedSize()
    }
}

// MARK: - CarbonTopBar
struct CarbonTopBar<Right: View>: View {
    var onBack: (() -> Void)?
    @ViewBuilder var right: () -> Right

    var body: some View {
        HStack(spacing: 10) {
            if let onBack {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(CarbonTheme.text)
                        .frame(width: 34, height: 34)
                        .overlay(Rectangle().stroke(CarbonTheme.lineHi, lineWidth: 1))
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            } else {
                Color.clear.frame(width: 34, height: 34)
            }
            Spacer(minLength: 0)
            right()
        }
        .padding(.horizontal, 18)
        .padding(.top, 62)
    }
}

extension CarbonTopBar where Right == EmptyView {
    init(onBack: (() -> Void)? = nil) {
        self.init(onBack: onBack, right: { EmptyView() })
    }
}

// MARK: - CarbonLogo (MARQUE — speedometer dial + wordmark with amber glow)
struct CarbonLogo: View {
    var size: CGFloat = 22
    var body: some View {
        HStack(spacing: 8) {
            ZStack {
                Circle().stroke(CarbonTheme.amber, lineWidth: 1.4)
                    .frame(width: size, height: size)
                ZStack {
                    Path { p in
                        p.move(to: CGPoint(x: size/2, y: 2 * size/24))
                        p.addLine(to: CGPoint(x: size/2, y: 5 * size/24))
                        p.move(to: CGPoint(x: 2 * size/24, y: size/2))
                        p.addLine(to: CGPoint(x: 5 * size/24, y: size/2))
                        p.move(to: CGPoint(x: 22 * size/24, y: size/2))
                        p.addLine(to: CGPoint(x: 19 * size/24, y: size/2))
                    }
                    .stroke(CarbonTheme.amber, lineWidth: 1.4)
                    Path { p in
                        p.move(to: CGPoint(x: size/2, y: size/2))
                        p.addLine(to: CGPoint(x: 17.5 * size/24, y: 7.5 * size/24))
                    }
                    .stroke(CarbonTheme.amber, style: StrokeStyle(lineWidth: 2, lineCap: .round))
                    Circle().fill(CarbonTheme.amber)
                        .frame(width: size * 3.2/24, height: size * 3.2/24)
                }
                .frame(width: size, height: size)
            }
            .shadow(color: CarbonTheme.amber.opacity(0.5), radius: 4)

            (
                Text("MAR").foregroundColor(CarbonTheme.text) +
                Text("QUE").foregroundColor(CarbonTheme.amber)
            )
            .font(CarbonTheme.display(18, .bold))
            .tracking(1.8)
            .shadow(color: CarbonTheme.amber.opacity(0.4), radius: 6)
        }
    }
}

// MARK: - CarbonField (underlined input row, optional amber-glow variant)
struct CarbonField: View {
    let label: String
    @Binding var value: String
    var prefix: String? = nil
    var unit: String? = nil
    var mono: Bool = false
    var big: Bool = false
    var amber: Bool = false
    var editable: Bool = true
    var keyboard: UIKeyboardType = .default

    var body: some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                CarbonLabel(label)
                Spacer(minLength: 0)
                if let unit { CarbonLabel(unit, color: CarbonTheme.textDimr) }
            }
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                if let prefix {
                    Text(prefix)
                        .font(prefixFont)
                        .foregroundStyle(amber ? CarbonTheme.amber : CarbonTheme.text)
                }
                if editable {
                    TextField("", text: $value)
                        .textFieldStyle(.plain)
                        .keyboardType(keyboard)
                        .font(inputFont)
                        .foregroundStyle(amber ? CarbonTheme.amber : CarbonTheme.text)
                        .tint(CarbonTheme.amber)
                        .monospacedDigit()
                        .shadow(color: amber ? CarbonTheme.amber.opacity(0.4) : .clear, radius: 14)
                } else {
                    Text(value)
                        .font(inputFont)
                        .foregroundStyle(amber ? CarbonTheme.amber : CarbonTheme.text)
                        .monospacedDigit()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .shadow(color: amber ? CarbonTheme.amber.opacity(0.4) : .clear, radius: 14)
                }
            }
            .padding(.vertical, 4)
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(amber ? CarbonTheme.amber : CarbonTheme.lineHi)
                    .frame(height: 1)
            }
            .shadow(color: amber ? CarbonTheme.amber.opacity(0.15) : .clear, radius: 12, y: 1)
        }
        .padding(.horizontal, 18)
        .padding(.top, 6)
        .padding(.bottom, 16)
    }

    private var inputFont: Font {
        if big {
            return mono ? CarbonTheme.display(26, .semibold) : CarbonTheme.display(26, .semibold)
        }
        return mono ? CarbonTheme.mono(16, .medium) : CarbonTheme.sans(16, .medium)
    }

    private var prefixFont: Font {
        let s: CGFloat = big ? 26 : 16
        return mono ? CarbonTheme.mono(s, .semibold) : CarbonTheme.display(s, .semibold)
    }
}

// MARK: - CarbonTabBar (fixed bottom: Garage / Log / + / Spend / Next)
struct CarbonTabBar: View {
    @Binding var tab: AppTab

    var body: some View {
        VStack(spacing: 0) {
            LinearGradient(
                colors: [.clear, CarbonTheme.bg],
                startPoint: .top, endPoint: .bottom
            )
            .frame(height: 36)
            .allowsHitTesting(false)

            HStack(spacing: 0) {
                tabButton(.garage,    "Garage")
                divider
                tabButton(.log,       "Log")
                divider
                tabButton(.add,       "+")
                divider
                tabButton(.analytics, "Spend")
                divider
                tabButton(.reminders, "Next")
            }
            .background(CarbonTheme.bg)
            .overlay(Rectangle().stroke(CarbonTheme.lineHi, lineWidth: 1))
            .padding(.horizontal, 12)
            .padding(.bottom, 34)
            .background(CarbonTheme.bg)
        }
    }

    private var divider: some View {
        Rectangle().fill(CarbonTheme.lineHi).frame(width: 1)
    }

    @ViewBuilder
    private func tabButton(_ id: AppTab, _ label: String) -> some View {
        let active = tab == id
        let isAdd = id == .add
        Button { tab = id } label: {
            ZStack(alignment: .top) {
                if active && !isAdd {
                    Rectangle()
                        .fill(CarbonTheme.amber)
                        .frame(height: 2)
                        .shadow(color: CarbonTheme.amber.opacity(0.5), radius: 8)
                }
                Text(label)
                    .font(isAdd
                        ? .system(size: 18, weight: .semibold)
                        : CarbonTheme.mono(9, .semibold))
                    .tracking(isAdd ? 0 : 0.22)
                    .foregroundStyle(isAdd
                        ? Color.black
                        : (active ? CarbonTheme.amber : CarbonTheme.textDim))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(isAdd ? CarbonTheme.amber : .clear)
                    .shadow(color: isAdd ? CarbonTheme.amber.opacity(0.4) : .clear, radius: 12)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity, minHeight: 42)
    }
}

// MARK: - Bar pieces

// Thin glowing horizontal accent line
struct CarbonAccentLine: View {
    var color: Color = CarbonTheme.amber
    var glow: CGFloat = 12
    var body: some View {
        Rectangle()
            .fill(color)
            .frame(height: 1)
            .shadow(color: color.opacity(0.4), radius: glow)
            .opacity(0.85)
    }
}

// 2px progress bar with optional glow at fill end
struct CarbonProgressBar: View {
    let fraction: Double
    let color: Color
    var glow: Bool = false
    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Rectangle().fill(CarbonTheme.line)
                Rectangle()
                    .fill(color)
                    .frame(width: max(0, min(geo.size.width, geo.size.width * CGFloat(fraction))))
                    .shadow(color: glow ? color.opacity(0.5) : .clear, radius: 6)
            }
        }
        .frame(height: 2)
    }
}

// Pulsing dot used for service warning indicator
struct CarbonPulseDot: View {
    let color: Color
    @State private var on = true
    var body: some View {
        Circle()
            .fill(color)
            .frame(width: 8, height: 8)
            .shadow(color: color, radius: 6)
            .opacity(on ? 1.0 : 0.4)
            .onAppear {
                withAnimation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true)) {
                    on.toggle()
                }
            }
    }
}
