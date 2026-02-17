//
//  HomeView.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 5/06/23.
//

import SwiftUI

struct HomeView: View {
    
    @EnvironmentObject private var viewModel:HomeViewModel
    @State private var showPortafolio: Bool = false // animate right
    @State private var showPortafolioView: Bool = false // new sheet
    @State private var screenWidth: Double = 0.0
    @State private var screenHeigth: Double = 0.0
    
    @State private var selectedCoin: CoinModel? = nil
    @State private var showDetailView: Bool = false
    
    var body: some View {
        ZStack {
            Color.theme.background
                .ignoresSafeArea()
                .sheet(isPresented: $showPortafolioView) {
                    PortfolioView()
                        .environmentObject(viewModel)
                }
            // content layer
            VStack {
                homeHeader
                HomeStatView(showPortfolio: $showPortafolio)
                SearchBarView(searchText: $viewModel.searchText)
                columnTitles
                
                if !showPortafolio {
                    allCoinsList
                        .transition(.move(edge: .leading))
                }
                if showPortafolio {
                    portafolioCoinList
                        .transition(.move(edge: .trailing))
                }
              Spacer(minLength: 0) 
            }
        }
        .background {
            NavigationLink(destination: DetailLoadingView(coin: $selectedCoin),
                isActive: $showDetailView) {
                EmptyView()
            }
        }
    }
}

struct HomeView_Previews: PreviewProvider {
    static var previews: some View {
        NavigationView {
            HomeView()
                .toolbar(.hidden)
        }
        .environmentObject(dev.homeVM)
    }
}

extension HomeView {
    private var homeHeader: some View {
        HStack {
            CircleButtonView(iconName: showPortafolio ? "plus" : "info")
                .animation(.none)
                .onTapGesture {
                    if showPortafolio {
                        showPortafolioView.toggle()
                    }
                }
                .background(
                   CircleButtonAnimation(animate: $showPortafolio)
                )
            Spacer()
            Text( showPortafolio ? "Portafolio" : "Live prices")
                .font(.headline)
                .fontWeight(.heavy)
                .foregroundColor(Color.theme.accent)
                .animation(.none)
            Spacer()
            CircleButtonView(iconName: "chevron.right")
                .rotationEffect(Angle(degrees: showPortafolio ? 180 : 0))
                .onTapGesture {
                    withAnimation(.spring()) {
                        showPortafolio.toggle()
                    }
                }
        }
        .padding(.horizontal)
    }
    
    private var columnTitles: some View {
        
        HStack {
            HStack(spacing: 4) {
                Text("Coin")
                Image(systemName: "chevron.down")
                    .opacity((viewModel.sortOption == .rank || viewModel.sortOption == .rankReversed) ? 1.0 : 0.0 )
                    .rotationEffect(Angle(degrees: viewModel.sortOption == .rank ? 0 : 180))
            }
            .onTapGesture {
                withAnimation(.default) {
                    viewModel.sortOption = viewModel.sortOption == .rank ? .rankReversed : .rank
                }
            }
            
            Spacer()
            if showPortafolio {
                HStack(spacing: 4) {
                    Text("Holdings")
                    Image(systemName: "chevron.down")
                        .opacity((viewModel.sortOption == .holdings || viewModel.sortOption == .holdingsReversed) ? 1.0 : 0.0 )
                        .rotationEffect(Angle(degrees: viewModel.sortOption == .holdings ? 0 : 180))
                }
                .onTapGesture {
                    withAnimation(.default) {
                        viewModel.sortOption = viewModel.sortOption == .holdings ? .holdingsReversed : .holdings
                    }
                }
            }
            HStack(spacing: 4) {
                Text("Price")
                Image(systemName: "chevron.down")
                    .opacity((viewModel.sortOption == .price || viewModel.sortOption == .priceReversed) ? 1.0 : 0.0 )
                    .rotationEffect(Angle(degrees: viewModel.sortOption == .price ? 0 : 180))
            }
                .frame(width:UIScreen.main.bounds.width / 3, alignment: .trailing)
                .onTapGesture {
                    withAnimation(.default) {
                        viewModel.sortOption = viewModel.sortOption == .price ? .priceReversed : .price
                    }
                }

            Button {
                withAnimation(.linear(duration: 2.0)) {
                    viewModel.reloadData()
                }
            } label: {
               Image(systemName: "goforward")
            }
            .rotationEffect(Angle(degrees: viewModel.isLoading ? 360 : 0), anchor: .center)
        }
        .font(.caption)
        .foregroundColor(Color.theme.secondaryText)
        .padding(.horizontal)
    }
    
    private var allCoinsList: some View {   
        List {
            ForEach(viewModel.allCoins) { coin in
                CoinRowView(coin: coin, showHoldingColumn: false)
                    .listRowInsets(.init(top: 10, leading: 0, bottom: 10, trailing: 10))
                    .onTapGesture {
                        segue(coin: coin)
                    }
            }
        }
        .listStyle(PlainListStyle())
    }

    
    private var portafolioCoinList: some View {
        List {
            ForEach(viewModel.portafolioCoins) { coin in
                CoinRowView(coin: coin, showHoldingColumn: true)
                    .listRowInsets(.init(top: 10, leading: 0, bottom: 10, trailing: 10))
                    .onTapGesture {
                        segue(coin: coin)
                    }
            }
        }
        .listStyle(PlainListStyle())
    }
    
    
    private func segue(coin: CoinModel) {
        self.selectedCoin = coin
        showDetailView.toggle()
    }
}


