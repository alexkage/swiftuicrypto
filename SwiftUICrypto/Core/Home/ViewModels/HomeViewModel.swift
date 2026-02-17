//
//  HomeViewModel.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 7/06/23.
//

import Foundation
import Combine

class HomeViewModel: ObservableObject {
    
    @Published var statistics: [StatisticModel] = []
    
    @Published var allCoins: [CoinModel] = []
    @Published var portafolioCoins: [CoinModel] = []
    @Published var sortOption: SortOptions = .holdings
    
    private var coinDataService = CoinDataService()
    private var marketDataService = MarketDataService()
    private var portfolioDataService = PortfolioDataService()
    private var cancellables = Set<AnyCancellable>()
    @Published var searchText: String = ""
    @Published var isLoading: Bool = false
    
    enum SortOptions {
        case rank, rankReversed, holdings, holdingsReversed, price, priceReversed
    }
    
//     init() {
//         DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
//             self.allCoins.append(DeveloperPreview.instance.coin)
//             self.portafolioCoins.append(DeveloperPreview.instance.coin)
//         }
//    }
    
    init() {
        addSubscribers()
    }
    
    func addSubscribers() {
//        dataService.$allCoins.sink { [weak self] (returnedCoins) in
//            self?.allCoins = returnedCoins
//        }
//        .store(in: &cancellables)
        
        $searchText.combineLatest(coinDataService.$allCoins, $sortOption)
            .debounce(for: 0.5 , scheduler: DispatchQueue.main)
            .map(filterCoinsSorted)
//            .map { (text, startingCoin) -> [CoinModel] in
//                //this you can put it in a func
//                self.filterCoins(text: text, startingCoin: startingCoin)
//            }
            .sink { [weak self] (returnedCoins) in
                guard let self = self else { return }
                self.allCoins = self.sortPortfolioCoinsIfNeeded(coins: returnedCoins)
            }
            .store(in: &cancellables)
        
        // update portfolio coins
        $allCoins
            .combineLatest(portfolioDataService.$saveEntities)
            .map(mapAllCoins)
//            .map {(coinModels, portfolioEntities) -> [CoinModel] in
//                coinModels.compactMap { (coin) -> CoinModel? in
//                    guard let entity = portfolioEntities.first(where: {$0.coinID == coin.id}) else {return nil}
//                    return coin.updateHoldings(amount: entity.amount)
//                }
//            }
            .sink { [weak self]  (returnedCoins) in
                self?.portafolioCoins = returnedCoins
            }
            .store(in: &cancellables)
        
        marketDataService.$marketData
            .combineLatest($portafolioCoins)
            .map(marketDataModel)
//            .map{ (marketDataModel) -> [StatisticModel] in
//
//                let stats: [StatisticModel] = []
//                guard let data = marketDataModel else { return stats }
//                return self.makeDataModel(data: data)
//            }
            .sink { [weak self] returnedStats in
                self?.statistics = returnedStats
                self?.isLoading = false
            }
            .store(in: &cancellables)
    }
    
    func reloadData() {
        isLoading = true
        coinDataService.getCoins()
        marketDataService.getData()
        HapticManager.notification(type: .success)
    }
    
    func updatePortfolio(coin: CoinModel, amount: Double) {
        portfolioDataService.updatePortfolio(coin: coin, amount: amount)
    }
    
    private func mapAllCoins(coinModels: [CoinModel], portfolioEntities: [PortfolioEntity]) -> [CoinModel] {
        coinModels.compactMap { (coin) -> CoinModel? in
            guard let entity = portfolioEntities.first(where: {$0.coinID == coin.id}) else {return nil}
            return coin.updateHoldings(amount: entity.amount)
        }
    }
    
    private func filterCoinsSorted(text: String, startingCoin:[CoinModel], sortOptions: SortOptions) -> [CoinModel] {
        let filteredCoins = filterCoins(text: text, startingCoin: startingCoin)
        let sortedCoins = self.sortCoins(sort: sortOptions, coins: filteredCoins)
        // sort
        return sortedCoins
    }
    
    private func sortCoins(sort: SortOptions, coins: [CoinModel]) -> [CoinModel] {
        switch sort {
        case .rank, .holdings:
            return coins.sorted(by: {$0.rank < $1.rank})
        case .rankReversed, .holdingsReversed:
            return coins.sorted(by: {$0.rank > $1.rank})
        case .price:
            return coins.sorted(by: {$0.currentPrice > $1.currentPrice})
        case .priceReversed:
            return coins.sorted(by: {$0.currentPrice < $1.currentPrice})
        }
    }
    
    private func sortPortfolioCoinsIfNeeded(coins: [CoinModel]) -> [CoinModel] {
        switch sortOption {
        case  .holdings:
            return coins.sorted(by: {$0.currentHoldingsValue > $1.currentHoldingsValue})
        case .holdingsReversed:
            return coins.sorted(by: {$0.currentHoldingsValue < $1.currentHoldingsValue})
        default:
            return coins
        }
    }
    
    private func filterCoins(text: String, startingCoin:[CoinModel]) -> [CoinModel] {
        
        guard !text.isEmpty else {
            return startingCoin
        }
        
        let lowercaseText = text.lowercased()
        let filterCoins = startingCoin.filter { (coin) -> Bool in
            return  coin.name.lowercased().contains(lowercaseText) ||
                    coin.symbol.lowercased().contains(lowercaseText) ||
                    coin.id.lowercased().contains(lowercaseText)
        }
        return filterCoins
        
    }
    
    private func marketDataModel(marketDataModel: MarketDataModel?, portfolioCoin: [CoinModel]) -> [StatisticModel] {
        
        var stats: [StatisticModel] = []
        
        guard let data = marketDataModel else {
            return stats
        }
        
        let marketCap = StatisticModel(title: "Market Cap", value: data.marketCap,percentageChange: data.marketCapChangePercentage24HUsd)
        let volume = StatisticModel(title: "24h Volume", value: data.volume)
        let btcDominance = StatisticModel(title: "BTC Dominance", value: data.btcDominance)
        let portfolioValue = portfolioCoin
            .map({$0.currentHoldingsValue})
            .reduce(0, +)
        
        let previousValue = portfolioCoin.map { (coin) -> Double in
            let currentValue = coin.currentHoldingsValue
            let percentage = coin.priceChangePercentage24H ?? 0 / 100
            let previusValue = currentValue / (1 + percentage)
            return previusValue
        }
            .reduce(0, +)
        
        let percentageChange = ((portfolioValue - previousValue) / previousValue) * 100
        let portfolio = StatisticModel(title: "Portfolio value", value: portfolioValue.asCurrencyWith2Decimals(), percentageChange: percentageChange)
        stats.append(contentsOf: [marketCap, volume, btcDominance, portfolio])
        return stats
    }
    
    
     
}
