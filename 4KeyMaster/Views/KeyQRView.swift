//
//  KeyQRView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI
import CoreImage.CIFilterBuiltins

struct KeyQRView: View {
    let key: LicenseKey
    @Environment(\.dismiss) private var dismiss

    private let context = CIContext()
    private let filter = CIFilter.qrCodeGenerator()

    var body: some View {
        NavigationStack {
            ZStack {
                ZStack {
                    Color.keyBackground
                    RadialGradient(
                        colors: [Color.keyActive.opacity(0.1), Color.clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 300
                    )
                }
                .ignoresSafeArea()
                VStack(spacing: 24) {
                    Text(key.productName)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundStyle(.white)
                        .multilineTextAlignment(.center)
                    if let image = qrImage(for: key.licenseKey) {
                        Image(uiImage: image)
                            .interpolation(.none)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 260, maxHeight: 260)
                            .padding()
                            .background(
                                ZStack {
                                    Color.white
                                    LinearGradient(
                                        colors: [Color.keyActive.opacity(0.08), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    .clipShape(RoundedRectangle(cornerRadius: 16))
                                }
                            )
                            .cornerRadius(16)
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(Color.keyActive.opacity(0.3), lineWidth: 1))
                            .shadow(color: Color.keyActive.opacity(0.3), radius: 16, x: 0, y: 8)
                            .shadow(color: Color.black.opacity(0.2), radius: 6, x: 0, y: 3)
                    }
                    Text("Scan to copy key")
                        .font(.caption)
                        .foregroundStyle(Color.keyActive)
                }
                .padding()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.keyBackground, for: .navigationBar)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                    .foregroundStyle(Color.keyActive)
                }
            }
        }
    }

    private func qrImage(for string: String) -> UIImage? {
        guard !string.isEmpty,
              let data = string.data(using: .utf8) else { return nil }
        filter.setValue(data, forKey: "inputMessage")
        filter.setValue("H", forKey: "inputCorrectionLevel")
        guard let output = filter.outputImage else { return nil }
        let scale = 256 / output.extent.width
        let scaled = output.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
        guard let cgImage = context.createCGImage(scaled, from: scaled.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
}

#Preview {
    KeyQRView(key: LicenseKey(productName: "Test", licenseKey: "XXXX-XXXX-XXXX"))
}
