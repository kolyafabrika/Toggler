import SwiftUI

struct Toggler: View {
    @Binding var isOn: Bool
    var showLabels: Bool = false
    
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging = false

    private var scale: CGFloat {
        switch dynamicTypeSize {
        case .xSmall: 0.9
        case .small: 0.95
        case .medium, .large: 1.0
        case .xLarge: 1.05
        case .xxLarge: 1.1
        case .xxxLarge: 1.2
        case .accessibility1: 1.25
        case .accessibility2: 1.3
        case .accessibility3: 1.35
        case .accessibility4: 1.4
        case .accessibility5: 1.45
        @unknown default: 1.0
        }
    }
    
    private var labelWidthMultiplier: Double {
        showLabels ? 1.05 : 1.0
    }
    
    private var trackWidth: CGFloat { 54 * scale * labelWidthMultiplier }
    private var trackHeight: CGFloat { 31 * scale }
    private var padding: CGFloat { 2 * scale }
    private var thumbDiameter: CGFloat { trackHeight - padding * 2 }
    private var travelDistance: CGFloat { trackWidth / 2 - padding * 2 }
    
    // Negative = squash left, positive = squash right
    private var squish: CGFloat {
        guard isDragging else { return 0 }
        
        // Squash left
        if !isOn && dragOffset < 0 {
            return -min(abs(dragOffset) / (15 * scale), 1.0)
        }
        if isOn && dragOffset < -travelDistance {
            return -min((abs(dragOffset) - travelDistance) / (15 * scale), 1.0)
        }
        
        // Squash right
        if isOn && dragOffset > 0 {
            return min(abs(dragOffset) / (15 * scale), 1.0)
        }
        if !isOn && dragOffset > travelDistance {
            return min((dragOffset - travelDistance) / (15 * scale), 1.0)
        }
        
        return 0
    }
    
    private var squishAmount: CGFloat { 2.5 * scale }
    
    private var thumbWidth: CGFloat {
        guard isDragging else { return thumbDiameter }
        if squish != 0 {
            return thumbDiameter - abs(squish) * squishAmount
        }
        return thumbDiameter + 5 * scale
    }
    
    private var maxOffset: CGFloat {
        trackWidth - padding * 2 - thumbWidth
    }
    
    private var currentOffset: CGFloat {
        let base = isOn ? maxOffset : 0
        return min(max(base + dragOffset, 0), maxOffset)
    }
    
    // Both labels shift in the direction of the squash
    private var labelShift: CGFloat {
        squish * squishAmount * 0.5
    }
    
    var body: some View {
        ZStack(alignment: .leading) {
            Capsule()
                .fill(isOn ? Color.green : Color(.systemGray4))
                .frame(width: trackWidth, height: trackHeight)

            
            if showLabels {
                HStack(spacing: 0) {
                    HStack {
                        Rectangle()
                            .frame(maxHeight: .infinity)
                            .frame(width: 1 * scale)
                            .padding(.vertical, padding * 5)
                        }
                        .frame(maxWidth: .infinity)
                        .offset(x: padding / 2 + labelShift)
                    Image(systemName: "circle")
                        .frame(maxWidth: .infinity)
                        .offset(x: -padding / 2 + labelShift)
                }
                .foregroundStyle(.black.opacity(0.2))
                .padding(.horizontal, padding)
                .font(.system(size: 10 * scale, weight: .bold))
                .frame(width: trackWidth, height: trackHeight)
                .allowsHitTesting(false)
                .animation(.spring(response: 0.2, dampingFraction: 0.8), value: dragOffset)
            }
            
            Capsule()
                .fill(Color.white)
                .shadow(color: .black.opacity(0.15), radius: 2, x: 0, y: 2)
                .frame(width: thumbWidth, height: thumbDiameter)
                .padding(.leading, padding)
                .offset(x: currentOffset)
                .animation(.spring(response: 0.35, dampingFraction: 0.6), value: isDragging)
                .animation(.spring(response: 0.2, dampingFraction: 0.8), value: dragOffset)
                .gesture(
                    DragGesture()
                        .onChanged { isDragging = true; dragOffset = $0.translation.width }
                        .onEnded { gesture in
                            if isOn ? gesture.translation.width < -maxOffset * 0.5 : gesture.translation.width > maxOffset * 0.5 {
                                isOn.toggle()
                            }
                            dragOffset = 0
                            isDragging = false
                        }
                )
        }
        .sensoryFeedback(.selection, trigger: isOn)
        .onTapGesture { isOn.toggle() }
        .animation(.spring(response: 0.4, dampingFraction: 0.75), value: isOn)
    }
}

struct ContentView: View {
    @State private var value1 = false
    @State private var value2 = true
    @State private var value3 = false
    
    var body: some View {
        NavigationStack {
            List {
                Section("Settings") {
                    HStack {
                        Text("Wi-Fi")
                        Spacer()
                        Toggler(isOn: $value1)
                    }
                    HStack {
                        Text("Bluetooth")
                        Spacer()
                        Toggler(isOn: $value2)
                    }
                    HStack {
                        Text("With labels")
                        Spacer()
                        Toggler(isOn: $value3, showLabels: true)
                    }
                }
                Section("Comparison") {
                    Toggle("System", isOn: $value1)
                }
            }
            .navigationTitle("Toggle")
        }
    }
}

#Preview {
    ContentView()
}
