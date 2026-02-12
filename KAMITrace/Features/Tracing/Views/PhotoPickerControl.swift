import PhotosUI
import SwiftUI

struct PhotoPickerControl: View {
    @Binding var selectedItem: PhotosPickerItem?

    var body: some View {
        PhotosPicker(selection: $selectedItem, matching: .images) {
            Label("Photo", systemImage: "photo.stack.fill")
                .font(.system(size: 16, weight: .semibold, design: .rounded))
                .foregroundStyle(Theme.labelPrimary)
                .padding(.vertical, 10)
                .padding(.horizontal, 14)
                .background(Theme.panelBackground)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(Theme.panelStroke, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14))
        }
        .accessibilityIdentifier("photoPickerButton")
        .accessibilityLabel("Choose tracing photo")
    }
}
