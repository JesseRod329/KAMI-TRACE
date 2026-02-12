import UIKit
import SwiftUI

struct ContentView: View {
    @StateObject private var viewModel = ARViewModel()
    
    var body: some View {
        ZStack {
            // AR View
            ARViewContainer(viewModel: viewModel)
                .ignoresSafeArea()
            
            // UI Overlay
            VStack {
                // Top Bar
                HStack {
                    // Photo Picker Button
                    PhotosPickerButton(selectedImage: $viewModel.selectedImage)
                    
                    Spacer()
                    
                    // Opacity Slider
                    if viewModel.selectedImage != nil {
                        VStack(alignment: .trailing) {
                            Text("Ghost Opacity")
                                .font(.caption)
                                .foregroundColor(.white)
                            Slider(value: $viewModel.imageOpacity, in: 0...1)
                                .frame(width: 150)
                        }
                        .padding(.horizontal)
                        .background(.ultraThinMaterial)
                        .cornerRadius(10)
                    }
                }
                .padding()
                
                Spacer()
                
                // Bottom Controls
                HStack(spacing: 30) {
                    // Lock/Unlock Position
                    Button(action: {
                        viewModel.isLocked.toggle()
                    }) {
                        Image(systemName: viewModel.isLocked ? "lock.fill" : "lock.open")
                            .font(.title2)
                            .foregroundColor(viewModel.isLocked ? .orange : .white)
                            .frame(width: 60, height: 60)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    
                    // Capture Button
                    Button(action: {
                        viewModel.capturePhoto()
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color.white)
                                .frame(width: 80, height: 80)
                            
                            Circle()
                                .stroke(Color.white, lineWidth: 4)
                                .frame(width: 70, height: 70)
                        }
                    }
                    .disabled(viewModel.selectedImage == nil)
                    .opacity(viewModel.selectedImage == nil ? 0.5 : 1)
                    
                    // Flip Camera (placeholder)
                    Button(action: { }) {
                        Image(systemName: "arrow.triangle.2.circlepath")
                            .font(.title2)
                            .foregroundColor(.white)
                            .frame(width: 60, height: 60)
                            .background(.ultraThinMaterial)
                            .clipShape(Circle())
                    }
                    .opacity(0.3)
                }
                .padding(.bottom, 40)
            }
            
            // Instructions overlay when no image
            if viewModel.selectedImage == nil {
                VStack {
                    Image(systemName: "photo.on.rectangle.angled")
                        .font(.system(size: 60))
                        .foregroundColor(.white)
                    
                    Text("Tap the photo button to select an image to trace")
                        .font(.headline)
                        .foregroundColor(.white)
                        .multilineTextAlignment(.center)
                        .padding()
                }
                .padding()
                .background(.ultraThinMaterial)
                .cornerRadius(20)
            }
            
            // Capture flash effect
            if viewModel.showFlash {
                Color.white
                    .ignoresSafeArea()
                    .transition(.opacity)
            }
        }
        .alert("Photo Saved!", isPresented: $viewModel.showSavedAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your artwork has been saved to your Photos.")
        }
    }
}
