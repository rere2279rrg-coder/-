import SwiftUI

struct ContentView: View {
    @StateObject private var flight = FlightModel()
    var body: some View {
        GeometryReader { geo in
            ZStack {
                FPVView(model: flight).ignoresSafeArea()
                VStack {
                    HStack(spacing: 12) {
                        metric("SPEED", String(format: "%.1f", flight.speed) + " m/s")
                        metric("ALT", String(format: "%.1f", flight.altitude) + " m")
                        Spacer()
                        Button { flight.reset() } label: { Image(systemName: "arrow.counterclockwise").font(.title3.bold()).padding(12).background(.black.opacity(0.55), in: Circle()) }
                    }.padding(.horizontal, 18).padding(.top, 12)
                    Spacer()
                    HStack(alignment: .bottom) {
                        Stick(title: "THROTTLE / YAW", x: $flight.yaw, y: $flight.throttle)
                        Spacer()
                        VStack(spacing: 8) {
                            Text("FPV TRAINING").font(.caption.bold()).tracking(2)
                            Text("Fly through the gates").font(.caption2).foregroundStyle(.white.opacity(0.75))
                        }.padding(.bottom, 28)
                        Spacer()
                        Stick(title: "PITCH / ROLL", x: $flight.roll, y: $flight.pitch)
                    }.padding(.horizontal, 18).padding(.bottom, max(geo.safeAreaInsets.bottom, 14))
                }
                VStack { Spacer(); HStack { Image(systemName: "plus").font(.system(size: 18, weight: .light)); Spacer() }; Spacer() }
                    .padding(.horizontal, geo.size.width/2 - 12).padding(.vertical, geo.size.height/2 - 12).allowsHitTesting(false)
            }
            .foregroundStyle(.white)
        }
    }
    private func metric(_ title: String, _ value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) { Text(title).font(.system(size: 9, weight: .bold)).foregroundStyle(.white.opacity(0.65)); Text(value).font(.system(.headline, design: .monospaced).bold()) }
            .padding(.horizontal, 12).padding(.vertical, 8).background(.black.opacity(0.55), in: RoundedRectangle(cornerRadius: 10))
    }
}

struct Stick: View {
    let title: String
    @Binding var x: CGFloat
    @Binding var y: CGFloat
    @State private var offset: CGSize = .zero
    private let radius: CGFloat = 48
    var body: some View {
        VStack(spacing: 7) {
            Text(title).font(.system(size: 9, weight: .bold)).tracking(1).foregroundStyle(.white.opacity(0.8))
            ZStack {
                Circle().fill(.black.opacity(0.35)).overlay(Circle().stroke(.white.opacity(0.55), lineWidth: 1.5)).frame(width: 112, height: 112)
                Circle().stroke(.white.opacity(0.18), style: StrokeStyle(lineWidth: 1, dash: [4,4])).frame(width: 70, height: 70)
                Circle().fill(.white.opacity(0.9)).frame(width: 34, height: 34).shadow(radius: 5).offset(offset)
            }
            .frame(width: 112, height: 112)
            .contentShape(Circle())
            .gesture(DragGesture(minimumDistance: 0).onChanged { value in
                let dx = value.translation.width, dy = value.translation.height
                let length = sqrt(dx*dx + dy*dy), scale = length > radius ? radius/length : 1
                offset = CGSize(width: dx*scale, height: dy*scale)
                x = max(-1, min(1, offset.width/radius))
                y = max(-1, min(1, -offset.height/radius))
            }.onEnded { _ in withAnimation(.spring(response: 0.22, dampingFraction: 0.65)) { offset = .zero }; x = 0; y = 0 })
        }
    }
}
