import SwiftUI

@main
struct SecretCalcApp: App {
    var body: some Scene {
        WindowGroup {
            CalculatorView()
                .preferredColorScheme(.dark)
        }
    }
}

struct CalculatorView: View {
    @State private var display = "0"
    @State private var currentNumber: Double = 0
    @State private var previousNumber: Double = 0
    @State private var currentOperation: String? = nil
    @State private var shouldResetDisplay = false
    @State private var isEasterEggActive = false
    @State private var inputHistory = ""

    private let buttons: [[String]] = [
        ["⌫", "C", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "-"],
        ["1", "2", "3", "+"],
        ["+/-", "0", ".", "="]
    ]

    var body: some View {
        GeometryReader { geometry in
            let spacing: CGFloat = 12
            let buttonDiameter = max(44, (geometry.size.width - spacing * 5) / 4)

            ZStack {
                Color.black.ignoresSafeArea()

                VStack(spacing: spacing) {
                    HStack {
                        Image(systemName: "list.bullet")
                            .font(.title2)
                            .foregroundStyle(.orange)
                            .padding(10)
                            .background(Color(white: 0.15))
                            .clipShape(Circle())
                        Spacer()
                        Image(systemName: "plus.forwardslash.minus")
                            .font(.title2)
                            .foregroundStyle(.orange)
                            .padding(10)
                            .background(Color(white: 0.15))
                            .clipShape(Circle())
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)

                    Spacer()

                    HStack {
                        Spacer()
                        Text(formattedDisplay)
                            .font(.system(size: isEasterEggActive ? 54 : 80, weight: .light))
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.4)
                            .padding(.horizontal, 24)
                    }
                    .padding(.bottom, 8)

                    ForEach(buttons, id: \.self) { row in
                        HStack(spacing: spacing) {
                            ForEach(row, id: \.self) { item in
                                Button {
                                    buttonTapped(item)
                                } label: {
                                    Text(item)
                                        .font(.system(size: 32, weight: .regular))
                                        .frame(width: buttonDiameter, height: buttonDiameter)
                                        .background(buttonColor(item))
                                        .foregroundStyle(.white)
                                        .clipShape(Circle())
                                }
                            }
                        }
                    }
                }
                .padding(.bottom, 20)
            }
        }
    }

    private var formattedDisplay: String {
        if isEasterEggActive {
            return display
        }
        if display.contains(".") {
            return display
        }
        if let num = Double(display), abs(num) < 1_000_000_000_000 {
            let formatter = NumberFormatter()
            formatter.numberStyle = .decimal
            formatter.maximumFractionDigits = 8
            return formatter.string(from: NSNumber(value: num)) ?? display
        }
        return display
    }

    private func buttonColor(_ item: String) -> Color {
        if ["÷", "×", "-", "+", "="].contains(item) {
            return .orange
        } else if ["⌫", "C", "%"].contains(item) {
            return Color(white: 0.36)
        } else {
            return Color(white: 0.2)
        }
    }

    private func buttonTapped(_ item: String) {
        if Int(item) != nil {
            inputHistory.append(item)
            if inputHistory.count > 15 {
                inputHistory.removeFirst()
            }

            if inputHistory.hasSuffix("00000") {
                triggerEasterEgg("Bismillah")
                return
            } else if inputHistory.hasSuffix("0123456789") {
                triggerEasterEgg("Wallahi")
                return
            } else if inputHistory.hasSuffix("9876543210") {
                triggerEasterEgg("Allah Akbar")
                return
            }
        } else {
            inputHistory = ""
        }

        if isEasterEggActive {
            isEasterEggActive = false
            display = "0"
        }

        switch item {
        case "0"..."9":
            if display == "0" || shouldResetDisplay {
                display = item
                shouldResetDisplay = false
            } else {
                display += item
            }
        case ".":
            if shouldResetDisplay {
                display = "0."
                shouldResetDisplay = false
            } else if !display.contains(".") {
                display += "."
            }
        case "C":
            display = "0"
            currentNumber = 0
            previousNumber = 0
            currentOperation = nil
            inputHistory = ""
        case "⌫":
            if display.count > 1 {
                display.removeLast()
            } else {
                display = "0"
            }
        case "+/-":
            if let val = Double(display), val != 0 {
                let toggled = val * -1
                display = formatResult(toggled)
            }
        case "%":
            if let val = Double(display) {
                display = formatResult(val / 100.0)
            }
        case "÷", "×", "-", "+":
            previousNumber = Double(display) ?? 0
            currentOperation = item
            shouldResetDisplay = true
        case "=":
            guard let op = currentOperation else { return }
            currentNumber = Double(display) ?? 0
            var result: Double = 0
            switch op {
            case "+": result = previousNumber + currentNumber
            case "-": result = previousNumber - currentNumber
            case "×": result = previousNumber * currentNumber
            case "÷": result = currentNumber == 0 ? 0 : previousNumber / currentNumber
            default: break
            }
            display = formatResult(result)
            currentOperation = nil
            shouldResetDisplay = true
        default:
            break
        }
    }

    private func triggerEasterEgg(_ text: String) {
        isEasterEggActive = true
        display = text
        shouldResetDisplay = true
        inputHistory = ""
    }

    private func formatResult(_ val: Double) -> String {
        if val.truncatingRemainder(dividingBy: 1) == 0 && abs(val) < 1e12 {
            return String(format: "%.0f", val)
        }
        return String(val)
    }
}
