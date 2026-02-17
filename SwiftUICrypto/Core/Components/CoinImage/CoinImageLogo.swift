//
//  CoinImageLogo.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 24/10/23.
//

import SwiftUI

struct CoinImageLogo: View {
    
    let coinModel: CoinModel
    
    var body: some View {
        VStack {
            CoinImageView(coin: coinModel)
                .frame(width: 50, height: 50)
            Text(coinModel.symbol.uppercased())
                .font(.headline)
                .foregroundColor(Color.theme.accent)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text(coinModel.name)
                .font(.caption)
                .foregroundColor(Color.theme.secondaryText)
                .lineLimit(2)
                .minimumScaleFactor(0.5)
                .multilineTextAlignment(.center)
        }
    }
}

struct CoinImageLogo_Previews: PreviewProvider {
    static var previews: some View {
        CoinImageLogo(coinModel: dev.coin)
    }
}
