//
//  HomeStatView.swift
//  SwiftUICrypto
//
//  Created by Alexander Rojas on 3/10/23.
//

import SwiftUI

struct HomeStatView: View {
    
 
    @EnvironmentObject private var homeViewModel: HomeViewModel
    @Binding var showPortfolio: Bool
    
    
    var body: some View {
        HStack {
            ForEach(homeViewModel.statistics) { statistics in
                StatisticView(statisticModel: statistics)
                    .frame(width: UIScreen.main.bounds.width / 3)
            }
        }
        .frame(width: UIScreen.main.bounds.width,
               alignment: showPortfolio ? .trailing : .leading)
    }
}

struct HomeStatView_Previews: PreviewProvider {
    static var previews: some View {
        HomeStatView(showPortfolio: .constant(false))
            .environmentObject(dev.homeVM)
    }
}
