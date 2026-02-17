//
//  DetailView.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 2/01/26.
//

import SwiftUI

struct DetailLoadingView: View {
    @Binding var coin: CoinModel?
    
    var body: some View {
        ZStack {
            if let coin = coin {
                DetailView(coin: coin)
            }
        }
    }
}

struct DetailView: View {
   
    let coin: CoinModel
    
    init(coin: CoinModel) {
        self.coin = coin
        print("initializing \(coin.name)")
    }
    
    var body: some View {
        Text(coin.name)
    }
}

struct DetailView_Previews: PreviewProvider {
    static var previews: some View {
        DetailView(coin: dev.coin)
    }
}
