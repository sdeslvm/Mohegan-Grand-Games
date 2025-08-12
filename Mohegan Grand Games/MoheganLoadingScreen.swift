import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct MoheganLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        MoheganProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct MoheganBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct MoheganProgressBar: View {
    let value: Double
    @State private var animationOffset: CGFloat = 0
    @State private var pulseIntensity: Double = 0.3
    @State private var sparkleOffset: Double = 0

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startAnimations()
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
            animatedSparkles(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color.black.opacity(0.8),
                        Color(red: 0.1, green: 0.1, blue: 0.15).opacity(0.9),
                        Color.black.opacity(0.8),
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.cyan.opacity(0.3),
                                Color.blue.opacity(0.2),
                                Color.cyan.opacity(0.3),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color.cyan.opacity(0.2), radius: 8, y: 0)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack(alignment: .leading) {
            // Основной неоновый прогресс
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.cyan,
                            Color.blue.opacity(0.8),
                            Color.cyan.opacity(0.9),
                            Color.white.opacity(0.7),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .shadow(color: Color.cyan.opacity(pulseIntensity), radius: 12, y: 0)
                .shadow(color: Color.blue.opacity(pulseIntensity * 0.7), radius: 6, y: 0)

            // Движущийся световой блик
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color.clear, location: 0),
                            .init(color: Color.white.opacity(0.8), location: 0.4),
                            .init(color: Color.white.opacity(0.9), location: 0.5),
                            .init(color: Color.white.opacity(0.8), location: 0.6),
                            .init(color: Color.clear, location: 1),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width * 0.3, height: height * 0.8)
                .offset(x: animationOffset * width * 0.7, y: 0)
                .clipped()
                .mask(
                    RoundedRectangle(cornerRadius: height / 2)
                        .frame(width: width, height: height)
                )

            // Внутренний светящийся край
            RoundedRectangle(cornerRadius: height / 2)
                .stroke(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color.white.opacity(0.8),
                            Color.cyan.opacity(0.6),
                            Color.white.opacity(0.8),
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    ),
                    lineWidth: 1
                )
                .frame(width: width, height: height)
        }
        .animation(.easeInOut(duration: 0.3), value: value)
        .animation(
            .easeInOut(duration: 2.0).repeatForever(autoreverses: true), value: pulseIntensity)
    }

    private func animatedSparkles(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            ForEach(0..<6, id: \.self) { index in
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.9),
                                Color.cyan.opacity(0.7),
                                Color.clear,
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 3
                        )
                    )
                    .frame(width: 2, height: 2)
                    .offset(
                        x: (sparkleOffset + Double(index) * 0.3).truncatingRemainder(dividingBy: 1)
                            * Double(width) - Double(width) * 0.1,
                        y: sin(sparkleOffset * 3 + Double(index)) * Double(height) * 0.2
                    )
                    .opacity(value > 0.1 ? 0.8 : 0)
            }
        }
        .clipped()
        .mask(
            RoundedRectangle(cornerRadius: height / 2)
                .frame(width: width, height: height)
        )
    }

    private func startAnimations() {
        withAnimation(.linear(duration: 2.5).repeatForever(autoreverses: false)) {
            animationOffset = 1.0
        }

        withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
            pulseIntensity = 0.8
        }

        withAnimation(.linear(duration: 3.0).repeatForever(autoreverses: false)) {
            sparkleOffset = 1.0
        }
    }
}

// MARK: - Превью

#Preview("Vertical") {
    MoheganLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    MoheganLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
