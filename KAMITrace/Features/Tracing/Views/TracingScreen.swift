import PhotosUI
import SwiftUI

struct TracingScreen: View {
    @Environment(\.modelContext) private var modelContext

    @ObservedObject var viewModel: TracingViewModel
    @ObservedObject var diagnosticsLogger: DiagnosticsLogger

    @State private var selectedItem: PhotosPickerItem?
    @State private var didConfigureContext = false

    var body: some View {
        ZStack {
            Theme.backgroundGradient
                .ignoresSafeArea()

            ARCameraView { arView in
                viewModel.attachARView(arView)
            }
            .ignoresSafeArea()

            GuideOverlayView(settings: viewModel.guideSettings)

            Color.clear
                .contentShape(Rectangle())
                .gesture(dragGesture)
                .simultaneousGesture(magnifyGesture)
                .simultaneousGesture(rotationGesture)

            VStack(spacing: 18) {
                topBar
                Spacer()
                if viewModel.isShowingGuidePanel {
                    guidePanel
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                bottomDock
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 20)

            if viewModel.selectedImage == nil {
                onboardingCard
            }

            VStack {
                HStack {
                    Spacer()
                    Color.clear
                        .frame(width: 52, height: 52)
                        .contentShape(Rectangle())
                        .onTapGesture(count: 3) {
                            viewModel.openDebugConsoleIfAllowed()
                        }
                        .onLongPressGesture(minimumDuration: 1.0) {
                            viewModel.openDebugConsoleIfAllowed()
                        }
                        .accessibilityIdentifier("debugHotspot")
                }
                Spacer()
            }
            .padding(12)
        }
        .onAppear {
            guard !didConfigureContext else { return }
            didConfigureContext = true
            viewModel.configure(modelContext: modelContext)
        }
        .onChange(of: selectedItem) { _, newValue in
            Task {
                guard let data = try? await newValue?.loadTransferable(type: Data.self) else { return }
                let image = UIImage(data: data)
                viewModel.setSelectedImage(image)
            }
        }
        .animation(.spring(response: 0.35, dampingFraction: 0.82), value: viewModel.isShowingGuidePanel)
        .sheet(isPresented: $viewModel.isShowingDebugConsole) {
            DebugConsoleView(logger: diagnosticsLogger, buildChannel: viewModel.buildChannel)
                .presentationDetents([.medium, .large])
        }
        .alert(
            viewModel.captureResult?.title ?? "Capture",
            isPresented: $viewModel.isShowingCaptureAlert,
            presenting: viewModel.captureResult
        ) { _ in
            Button("OK", role: .cancel) {}
        } message: { result in
            Text(result.message)
        }
    }

    private var topBar: some View {
        HStack(alignment: .top, spacing: 12) {
            PhotoPickerControl(selectedItem: $selectedItem)

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 8) {
                Text("Ghost Opacity")
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.labelSecondary)

                Slider(
                    value: Binding(
                        get: { viewModel.imageOpacity },
                        set: { viewModel.setOpacity($0) }
                    ),
                    in: 0.05...1.0
                )
                .frame(width: 170)
                .tint(Theme.accent)
                .accessibilityIdentifier("opacitySlider")
            }
            .padding(.vertical, 10)
            .padding(.horizontal, 12)
            .background(Theme.panelBackground)
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Theme.panelStroke, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
        }
    }

    private var bottomDock: some View {
        HStack(spacing: 14) {
            controlButton(
                title: viewModel.isLocked ? "Locked" : "Lock",
                icon: viewModel.isLocked ? "lock.fill" : "lock.open.fill",
                tint: viewModel.isLocked ? .orange : Theme.labelPrimary,
                id: "lockButton"
            ) {
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                viewModel.toggleLock()
            }

            controlButton(
                title: "Guides",
                icon: "square.grid.3x3.topleft.filled",
                tint: viewModel.isShowingGuidePanel ? Theme.accent : Theme.labelPrimary,
                id: "guidePanelButton"
            ) {
                viewModel.toggleGuidePanel()
            }

            controlButton(
                title: "Reset",
                icon: "arrow.counterclockwise",
                tint: Theme.labelPrimary,
                id: "resetTransformButton"
            ) {
                viewModel.resetTransform()
            }

            Button {
                viewModel.captureArtwork()
            } label: {
                ZStack {
                    Circle()
                        .fill(viewModel.canCapture ? Theme.accent : Theme.accentMuted)
                        .frame(width: 72, height: 72)

                    Circle()
                        .stroke(.white.opacity(0.9), lineWidth: 3)
                        .frame(width: 58, height: 58)

                    Image(systemName: "camera.fill")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            .disabled(!viewModel.canCapture)
            .accessibilityIdentifier("captureButton")
            .accessibilityLabel("Capture traced artwork")
        }
        .padding(12)
        .background(Theme.panelBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Theme.panelStroke, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
    }

    private var guidePanel: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Guide Overlay")
                    .font(.system(size: 14, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.labelPrimary)

                Spacer()
            }

            HStack(spacing: 12) {
                Toggle(isOn: Binding(
                    get: { viewModel.guideSettings.showCrosshair },
                    set: { _ in viewModel.toggleCrosshair() }
                )) {
                    Text("Crosshair")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.labelSecondary)
                }
                .tint(Theme.accent)
                .accessibilityIdentifier("crosshairToggle")

                Toggle(isOn: Binding(
                    get: { viewModel.guideSettings.showGrid },
                    set: { _ in viewModel.toggleGrid() }
                )) {
                    Text("Grid")
                        .font(.system(size: 13, weight: .medium, design: .rounded))
                        .foregroundStyle(Theme.labelSecondary)
                }
                .tint(Theme.accent)
                .accessibilityIdentifier("gridToggle")
            }

            VStack(alignment: .leading, spacing: 4) {
                Text("Intensity")
                    .font(.system(size: 12, weight: .medium, design: .rounded))
                    .foregroundStyle(Theme.labelSecondary)

                Slider(
                    value: Binding(
                        get: { viewModel.guideSettings.intensity },
                        set: { viewModel.setGuideIntensity($0) }
                    ),
                    in: 0.1...1.0
                )
                .tint(Theme.accent)
                .accessibilityIdentifier("guideIntensitySlider")
            }
        }
        .padding(14)
        .background(Theme.panelBackground)
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(Theme.panelStroke, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 18))
    }

    private var onboardingCard: some View {
        VStack(spacing: 12) {
            Image(systemName: "scribble.variable")
                .font(.system(size: 44, weight: .semibold))
                .foregroundStyle(Theme.accent)

            Text("KAMI TRACE")
                .font(.system(size: 22, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.labelPrimary)

            Text("Pick a photo, align it with your paper, then drag, scale, and rotate before locking it in place.")
                .font(.system(size: 14, weight: .medium, design: .rounded))
                .foregroundStyle(Theme.labelSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(2)
        }
        .padding(.horizontal, 26)
        .padding(.vertical, 22)
        .background(.ultraThinMaterial)
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(Theme.panelStroke, lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .padding(.horizontal, 24)
    }

    private func controlButton(
        title: String,
        icon: String,
        tint: Color,
        id: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(tint)
                Text(title)
                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                    .foregroundStyle(Theme.labelSecondary)
            }
            .frame(width: 74, height: 72)
            .background(Color.white.opacity(0.06))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Theme.panelStroke, lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 16))
        }
        .accessibilityIdentifier(id)
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                viewModel.dragChanged(value.translation)
            }
            .onEnded { _ in
                viewModel.dragEnded()
            }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                viewModel.magnifyChanged(value.magnification)
            }
            .onEnded { _ in
                viewModel.magnifyEnded()
            }
    }

    private var rotationGesture: some Gesture {
        RotateGesture()
            .onChanged { value in
                viewModel.rotationChanged(value.rotation)
            }
            .onEnded { _ in
                viewModel.rotationEnded()
            }
    }
}
