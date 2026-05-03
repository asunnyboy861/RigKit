import SwiftUI

struct SignaturePad: View {
    @Binding var points: [CGPoint]
    @State private var currentPoint: CGPoint = .zero
    let strokeColor: Color
    let lineWidth: CGFloat

    init(points: Binding<[CGPoint]>, strokeColor: Color = .black, lineWidth: CGFloat = 3) {
        self._points = points
        self.strokeColor = strokeColor
        self.lineWidth = lineWidth
    }

    var body: some View {
        VStack(spacing: 8) {
            Canvas { context, size in
                var path = Path()
                for (index, point) in points.enumerated() {
                    if index == 0 {
                        path.move(to: point)
                    } else {
                        path.addLine(to: point)
                    }
                }
                context.stroke(path, with: .color(strokeColor), lineWidth: lineWidth)
            }
            .frame(height: 150)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        points.append(value.location)
                    }
            )
            HStack {
                Button("Clear") {
                    points.removeAll()
                }
                .font(.caption)
                Spacer()
            }
        }
    }
}
