//
//  ProductImageView.swift
//  4KeyMaster
//
//  Created by Damon Earley on 14.02.2026.
//

import SwiftUI

struct ProductImageView: View {
    let product: Product
    var size: CGFloat = 44

    var body: some View {
        Group {
            if let path = product.productImagePath,
               let image = ProductImageStorage.loadImage(path: path) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size, height: size)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
            } else {
                Image(systemName: product.productIcon)
                    .font(.system(size: size * 0.5))
                    .foregroundStyle(Color.keyActive)
                    .frame(width: size, height: size)
            }
        }
    }
}
