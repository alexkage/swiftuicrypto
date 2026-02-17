//
//  MarketDataService.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 6/10/23.
//

import Foundation
import Combine

class MarketDataService {
    
    @Published  var marketData: MarketDataModel? = nil
    var cancellables = Set<AnyCancellable>()
    
    init() {
        getData()
    }
    
     func getData() {
        guard let url = URL(string: "https://api.coingecko.com/api/v3/global") else { return }
        
        NetworkingManager.download(url: url)
            .decode(type: GlobalData.self, decoder: JSONDecoder())
            .sink { (completion)  in
                NetworkingManager.handleCompletion(completion: completion)
            } receiveValue: { [weak self] (returnGlobalData) in
                self?.marketData = returnGlobalData.data
            }
            .store(in: &cancellables)
    }
}
